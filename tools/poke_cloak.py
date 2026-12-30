"""Count armor, uniform or helmet that shows through a cloak in different poses. Needs numpy and scipy.

    python tools/poke_cloak.py cloak.p3d [...] --armor vest.p3d [...] --poses poses.npz [--names rest,r_aim] [--hide collarflak,...]

Vests, helmets and characters have to be editable (MLOD). Parts that the vest's class hides go in --hide; proxies are always left out.
poses.npz holds one array per pose and bone, named pose/bone, 3 x 4: the bone's rotation and its shift from the standing pose.
Prints, per pose, how many points of a 4 mm grid can be seen through the cloth, how deep, and how many are on the wearer's left and right.
"""
import argparse, os
import numpy as np
from scipy.spatial import cKDTree as Tree
import fit_cloak as f

VIEW = np.array([(np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)) for e, k in ((.087, 12), (.785, 8), (-.524, 8)) for a in np.arange(k) * 2 * np.pi / k] + [(0, 1, .001)])


def poses(path, names=None):
    z = np.load(path); out = {'rest': {}}
    for k in z.files: p, b = k.split('/'); out.setdefault(p, {})[b] = z[k]
    return {n: out[n] for n in (names or out)}


def skin(P, W, X):
    s = np.zeros(len(P)); Q = np.zeros_like(P)
    for b, w in W.items():
        if b in X: Q += w[:, None] * (P @ X[b][:, :3].T + X[b][:, 3]); s += w
    return np.where((s > 1e-3)[:, None], Q / np.maximum(s, 1e-3)[:, None], P)


def grid(P, T, step):
    """Fixed spots on the triangles, so that they can be followed through the poses."""
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]; n = np.ceil(np.maximum(np.linalg.norm(b - a, axis=1), np.linalg.norm(c - a, axis=1)) / step).astype(int).clip(1, 60); I, U = [], []
    for k in np.unique(n):
        i, j = np.meshgrid(np.arange(k + 1), np.arange(k + 1)); m = i + j <= k; u, v = i[m] / k, j[m] / k; s = np.nonzero(n == k)[0]; I.append(np.repeat(s, len(u))); U.append(np.tile(np.stack([1 - u - v, u, v], 1), (len(s), 1)))
    return np.concatenate(I), np.concatenate(U)


def at(P, T, g): return np.einsum('ij,ijk->ik', g[1], P[T[g[0]]])


class Armor:
    def __init__(s, path, hide=(), low=.12, body=False):
        l = min(f.load(path)[1], key=lambda l: l['res']); s.name = os.path.basename(path)[:-4]; s.P, s.W = l['pts'][:, :3].astype(float), f.weights(l); T = f.shown(l, hide)
        if body: ok = sum(w for b, w in s.W.items() if b in f.BONES) + np.zeros(len(s.P)) > .5; T = T[ok[T].all(1)]
        s.T = T[s.P[T][:, :, 1].max(1) > low]; s.g = grid(s.P, s.T, .006 if body else .004); s.r = at(s.P, s.T, s.g)


class Cloak:
    def __init__(s, path, start, res=1.):
        pick = lambda p: next(l for l in f.load(p)[1] if abs(l['res'] - res) < 1e-3 * max(res, 1)); l, o = pick(path), pick(start)
        s.P, s.T, s.W, O = l['pts'][:, :3].astype(float), f.tris(l['F']), f.weights(l), o['pts'][:, :3].astype(float); T0 = f.tris(o['F']); D, lay, arm = f.outward(O, T0, f.weights(o)); x = (D * np.sign(O[:, :1]) * [1, 0, 0]).sum(1)
        t = ~((lay == 0) | ((arm > .5) & (x < -.1)))[T0].any(1); s.O = T0[t]; s.g = grid(s.P, s.O, .004); s.all = grid(s.P, s.T, .0035); s.r = at(s.P, s.O, s.g); s.head = s.W.get('head', np.zeros(len(s.P)))[s.O[s.g[0]]].mean(1)
        e = np.sort(np.concatenate([s.O[:, [0, 1]], s.O[:, [1, 2]], s.O[:, [2, 0]]]), 1); e, c = np.unique(e, axis=0, return_counts=True); s.rim = np.unique(e[c == 1]); s.sign = np.sign((f.fnormals(O, s.O) * D[s.O].sum(1)).sum())

    def poke(s, a, X):
        """The armor's spots that show through: index, depth and nearest spot of the cloth. Spots of other body parts pressing in are left out."""
        Q = skin(s.P, s.W, X); v = at(skin(a.P, a.W, X), a.T, a.g); S = at(Q, s.O, s.g); n = f.fnormals(Q, s.O); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12
        d, j = Tree(S).query(v, distance_upper_bound=.05); k = np.nonzero(np.isfinite(d))[0]; j = j[k]; h = ((v[k] - S[j]) * n[s.g[0][j]] * s.sign).sum(1); side = np.sqrt(np.maximum(d[k] ** 2 - h ** 2, 0))
        m = (h > .0015) & (side < .006) & (np.linalg.norm(a.r[k] - s.r[j], axis=1) < .06); k, j, h = k[m], j[m], h[m]
        m = Tree(Q[s.rim]).query(S[j])[0] > .012 if len(k) else np.zeros(0, bool); k, j, h = k[m], j[m], h[m]; out = n[s.g[0][j]] * s.sign
        if not len(k): return k, h, j
        near = lambda A: A[Tree(v[k]).query(A, distance_upper_bound=.6)[0] < .6]; A = np.concatenate([v[k], v[::3], near(at(Q, s.T, s.all))]); seen = np.zeros(len(k), bool); c0 = A.mean(0)
        for w in VIEW:                                                                                # seen from any of 29 directions on the outer side of the cloth, past the cloth and the armor itself
            w = w / np.linalg.norm(w); u = np.cross((0, 1, 0), w); u /= np.linalg.norm(u); t = np.cross(w, u); ij = np.floor(np.stack([(A - c0) @ u, (A - c0) @ t], 1) / .005).astype(int) + 400; ok = ((ij >= 0) & (ij < 800)).all(1)
            q = np.where(ok, ij[:, 0] * 800 + ij[:, 1], 0); z = (A - c0) @ w; b = np.full(640000, -9.); np.maximum.at(b, q[ok], z[ok]); seen |= ok[:len(k)] & (z[:len(k)] > b[q[:len(k)]] - .003) & (out @ w > .15)
        return k[seen], h[seen], j[seen]


