"""Let a fitted cloak hang like cloth. Needs numpy and scipy. Run tools/fit_cloak.py first.

    python tools/drape_cloak.py fitted.p3d out.p3d vest.p3d [vest.p3d ...] --body character.p3d --helmet helmet.p3d [...] [--clear 0.016] [--below other.npz]
    python tools/fit_cloak.py out.p3d out.p3d vest.p3d [...] --helmet helmet.p3d [...] --clear 0.016 --reach 0.02 --draped 1

The outer face of the finest LOD becomes a cloth sheet that falls under gravity onto the vests, the helmets and the
wearer, pinned at the clasp. All LODs then follow that sheet, so triangles, UVs and selections stay as they are.
The second command pushes out whatever still touches.
Each run writes the sheet next to the cloak (out.npz). With --below only the hood is draped, and everything under it
lies as in that other run, so two hoods can share one pair of shoulders. --sheet out.npz skips the simulation and uses that result.

Used for the cloaks in this repo (clearance in m, other options, --draped of the second command):
    None and Light .022 --hold 0 --low .2 --body-clear .032, .7 --body character.p3d     Pads .033, .5     ODST .032, .5
    Sharpshooter .028, 1                 Breacher .028, 1                   one-size .022, 1      A_BaseSec .042 --extra .06, 1
"""
import argparse
import numpy as np
from scipy import ndimage as ndi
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


def simulate(X0, T, solids, pin, soft, extra, bend, start, seconds=1.6, sub=900, seed=3):
    """Position based cloth. solids: (field, clearance per point); pin: 0 fixed, 1 free; extra: how much longer the cloth is than it lies now."""
    E, B, rim = links(T); L = np.linalg.norm(X0[E[:, 0]] - X0[E[:, 1]], axis=1) * (1 + extra[E].mean(1)); LB = np.linalg.norm(X0[B[:, 0]] - X0[B[:, 1]], axis=1) * (1 + extra[B].mean(1))
    jobs = [(E[g], L[g], 1.) for g in colours(E, len(X0))] + [(B[g], LB[g], bend) for g in colours(B, len(X0))]
    r = np.random.default_rng(seed); amp = sum(r.normal() * np.sin(X0 @ (r.normal(size=3) * 45) + r.uniform(0, 6)) for _ in range(8)); X = start.copy(); X += .0012 * (amp * pin)[:, None] * f.vnormals(X0, T)   # a crumple, so that folds start and the sides differ
    V = np.zeros_like(X); dt = seconds / sub; G = np.array([.25, -9.8, .15]) * dt * dt
    for it in range(sub):
        Y = X.copy(); X = X + (V * .994 + G) * pin[:, None]
        for E_, L_, k in jobs:
            a, b = E_.T; d = X[b] - X[a]; n = np.linalg.norm(d, axis=1) + 1e-9; w = pin[a] + pin[b]; c = np.where(n > L_, 1, .5 if k == 1 else 1) * k * (n - L_) / n / np.maximum(w, 1e-6); d *= c[:, None]; X[a] += d * pin[a, None]; X[b] -= d * pin[b, None]
        X += (start - X) * soft[:, None]
        for S, c in solids:
            d, n = S(X); m = (d < c) & (pin > 0)
            if m.any(): X[m] += n[m] * (c[m] - d[m])[:, None]; s = X[m] - Y[m]; X[m] -= .35 * (s - (s * n[m]).sum(1)[:, None] * n[m])     # friction
        if it % 6 == 0:                                                                                                            # folds do not pass through each other
            q = Tree(X).query_pairs(.006, output_type='ndarray')
            if len(q):
                q = q[np.linalg.norm(X0[q[:, 0]] - X0[q[:, 1]], axis=1) > .02]; d = X[q[:, 1]] - X[q[:, 0]]; n = np.linalg.norm(d, axis=1)[:, None] + 1e-6; d *= .25 * (.006 - n) / n; np.add.at(X, q[:, 0], -d * pin[q[:, 0], None]); np.add.at(X, q[:, 1], d * pin[q[:, 1], None])
        V = X - Y
    free = pin.copy(); free[rim] *= .3; A = f.graph(X0, T, np.ones(len(X0), int), np.zeros(len(X0), int))
    for k in range(6):                                                                                                             # no creases finer than the model can show
        X += (.55 if k % 2 == 0 else -.4) * free[:, None] * (A @ X - X)
        for S, c in solids: d, n = S(X); X += n * (np.clip(c - d, 0, None) * (pin > 0))[:, None]
    one = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1); one, n = np.unique(one, axis=0, return_counts=True); one = one[n == 1]; R = f.sp.coo_matrix((np.ones(len(one)), (one[:, 0], one[:, 1])), (len(X),) * 2).tocsr(); R = R + R.T
    R = f.sp.diags(1 / np.maximum(np.asarray(R.sum(1)).ravel(), 1)) @ R; m = np.zeros(len(X)); m[rim] = 1; d = X - start; g = d.copy()
    for _ in range(25): g = np.where(m[:, None] > 0, .5 * g + .5 * (R @ g), g)                                                        # hems hang in long curves, without frayed corners
    near = np.clip(1 - Tree(X0[rim]).query(X0)[0] / .03, 0, 1)[:, None] * pin[:, None]; h = g.copy()
    for _ in range(8): h = np.where(m[:, None] > 0, g, .5 * h + .5 * (A @ h))
    X = start + d + (h - d) * near
    s = np.linalg.norm(X[E[:, 0]] - X[E[:, 1]], axis=1) / L; print('drape: moved up to %.1f cm, mean %.1f cm; still moving %.2f mm per step; stretch 95%% %.3f' % (100 * np.linalg.norm(X - X0, axis=1).max(), 100 * np.linalg.norm(X - X0, axis=1).mean(), 1000 * np.linalg.norm(V, axis=1).max(), np.quantile(s, .95)))
    return X


