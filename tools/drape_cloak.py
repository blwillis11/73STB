"""Let a fitted cloak hang like a stiff, coated shell fabric. Needs numpy and scipy. Run tools/fit_cloak.py first.

    python tools/drape_cloak.py fitted.p3d draped.p3d vest.p3d [...] --start original.p3d --body character.p3d --helmet helmet.p3d [...] --clear 0.032 --ease 0 --cord .2 --cord-width .12 [--room room.npz] [--below other.npz]
    python tools/fit_cloak.py draped.p3d fitted2.p3d vest.p3d [...] --helmet helmet.p3d [...] --clear 0.032 --reach 0.02 --draped 0.5
    python tools/tidy_cloak.py fitted2.p3d out.p3d --start original.p3d --helmet helmet.p3d [...]
    python tools/check_cloak.py out.p3d

The outer face of the finest LOD becomes a cloth sheet. It starts as the original cloak, where no cloth passes through
cloth, while the vests, the helmets and the wearer grow from deep inside it to full size and the edges grow to the lengths
of the fitted cloak. Then gravity sets in. The sheet is pinned at the clasp, hardly stretches, resists bending (--stiff,
--panel) and keeps --gap between its own layers; the drawcord (--cord) holds the hood at the front opening.
Each run writes the sheet next to the cloak (draped.npz). With --below only the hood is draped, and everything under it
lies as in that other run, so two hoods can share one pair of shoulders.
--room is an npz with 'room': extra clearance in m for each point of the sheet, for places where a pose such as aiming or
crouching pushes armor, uniform or helmet through. It has to be measured on the finished cloak in those poses.

Used for the cloaks in this repo (clearance, --draped of the second command; all but the one-size cloak with --room):
    None and Light .022, .7, and --body-clear .032 in the first and --body character.p3d in the second command
    Pads .033, .5     ODST .032, .5     Sharpshooter and Breacher .028, 1     A_BaseSec .042, 1     one-size .022, 1
"""
import argparse
import numpy as np
from scipy import ndimage as ndi
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import cKDTree as Tree
import fit_cloak as f


def body(path):
    """The wearer: the finest LOD, with the head from a coarser one, because LOD 1 only has a stand-in for it."""
    P, T = [], []; n = 0
    for l in sorted(f.load(path)[1], key=lambda l: l['res'])[:3:2]:
        X = l['pts'][:, :3].astype(float); t = f.tris(l['F']); W = f.weights(l); t = t[~sum(W[k] > 0 for k in W if k.startswith('proxy')).astype(bool)[t].any(1)]
        t = t[(X[t][:, :, 1].min(1) > (.05 if not n else .56))]; P.append(X); T.append(t + n); n += len(X)
    return np.concatenate(P), np.concatenate(T)


class Field:
    """Signed distance to a solid, negative inside, with its gradient."""
    def __init__(self, S, lo, hi, h=.004):
        n = np.ceil((hi - lo) / h).astype(int) + 1; g = np.zeros(n, bool); i = np.rint((S - lo) / h).astype(int); i = i[((i >= 0) & (i < n)).all(1)]; g[tuple(i.T)] = True
        g = ndi.binary_fill_holes(ndi.binary_closing(g, iterations=3))
        d = (ndi.distance_transform_edt(~g) - ndi.distance_transform_edt(g)) * h; d = ndi.gaussian_filter(d, .7); self.d = d.astype('f4'); self.g = [x.astype('f4') for x in np.gradient(d, h)]; self.lo, self.h = lo, h

    def __call__(self, p):
        q = ((p - self.lo) / self.h).T; s = lambda a: ndi.map_coordinates(a, q, order=1, mode='nearest')
        n = np.stack([s(a) for a in self.g], 1); return s(self.d), n / (np.linalg.norm(n, axis=1)[:, None] + 1e-9)


def sheet(l, P0):
    """Outer face of the cloth as a mesh of its own, each triangle split in four. P0 is only used to tell the faces apart."""
    P = l['pts'][:, :3].astype(float); T = f.tris(l['F']); lay = f.outward(P0, T, f.weights(l))[1]; pc = f.pieces(P0, T); T = T[(lay[T] == 1).all(1) & (pc[T[:, 0]] == 0)]
    o = f.pieces(P, T); T = T[o[T[:, 0]] == o[np.bincount(T.ravel(), minlength=len(P)).argmax()]]
    _, first, same = np.unique(P.round(5), axis=0, return_index=True, return_inverse=True); T = first[same.ravel()][T]; ids, T = np.unique(T, return_inverse=True); T = T.reshape(-1, 3); X = P[ids]
    e, i = np.unique(np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1), axis=0, return_inverse=True); a, b, c = (i.ravel().reshape(3, -1) + len(X)); X = np.concatenate([X, X[e].mean(1)])
    n0, n1, n2 = T.T; return X, np.concatenate([np.stack(t, 1) for t in ((n0, a, c), (a, n1, b), (c, b, n2), (a, b, c))]), ids