def helmet(cloak, path, X, res=1., top=.42):
    """Depth by which spots of a helmet lie beyond the cloth, looking out from the middle of the head. A fold of the hood does not fool it."""
    l = next(l for l in f.load(cloak)[1] if abs(l['res'] - res) < 1e-3 * max(res, 1)); P, T = l['pts'][:, :3].astype(float), f.tris(l['F']); T = T[P[T][:, :, 1].max(1) > top]; Q = skin(P, f.weights(l), X); h = min(f.load(path)[1], key=lambda l: l['res'])
    S = f.sample(h['pts'][:, :3].astype(float), f.shown(h), .004); S = S[::max(1, len(S) // 6000)]; c = np.stack([0 * S[:, 0], S[:, 1].clip(.60, .72), S[:, 2].clip(-.02, .02)], 1); M = X.get('head', np.eye(3, 4)); s, c = (V @ M[:, :3].T + M[:, 3] for V in (S, c))
    d = s - c; L = np.linalg.norm(d, axis=1); d /= L[:, None]; A, B, C = Q[T[:, 0]], Q[T[:, 1]], Q[T[:, 2]]; e1, e2 = B - A, C - A; deep = np.zeros(len(s))
    for k in range(0, len(s), 300):
        D, O = d[k:k + 300, None], c[k:k + 300, None]; q = np.cross(D, e2); g = (q * e1).sum(-1); g = np.where(abs(g) < 1e-12, 1e-12, g); o = O - A; u = (o * q).sum(-1) / g; r = np.cross(o, e1); v = (D * r).sum(-1) / g; t = (e2 * r).sum(-1) / g
        t = np.where((u >= 0) & (v >= 0) & (u + v <= 1) & (t > .03) & (t < L[k:k + 300, None] + .03), t, 0).max(1); deep[k:k + 300] = np.where(t > 0, L[k:k + 300] - t, 0)      # the outermost cloth on the way, up to 3 cm past the helmet
    m = deep > .0005; return S[m], deep[m]


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); a.add_argument('cloaks', nargs='+'); a.add_argument('--armor', nargs='+', required=True); a.add_argument('--start', required=True); a.add_argument('--poses', required=True)
    a.add_argument('--names'); a.add_argument('--hide', default=''); a.add_argument('--body', action='store_true', help='the armor files are characters'); a.add_argument('--res', type=float, default=1.); a = a.parse_args(); P = poses(a.poses, a.names and a.names.split(','))
    for v in a.armor:
        v = Armor(v, a.hide.split(','), body=a.body)
        for c in a.cloaks:
            C = Cloak(c, a.start, a.res); out = []
            for n, X in P.items(): k, h, j = C.poke(v, X); k, h = k[C.head[j] < .1], h[C.head[j] < .1]; out.append('%s %d' % (n, len(k)) + (' (%.0f mm, left %d right %d)' % (1000 * h.max(), (v.r[k, 0] > 0).sum(), (v.r[k, 0] < 0).sum()) if len(k) else ''))
            print('%-18s %-34s' % (v.name, os.path.basename(c)), ' | '.join(out), flush=True)


if __name__ == '__main__': main()