def follow(P, X0, X1, T, keep=.02):
    """Carry points along with the sheet; the distance to it, such as the cloth's thickness, turns with its surface."""
    b = np.array([[1 - i / 6 - j / 6, i / 6, j / 6] for i in range(7) for j in range(7 - i)]); at = lambda A: np.einsum('kc,fcx->fkx', b, A[T]).reshape(-1, 3); S0, S1 = at(X0), at(X1)
    n0, n1 = (np.einsum('kc,fcx->fkx', b, f.vnormals(A, T)[T]).reshape(-1, 3) for A in (X0, X1)); n0, n1 = (n / (np.linalg.norm(n, axis=1)[:, None] + 1e-9) for n in (n0, n1))
    d, j = Tree(S0).query(P, 6); w = 1 / (d + .002) ** 2; w /= w.sum(1)[:, None]; o = P[:, None] - S0[j]; h = (o * n0[j]).sum(-1, keepdims=True); return ((S1[j] + o + h * (n1[j] - n0[j])) * w[..., None]).sum(1)


def main():
    a = argparse.ArgumentParser(); a.add_argument('cloak'); a.add_argument('out'); a.add_argument('vests', nargs='+'); a.add_argument('--helmet', nargs='+', required=True); a.add_argument('--clear', type=float, default=.016); a.add_argument('--helmet-clear', type=float, default=.007)
    a.add_argument('--body', required=True); a.add_argument('--body-clear', type=float, default=.004); a.add_argument('--below'); a.add_argument('--sheet'); a.add_argument('--hold', type=float, default=.03); a.add_argument('--extra', type=float, default=.05); a.add_argument('--bend', type=float, default=.2); a.add_argument('--low', type=float, default=.6); a = a.parse_args(); head, lods = f.load(a.cloak); l = lods[0]
    fine = lambda p: min(f.load(p)[1], key=lambda l: l['res']); solid = lambda ps, s: np.concatenate([f.sample(v['pts'][:, :3].astype(float), f.tris(v['F']), s) for v in map(fine, ps)]); SV, SHm = solid(a.vests, .0025), solid(a.helmet, .002)
    X0, T, ids = sheet(l, l['pts'][:, :3].astype(float)); lo, hi = X0.min(0) - .12, X0.max(0) + .06; W = f.weights(l); P = l['pts'][:, :3].astype(float); near = Tree(P).query(X0)[1]
    lay = f.outward(P, f.tris(l['F']), W)[1]; pc = f.pieces(P, f.tris(l['F'])); th = np.minimum(Tree(P[(lay == 0) & (pc == 0)]).query(X0)[0], .012)
    stiff = f.ride(P, pc)[3]; dc = Tree(P[stiff]).query(X0)[0]; pin = np.clip((dc - .02) / .04, 0, 1); hd = np.clip((X0[:, 1] - .56) / .08, 0, 1)
    E, _, rim = links(T); soft = np.full(len(X0), .0002); end = rim[np.abs(X0[rim, 0]) > .3]; soft = np.maximum(soft, a.hold * np.clip(1 - Tree(X0[end]).query(X0)[0] / .07, 0, 1)) if len(end) else soft
    solids = [(Field(f.sample(*body(a.body), .0025), lo, hi), np.where(dc < .06, .004, a.body_clear) + th), (Field(SV, lo, hi), np.where(dc < .06, .004, a.clear) + th), (Field(SHm, lo, hi, h=.003), a.helmet_clear + th)]
    start = X0
    if a.below: B = np.load(a.below)['X1']; start = B + (X0 - B) * hd[:, None]; pin = pin * hd
    X1 = np.load(a.sheet)['X1'] if a.sheet else simulate(X0, T, solids, pin, soft, a.extra * (a.low + (1 - a.low) * hd), a.bend, start)
    for m in lods:
        if not len(m['pts']): continue
        A = m['pts'][:, :3].astype(float); U = follow(A, X0, X1, T); t = f.tris(m['F']); q = f.pieces(A, t); s = f.ride(A, q)[3] if q.max() else []
        if len(s): U[s] = A[s] + (U[s] - A[s]).mean(0)
        m['pts'][:, :3] = U; f.renormal(m, A, U)
    f.save(a.out, head, lods); np.savez(a.out[:-4] + '.npz', X0=X0, X1=X1, T=T)


if __name__ == '__main__': main()