def T_coarse(T, n):
    """The triangles before each was split in four; the points they add are numbered from n."""
    q = len(T) // 4; return np.stack([T[:q, 0], T[q:2 * q, 1], T[2 * q:3 * q, 2]], 1)


def links(T):
    """Edges, the pairs across each edge that resist bending, and the points on open edges."""
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); o = np.concatenate([T[:, 2], T[:, 0], T[:, 1]]); s = np.sort(e, 1); k = np.lexsort(s.T); s, o = s[k], o[k]; m = (s[1:] == s[:-1]).all(1)
    u, n = np.unique(s, axis=0, return_counts=True); return u, np.stack([o[:-1][m], o[1:][m]], 1), np.unique(u[n == 1])


def colours(E, n):
    """Groups of links that share no point, so that a whole group can be solved at once."""
    used = [set() for _ in range(n)]; c = np.zeros(len(E), int)
    for i, (a, b) in enumerate(E.tolist()):
        k = 0
        while k in used[a] or k in used[b]: k += 1
        c[i] = k; used[a].add(k); used[b].add(k)
    return [np.nonzero(c == k)[0] for k in range(c.max() + 1)]


def within(X, E, far):
    """Pairs of points no more than far apart along the cloth, with that distance."""
    n = len(X); G = f.sp.coo_matrix((np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1), (E[:, 0], E[:, 1])), (n, n)).tocsr(); out = []
    for i in range(0, n, 500):
        D = dijkstra(G, False, np.arange(i, min(i + 500, n)), limit=far); a, b = np.nonzero(np.isfinite(D)); out.append(np.stack([a + i, b, D[a, b]], 1))
    out = np.concatenate(out); return out[:, :2].astype(int), out[:, 2]


class Push:
    """Moves pairs of points to a wanted distance, all at once, averaged per point."""
    def __init__(self, Q, n): self.Q, self.M = Q, f.sp.coo_matrix((np.r_[-np.ones(len(Q)), np.ones(len(Q))], (np.r_[Q[:, 0], Q[:, 1]], np.r_[:len(Q), :len(Q)])), (n, len(Q))).tocsr(); self.N = np.maximum(np.bincount(Q.ravel(), minlength=n), 1)[:, None]

    def __call__(self, X, L, pin, k, only=0):
        a, b = self.Q.T; d = X[b] - X[a]; n = np.linalg.norm(d, axis=1) + 1e-9; g = (L - n) if not only else np.maximum(L - n, 0); X += k * pin[:, None] * (self.M @ (d * (g / n / 2)[:, None])) / self.N


class Folds:
    """Keeps cloth out of cloth: points that are far apart along the sheet stay a gap apart, or as far as they were at the start."""
    def __init__(self, X0, E, gap): q, _ = within(X0, E, 1.7 * gap); self.near = np.sort(q[:, 0] * len(X0) + q[:, 1]); self.X0, self.gap = X0, gap

    def __call__(self, X, pin):
        q = Tree(X).query_pairs(self.gap, output_type='ndarray')
        if not len(q): return 0
        q.sort(1); c = q[:, 0] * len(X) + q[:, 1]; q = q[self.near[np.searchsorted(self.near, c).clip(max=len(self.near) - 1)] != c]
        if not len(q): return 0
        w = np.minimum(self.gap, np.linalg.norm(self.X0[q[:, 0]] - self.X0[q[:, 1]], axis=1)); Push(q, len(X))(X, w, pin, 1.6, only=1); return len(q)


