"""Last repairs on a finished cloak, for what only shows once a soldier moves. Needs numpy and scipy.

    python tools/pose_cloak.py cloak.p3d out.p3d --start original.p3d --poses poses.npz [--rifle rifle.npz]

original.p3d is the cloak that tools/drape_cloak.py started from. poses.npz holds one array per pose and bone, named pose/bone,
3 x 4: the bone's rotation and its shift from the standing pose. rifle.npz holds points on a held rifle, one array per pose.
1. room:   the front of the cloth is lifted a little where the rifle's stock would come through it.
2. straps: strap pieces that were stretched over the open side of the sleeve are cut out.
3. lining: where a fold pushes the lining through the outer cloth it lies right on the back of it and bends the same way.
           Arma leaves out faces that point away, so the two never fight.
"""
import argparse
import struct
import numpy as np
from scipy.spatial import cKDTree as Tree
import fit_cloak as f
from tidy_cloak import crossing, foot, nudge


def skin(P, M, bones, X):
    s = np.zeros(len(P)); Q = np.zeros_like(P)
    for b, w in zip(bones, M.T):
        if b in X: Q += w[:, None] * (P @ X[b][:, :3].T + X[b][:, 3]); s += w
    return np.where((s > 1e-3)[:, None], Q / np.maximum(s, 1e-3)[:, None], P)


def line(l, o, poses, reach=.03, rounds=10):
    P0, X = o['pts'][:, :3].astype(float), l['pts'][:, :3].astype(float); T = f.tris(o['F']); W = f.weights(l); pc = f.pieces(P0, T); lay = f.outward(P0, T, f.weights(o))[1]
    main = pc == 0; To = T[(main & (lay == 1))[T].all(1)]; Ti = T[main[T[:, 0]] & ~((lay == 1)[T]).all(1)]; inner = np.nonzero(main & (lay == 0))[0]
    if not len(inner) or not len(To): return
    outer = np.unique(To); d, j = Tree(X[outer]).query(X[inner]); twin = outer[j]                     # the outer point right above each lining point
    bones = [b for b in W if b in f.BONES]; M = np.stack([W[b] for b in bones], 1); M0 = M.copy(); at = np.full(len(P0), -1); at[inner] = np.arange(len(inner)); on = np.zeros(len(inner), bool)
    A = np.concatenate([To, Ti]); first = None; Y = X.copy(); best = None
    for r in range(rounds + 1):
        bad = np.zeros(len(P0), bool); n = 0
        for p in poses.values():
            i, j = crossing(skin(Y, M, bones, p), A); m = (i < len(To)) & (j >= len(To)); n += len(np.unique(j[m])); bad[A[j[m]].ravel()] = True
        first = n if first is None else first
        if best is None or n < best[0]: best = n, Y.copy(), M.copy(), on.copy()
        b = at[np.nonzero(bad)[0]]; b = b[(b >= 0)]; b = b[~on[b] & (d[b] < reach)]
        if not n or r == rounds or not len(b): break
        on[b] = True; Y[inner[b]] = X[twin[b]]; M[inner[b]] = M[twin[b]]
    n, Y, M, on = best; Tm = T[main[T[:, 0]]]; goal = len(crossing(X, Tm)[0])
    for _ in range(8):                                                                               # standing, the lining must not touch the cloth: try those points the other way
        i, j = crossing(Y, Tm)
        if not len(i): break
        b = at[np.unique(Tm[np.r_[i, j]])]; b = b[b >= 0]; done = True
        for q in b[d[b] < reach]:
            v = inner[q]; k = np.nonzero((Tm == v).any(1))[0]; was = len(crossing(Y, Tm, k)[0]); old = Y[v].copy()
            if not was: continue
            Y[v] = X[v] if on[q] else X[twin[q]]; now = len(crossing(Y, Tm, k)[0])
            if now < was: on[q] = ~on[q]; M[v] = M[twin[q]] if on[q] else M0[v]; done = False
            else: Y[v] = old
        if done: break
    G = f.graph(P0, T, lay, pc)
    for _ in range(4):                                                                               # what is left goes back to how it was, a little wider each time
        i, j = crossing(Y, Tm)
        if goal or not len(i): break
        b = np.zeros(len(P0)); b[Tm[np.r_[i, j]].ravel()] = 1
        for _ in range(2): b = np.maximum(b, G @ b > 0)
        b = (b[inner] > 0) & on; on &= ~b; Y[inner[b]] = X[inner[b]]; M[inner[b]] = M0[inner[b]]
    if l['res'] < 4 and len(crossing(Y, Tm)[0]):
        Z = nudge(Y, Tm, np.unique(P0.round(5), axis=0, return_inverse=True)[1].ravel(), f.outward(P0, T, f.weights(o))[0], G, .012)
        if len(crossing(Z, Tm)[0]) < len(crossing(Y, Tm)[0]): Y = Z
    stand = len(crossing(Y, Tm)[0])
    print('LOD %-7g lining through the cloth over %d poses: %d triangles before, %d after; %d of %d lining points moved, %.1f mm at most; standing %d crossings, before %d' % (l['res'], len(poses), first, n, on.sum(), len(on), 1000 * np.linalg.norm(Y - X, axis=1).max(), stand, goal))
    f.set_weights(l, {b: w for b, w in zip(bones, f.limit(M).T)}); l['pts'][:, :3] = Y; f.renormal(l, X, Y)