def simulate(X0, T, grow, solids, pin, clasp, soft, stiff, panel, gap, deep, sub=1100, seconds=1.8, seed=3):
    """Position based cloth for a coated shell fabric: it hardly stretches, and larger panels resist bending.
    X0 is the clean shape it starts from. grow: how much longer each edge gets while vests, helmets and wearer (solids: field, clearance
    per point) swell from deep under their surface to full size. pin: 0 fixed, 1 free; fixed points travel to clasp."""
    E, B, rim = links(T); n = len(X0); L0 = np.linalg.norm(X0[E[:, 0]] - X0[E[:, 1]], axis=1); LB0 = np.linalg.norm(X0[B[:, 0]] - X0[B[:, 1]], axis=1); ge, gb = grow[E].mean(1), grow[B].mean(1)
    q, D = within(X0, E, .075); m = (q[:, 0] < q[:, 1]) & (D > .045); q, D = q[m], D[m]; e = np.linalg.norm(X0[q[:, 0]] - X0[q[:, 1]], axis=1); m = e > .9 * D; q, D, e = q[m], D[m], e[m]; far = Push(q, n); gp = grow[q].mean(1); LP = .5 * D * .985 + .5 * e
    one = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1); one, c = np.unique(one, axis=0, return_counts=True); hq, hD = within(X0, one[c == 1], .07); m = (hq[:, 0] < hq[:, 1]) & (hD > .02); hq = hq[m]; hem = Push(hq, n); LH = np.linalg.norm(X0[hq[:, 0]] - X0[hq[:, 1]], axis=1); gh = grow[hq].mean(1)
    cE, cB = colours(E, n), colours(B, n); fold = Folds(X0, E, gap); A = f.graph(X0, T, np.ones(n, int), np.zeros(n, int))
    r = np.random.default_rng(seed); amp = sum(r.normal() * np.sin(X0 @ (r.normal(size=3) * 22) + r.uniform(0, 6)) for _ in range(8)); X = X0 + .0015 * (amp * pin)[:, None] * f.vnormals(X0, T)      # uneven to begin with, so that the sides differ
    V = np.zeros_like(X); dt = seconds / sub; G = np.array([.25, -9.8, .15]) * dt * dt; home = clasp - X0
    for it in range(sub):
        t = min(1, it / (.45 * sub)); t = t * t * (3 - 2 * t); L, LB = L0 * (1 + t * ge), LB0 * (1 + t * gb); Y = X.copy(); w = np.clip(it / (.45 * sub) - .75, 0, .25) * 4; X = X + (V * (.3 + .692 * w) + G * w) * pin[:, None]; X = np.where(pin[:, None] > 0, X, X0 + t * home)
        for k in range(2):
            for Q_, L_, C_, s in ((E, L, cE, 1.), (B, LB, cB, stiff)):
                for g in C_:
                    a, b = Q_[g].T; d = X[b] - X[a]; l = np.linalg.norm(d, axis=1) + 1e-9; p_ = pin[a] + pin[b]; d *= (s * (l - L_[g]) / l / np.maximum(p_, 1e-6))[:, None]; X[a] += d * pin[a, None]; X[b] -= d * pin[b, None]
        X += (X0 + home - X) * (.004 * (1 - w) * t); far(X, LP * (1 + t * gp), pin, panel); hem(X, LH * (1 + t * gh), pin, .5); X += (X0 + t * home - X) * soft[:, None]
        if it % 2 == 0: fold(X, pin)
        for S, c in solids:
            d, nn = S(X); c = c - deep * (1 - t); m = (d < c) & (pin > 0)
            if m.any(): X[m] += nn[m] * (c[m] - d[m])[:, None]; s = X[m] - Y[m]; X[m] -= .3 * (s - (s * nn[m]).sum(1)[:, None] * nn[m])     # friction
        V = X - Y; v = np.linalg.norm(V, axis=1)[:, None]; V *= np.minimum(1, .004 / (v + 1e-9))
    for k in range(4): X += (.5 if k % 2 == 0 else -.35) * pin[:, None] * (A @ X - X)                                                    # no creases finer than the model can show
    for k in range(40):
        c_ = fold(X, pin); far(X, LP * (1 + gp), pin, .1 * panel); hem(X, LH * (1 + gh), pin, .3)
        for S, c in solids: d, nn = S(X); X += nn * (np.clip(c - d, 0, None) * (pin > 0))[:, None]
    s = np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1) / L; print('drape: still moving %.2f mm per step; stretch 5%% %.3f, 95%% %.3f; folds touching %d' % (1000 * v.max(), *np.quantile(s, [.05, .95]), c_))
    return X


def follow(P, X0, X1, T, keep=.02):
    """Carry points along with the sheet; the distance to it, such as the cloth's thickness, turns with its surface."""
    b = np.array([[1 - i / 6 - j / 6, i / 6, j / 6] for i in range(7) for j in range(7 - i)]); at = lambda A: np.einsum('kc,fcx->fkx', b, A[T]).reshape(-1, 3); S0, S1 = at(X0), at(X1)
    n0, n1 = (np.einsum('kc,fcx->fkx', b, f.vnormals(A, T)[T]).reshape(-1, 3) for A in (X0, X1)); n0, n1 = (n / (np.linalg.norm(n, axis=1)[:, None] + 1e-9) for n in (n0, n1))
    d, j = Tree(S0).query(P, 6); w = 1 / (d + .002) ** 2; w /= w.sum(1)[:, None]; o = P[:, None] - S0[j]; h = (o * n0[j]).sum(-1, keepdims=True); return ((S1[j] + o + h * (n1[j] - n0[j])) * w[..., None]).sum(1)


def main():
    a = argparse.ArgumentParser(); a.add_argument('cloak'); a.add_argument('out'); a.add_argument('vests', nargs='+'); a.add_argument('--start', required=True); a.add_argument('--helmet', nargs='+', required=True); a.add_argument('--body', required=True)
    a.add_argument('--clear', type=float, default=.016); a.add_argument('--helmet-clear', type=float, default=.009); a.add_argument('--body-clear', type=float, default=.008); a.add_argument('--below'); a.add_argument('--gap', type=float, default=.022)
    a.add_argument('--stiff', type=float, default=.25); a.add_argument('--panel', type=float, default=.5); a.add_argument('--ease', type=float, default=.03); a.add_argument('--cord', type=float, default=.08); a.add_argument('--cord-width', type=float, default=.07); a.add_argument('--room'); a.add_argument('--hold', type=float, default=0); a.add_argument('--steps', type=int, default=1100); a = a.parse_args()
    head, lods = f.load(a.cloak); clean = f.load(a.start)[1]; l = clean[0]; fitted = lods[0]['pts'][:, :3].astype(float)
    fine = lambda p: min(f.load(p)[1], key=lambda l: l['res']); solid = lambda ps, s: np.concatenate([f.sample(v['pts'][:, :3].astype(float), f.tris(v['F']), s) for v in map(fine, ps)])
    P = l['pts'][:, :3].astype(float); X0, T, ids = sheet(l, P); E, _, rim = links(T); t = f.tris(l['F']); pc = f.pieces(P, t); XF = follow(X0, P[ids], fitted[ids], np.unique(T_coarse(T, len(ids)), axis=0))
    lo, hi = np.minimum(X0.min(0), XF.min(0)) - .12, np.maximum(X0.max(0), XF.max(0)) + .08
    buckle = f.ride(P, pc)[3]; dc = Tree(P[buckle]).query(X0)[0]; pin = np.clip((dc - .02) / .04, 0, 1); home = X0 + (fitted[buckle] - P[buckle]).mean(0); hd = np.clip((X0[:, 1] - .56) / .08, 0, 1)
    e0, e1 = (np.linalg.norm(Z[E[:, 0]] - Z[E[:, 1]], axis=1) for Z in (X0, XF)); g = np.bincount(E.ravel(), np.repeat(e1 / e0, 2), len(X0)) / np.bincount(E.ravel(), minlength=len(X0)); A = f.graph(X0, T, np.ones(len(X0), int), np.zeros(len(X0), int))
    for _ in range(40): g = .5 * g + .5 * (A @ g)                                                                                 # the pattern pieces get larger, not lumpier
    soft = np.zeros(len(X0)); end = rim[np.abs(X0[rim, 0]) > .3]
    if a.hold: soft = a.hold * np.clip(1 - Tree(X0[end]).query(X0)[0] / .07, 0, 1)
    room = np.load(a.room)['room'] if a.room else 0
    solids = [(Field(f.sample(*body(a.body), .0025), lo, hi), np.where(dc < .06, .004, a.body_clear + room)), (Field(solid(a.vests, .0025), lo, hi), np.where(dc < .06, .006, a.clear + room)), (Field(solid(a.helmet, .002), lo, hi, h=.003), np.full(len(X0), a.helmet_clear))]
    brim = rim[(X0[rim, 1] > .55) & (X0[rim, 2] < .1)]; cord = np.clip(1 - Tree(X0[brim]).query(X0)[0] / a.cord_width, 0, 1) * np.clip((X0[:, 1] - .53) / .04, 0, 1) * np.clip((.78 - X0[:, 1]) / .06, 0, 1); grow = np.clip(g - 1, -.02, .45) + a.ease - a.cord * cord; kw = dict(stiff=a.stiff, panel=a.panel, gap=a.gap)
    if a.below: B = np.load(a.below)['X1']; X1 = simulate(X0, T, grow, solids, pin * hd, B, soft * 0, deep=.08, sub=a.steps, **kw)
    else: X1 = simulate(X0, T, grow, solids, pin, home, soft, deep=.08, sub=a.steps, **kw)
    for m, c in zip(lods, clean):
        if len(m['pts']): A_ = c['pts'][:, :3].astype(float); U = follow(A_, X0, X1, T); m['pts'][:, :3] = U; m['nor'][:] = c['nor']; f.renormal(m, A_, U)
    f.save(a.out, head, lods); np.savez(a.out[:-4] + '.npz', X0=X0, X1=X1, T=T)


if __name__ == '__main__': main()