def room(l, o, poses, rifle, gap=.004, wide=.05, rounds=40):
    """Lift the outer cloth of the finest level off the rifle. Returns the points it was worked out on and how far each moves."""
    P0, X = o['pts'][:, :3].astype(float), l['pts'][:, :3].astype(float); T = f.tris(o['F']); W = f.weights(l); pc = f.pieces(P0, T); D, lay, _ = f.outward(P0, T, f.weights(o)); outer = (pc == 0) & (lay == 1); To = T[outer[T].all(1)]
    bones = [b for b in W if b in f.BONES]; M = np.stack([W[b] for b in bones], 1); way = np.sign((f.vnormals(P0, To) * D)[outer].sum()); one = np.unique(X.round(5), axis=0, return_inverse=True)[1].ravel()
    e = np.sort(np.concatenate([To[:, [0, 1]], To[:, [1, 2]], To[:, [2, 0]]]), 1); u, c = np.unique(one[e].reshape(-1, 2), axis=0, return_counts=True); rim = np.isin(one, u[c == 1])
    ids = np.nonzero(outer)[0]; dist = np.linalg.norm(X[ids][:, None] - X[ids][None], axis=2); K = np.exp(-(dist / wide) ** 2); move = np.zeros_like(X); most = 0
    def inside(Y, p, S):
        Q = skin(Y, M, bones, poses[p]); n = f.fnormals(Q, To) * way; n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12; S = S[Tree(Q[ids]).query(S)[0] < .06]
        if not len(S): return Q, None
        t, g = foot(S, Q, To)[:2]; at = np.einsum('pc,pcx->px', g, Q[To[t]]); v = S - at; h = (v * n[t]).sum(1); edge = ((g > .02) & ~rim[To[t]]).sum(1) == 0; side = np.linalg.norm(v - h[:, None] * n[t], axis=1); ok = (h > -gap) & (h < .05) & ~edge & (side < .006); return Q, (t[ok], g[ok], h[ok], n)
    for r in range(rounds):
        deep = 0
        for p, S in rifle.items():
            Q, a = inside(X + move, p, S)
            if a is None or not len(a[0]): continue
            t, g, h, n = a; k = h.argmax(); deep = max(deep, h[k]); need = h[k] + gap; v = To[t[k]][g[k].argmax()]; w = K[:, np.searchsorted(ids, v)]
            A = sum(M[ids, i][:, None, None] * poses[p][b][:, :3] for i, b in enumerate(bones) if b in poses[p]); nv = f.vnormals(Q, To)[ids] * way; nv = K @ nv; nv /= np.linalg.norm(nv, axis=1)[:, None]
            top = (g[k] * K[np.searchsorted(ids, To[t[k]]), np.searchsorted(ids, v)]).sum(); move[ids] += np.linalg.solve(A + 1e-9 * np.eye(3), (w * need / top)[:, None, None] * nv[:, :, None])[:, :, 0]
        if not r: first = deep
        if deep <= 0: break
    print('LOD %-7g rifle through the cloth: %.1f mm before, %.1f after; cloth lifted %.1f mm at most, %d points by over 2 mm' % (l['res'], 1000 * first, 1000 * deep, 1000 * np.linalg.norm(move, axis=1).max(), (np.linalg.norm(move, axis=1) > .002).sum())); return X[ids], move[ids]


def lift(l, o, at, move):
    """Every level, lining and straps follow the cloth right next to them; the buckle stays in one piece."""
    X = l['pts'][:, :3].astype(float); P0 = o['pts'][:, :3].astype(float); T = f.tris(o['F']); pc = f.pieces(P0, T); d, i = Tree(at).query(X, 6); w = 1 / (d + 1e-4) ** 2; m = (w[:, :, None] * move[i]).sum(1) / w.sum(1)[:, None]
    stiff = f.ride(P0, pc)[3] if pc.max() else []
    if len(stiff): m[stiff] = m[stiff].mean(0)
    l['pts'][:, :3] = X + m; f.renormal(l, X, X + m)


def cut(l, o, far=4, least=.08):
    """Take out strap faces with an edge over 8 cm that was at most a quarter of that on the original."""
    P0, X = o['pts'][:, :3].astype(float), l['pts'][:, :3].astype(float); pc = f.pieces(P0, f.tris(o['F'])); raw = l['raw']; at = 0; keep = []; parts = []; corner = []
    for q in l['F']:
        q = np.array(q); a, b = np.linalg.norm(X[q] - X[np.roll(q, 1)], axis=1), np.linalg.norm(P0[q] - P0[np.roll(q, 1)], axis=1); e = raw.index(b'\0', raw.index(b'\0', at + 72) + 1) + 1
        keep.append(not (pc[q[0]] > 0 and ((a > least) & (a > far * b)).any())); parts.append(raw[at:e]); corner += [keep[-1]] * len(q); at = e
    keep = np.array(keep); n, nf = len(l['pts']), len(keep)
    if keep.all(): return
    for t in l['tags']:
        if t[1][:1] != b'#' and len(t[2]) == n + nf: t[2] = t[2][:n] + np.frombuffer(t[2][n:], 'u1')[keep].tobytes()
        elif t[1] == b'#UVSet#': t[2] = t[2][:4] + np.frombuffer(t[2][4:], '<f4').reshape(-1, 2)[np.array(corner)].tobytes()
        elif t[1] not in (b'#EndOfFile#', b'#Property#', b'#SharpEdges#', b'#Mass#') : raise SystemExit('tag %r holds something per face' % t[1])
    l['raw'] = b''.join(p for p, k in zip(parts, keep) if k); l['F'] = [q for q, k in zip(l['F'], keep) if k]; l['N'] = [q for q, k in zip(l['N'], keep) if k]; l['head'] = l['head'][:20] + struct.pack('<I', keep.sum()) + l['head'][24:]
    print('LOD %-7g %d stretched strap faces cut out of %d faces' % (l['res'], (~keep).sum(), nf))


def main():
    a = argparse.ArgumentParser(); a.add_argument('cloak'); a.add_argument('out'); a.add_argument('--start', required=True); a.add_argument('--poses', required=True); a.add_argument('--rifle'); a.add_argument('--fine', type=float, default=.015, help='the same for the finest level and the first person one'); a.add_argument('--reach', type=float, default=.0056, help='how far a lining point may move on the coarser levels'); a = a.parse_args()
    z = np.load(a.poses); poses = {}
    for n in z.files: p, b = n.split('/'); poses.setdefault(p, {})[b] = z[n]
    head, lods = f.load(a.cloak); start = f.load(a.start)[1]
    if a.rifle:
        i = min((i for i, l in enumerate(lods) if len(l['pts'])), key=lambda i: lods[i]['res']); z = np.load(a.rifle); at, move = room(lods[i], start[i], poses, {p: z[p] for p in z.files})
        for l, o in zip(lods, start):
            if len(l['pts']) and (l['res'] < 4 or l['res'] == 1100): lift(l, o, at, move)              # further away nobody sees the rifle, and the shadow stays a closed shape
    for l, o in zip(lods, start):
        if len(l['pts']) and l['res'] < 9999:
            if l['res'] != 4: line(l, o, poses, a.fine if l['res'] in (1, 1100) else a.reach)
            cut(l, o)
    f.save(a.out, head, lods)


if __name__ == '__main__': main()
