"""Rebuild the lining, straps and buckle of a draped cloak from its outer face, and pull apart cloth that still crosses. Needs numpy and scipy.

    python tools/tidy_cloak.py draped.p3d out.p3d --start original.p3d --helmet helmet.p3d [...] [--thick 0.005]

original.p3d is the cloak that tools/drape_cloak.py started from. It has the same triangles and no cloth through cloth, so it
says where each lining point sits behind the outer face, how the straps lie on the cloth and which way is out.
Check the result with tools/check_cloak.py.
"""
import argparse
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.spatial import cKDTree as Tree
import fit_cloak as f
from drape_cloak import follow
from poke_cloak import skin


def crossing(X, T, only=None):
    """Pairs of triangles that pass through each other and share no corner. only: just the pairs of these triangles with any other."""
    W = np.unique(X.round(6), axis=0, return_inverse=True)[1].ravel()[T]; A = X[T]; c = A.mean(1); r = np.linalg.norm(A - c[:, None], axis=2).max(1); N = np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0])
    if only is None: k = Tree(c).query_ball_point(c, r + r.max()); i = np.repeat(np.arange(len(T)), [len(x) for x in k]); j = np.concatenate(k).astype(int)
    else: i, j = (x.ravel() for x in np.meshgrid(only, np.arange(len(T)), indexing='ij'))
    m = (i != j) & (((c[i] - c[j]) ** 2).sum(1) < (r[i] + r[j]) ** 2); i, j = i[m], j[m]; m = ~(W[i][:, :, None] == W[j][:, None, :]).any((1, 2)); i, j = i[m], j[m]
    def cut(i, j):
        hit = np.zeros(len(i), bool); B, n = A[j], N[j]
        for a in range(3):
            p, q = A[i, a], A[i, (a + 1) % 3]; d0, d1 = ((p - B[:, 0]) * n).sum(1), ((q - B[:, 0]) * n).sum(1); s = d0 * d1 < 0; h = p + (d0 / np.where(s, d0 - d1, 1))[:, None] * (q - p)
            for e in range(3): s &= (np.cross(B[:, (e + 1) % 3] - B[:, e], h - B[:, e]) * n).sum(1) > 0
            hit |= s
        return hit
    m = cut(i, j) if only is None else cut(i, j) | cut(j, i); return i[m], j[m]


def nudge(X, T, one, D, A, far, sweeps=8):
    """Move the points where cloth crosses, one by one and by no more than far, each to where the fewest triangles cross."""
    X = X.copy(); home = X.copy(); r = np.random.default_rng(1)
    for _ in range(sweeps):
        i, j = crossing(X, T)
        if not len(i): break
        for g in r.permutation(np.unique(one[np.r_[T[i].ravel(), T[j].ravel()]])):
            m = one == g; near = np.nonzero(m[T].any(1))[0]; q, d = X[m][0].copy(), D[m][0]; was = len(crossing(X, T, near)[0])
            if not was: continue
            side = np.cross(d, r.normal(size=3)); side /= np.linalg.norm(side) + 1e-9; up = np.cross(d, side); av = (A[np.nonzero(m)[0][0]] @ X) - q; tries = [k * v for v in (d, -d, side, -side, up, -up) for k in (.002, .004, .007, .011, .016, .024)] + [.3 * av, .6 * av, av]; best = (was, 0, q)
            for t in tries:
                p = q + t; o = np.linalg.norm(p - home[m][0])
                if o > far: continue
                X[m] = p; best = min(best, (len(crossing(X, T, near)[0]), o, p), key=lambda b: b[:2])
            X[m] = best[2]
    return X


def foot(p, X, T, way=None, near=60):
    """Closest triangle of (X, T) to each point, with barycentric weights. way: only triangles that face about this way count as close."""
    A = X[T]; k = Tree(A.mean(1)).query(p, min(near, len(T)))[1]; a, b, c = (A[k][:, :, i] for i in range(3)); g = np.array([[i, j] for i in range(13) for j in range(13 - i)]) / 12; g = np.c_[1 - g.sum(1), g]
    d = np.linalg.norm(np.einsum('gc,pkcx->pkgx', g, A[k]) - p[:, None, None], axis=3); d += 0 if way is None else (.06 * np.clip(.5 - np.einsum('pkx,px->pk', way[0][k], way[1]), 0, 1))[:, :, None]; m = d.reshape(len(p), -1).argmin(1); t, g_ = np.divmod(m, len(g)); r = np.arange(len(p)); return k[r, t], g[g_]


def frames(X, T, n):
    """An orthonormal frame per triangle, with the smooth normal of its points as the way out."""
    z = n[T].mean(1); z /= np.linalg.norm(z, axis=1)[:, None] + 1e-12; x = X[T[:, 1]] - X[T[:, 0]]; x -= (x * z).sum(1)[:, None] * z; x /= np.linalg.norm(x, axis=1)[:, None] + 1e-12; return np.stack([x, np.cross(z, x), z], 2)


def rigid(A, B):
    """A moved onto B without bending it."""
    a, b = A.mean(0), B.mean(0); u, _, v = np.linalg.svd((A - a).T @ (B - b)); d = np.diag([1, 1, np.sign(np.linalg.det(u @ v))]); return (A - a) @ (u @ d @ v) + b


def cover(X, T, keep, Z, R, N, tol=.001, steps=30, over=0., deep=.07):
    """Raise the points of the cloth (X, T) until no part of its triangles lies under the finer cloth (Z, R) with the normals N, or less than over m above it. What lies deeper than deep is another fold. keep: 0 where a point may not move."""
    g = np.array([(i, j, 8 - i - j) for i in range(9) for j in range(9 - i)]) / 8; h3 = np.array([(i, j, 12 - i - j) for i in range(13) for j in range(13 - i)]) / 12; S = (h3 @ Z[R]).reshape(-1, 3); n = (h3 @ N[R]).reshape(-1, 3); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12; t = Tree(S); X = X.copy()
    for _ in range(steps):
        q = g @ X[T]; d, j = t.query(q.reshape(-1, 3), distance_upper_bound=.07); ok = np.isfinite(d); j = np.where(ok, j, 0); v = q.reshape(-1, 3) - S[j]; h = (v * n[j]).sum(1); side = np.linalg.norm(v - h[:, None] * n[j], axis=1)
        m = ok & (h < over - tol) & (h > -deep) & (side < np.maximum(.005, .35 * -h)); need = np.where(m, over + tol - h, 0).reshape(len(T), len(g)) * .6; need *= keep[T].min(1)[:, None]
        if need.max() < tol: break
        push = np.zeros(len(X)); way = np.zeros((len(X), 3)); a = need[:, :, None] * g[None] / (g ** 2).sum(1)[None, :, None]; dirs = n[j].reshape(len(T), len(g), 3)
        for c in range(3): np.maximum.at(push, T[:, c], a[:, :, c].max(1)); np.add.at(way, T[:, c], (dirs * a[:, :, c][:, :, None]).sum(1))
        X += way / (np.linalg.norm(way, axis=1)[:, None] + 1e-12) * push[:, None]
    return X


def outside(X, D, T): N = f.vnormals(X, T); return N * np.sign((N * D).sum())


def tidy(l, o, thick, lead=None):
    P0, P = o['pts'][:, :3].astype(float), l['pts'][:, :3].astype(float); T = f.tris(o['F']); W = f.weights(l); pc = f.pieces(P0, T); D0, lay, _ = f.outward(P0, T, f.weights(o)); stiff = f.ride(P0, pc)[3] if pc.max() else []
    if lead:                                                                                     # and lie on it, not under it, with the same bones: the original's own levels differ by 1 cm and more
        P = follow(P0, *lead[:3]); Z, R, N, B = lead[1], lead[2], lead[3], lead[4]; up = (pc == 0) & (lay == 1); hd = np.maximum(W.get('head', np.zeros(len(P))), (P[:, 1] > .60) * 1.); free = 1 - np.clip(hd / .25, 0, 1); Tu = T[up[T].all(1)]; P = cover(P, Tu, free, Z, R, N)
        i = np.nonzero(up & (free > 0))[0]; t_, g_ = foot(P[i], Z, R)
        for b in set(B) | {b for b in W if b in f.BONES}: W.setdefault(b, np.zeros(len(P))); W[b][i] = free[i] * np.einsum('pc,pc->p', g_, B.get(b, np.zeros(len(Z)))[R[t_]]) + (1 - free[i]) * W[b][i]
    X = P.copy(); main = pc == 0; outer = main & (lay == 1); inner = np.nonzero(main & (lay == 0))[0]; To = T[outer[T].all(1)]; Tm = T[main[T].all(1)]
    if not len(inner) or not len(To): return None
    way = np.sign((f.vnormals(P0, To) * D0)[outer].sum()); at = lambda A: f.vnormals(A, To) * way; rest = np.nonzero(~outer)[0]; fn = f.fnormals(P0, To) * way; fn /= np.linalg.norm(fn, axis=1)[:, None] + 1e-12; t, g = foot(P0[rest], P0, To, (fn, D0[rest])); at0 = np.einsum('pc,pcx->px', g, P0[To[t]]); off = np.einsum('pxk,px->pk', frames(P0, To, at(P0))[t], P0[rest] - at0)
    lin = main[rest]; flat = np.hypot(off[:, 0], off[:, 1]); off[lin, 2] = -np.minimum(np.abs(off[lin, 2]), thick); off[lin, :2] *= np.minimum(1, thick / (flat[lin] + 1e-9))[:, None]; keep = np.ones(len(rest)); step = np.median(np.linalg.norm(P0[To[:, 0]] - P0[To[:, 1]], axis=1))
    G = f.graph(P0, T, lay, pc); O = f.graph(P0, To, lay, pc); one = np.unique(P0.round(5), axis=0, return_inverse=True)[1].ravel(); spread = f.sp.coo_matrix((np.ones(len(one)), (np.arange(len(one)), one))).tocsr(); join = lambda A: (spread @ (spread.T @ A)) / (spread @ (spread.T @ np.ones(len(A))))[:, None]
    def build(X):
        F = frames(X, To, at(X))[t]; X[rest] = np.einsum('pc,pcx->px', g, X[To[t]]) + np.einsum('pxk,pk->px', F, off * np.where(lin, keep, 1)[:, None])
        if len(stiff): X[stiff] = rigid(P0[stiff], X[stiff])
        if pc.max(): hold(X)
    allowed = len(np.unique(crossing(P0, Tm)[0]))
    dist = Tree(P0[stiff]).query(P0)[0] if len(stiff) else np.full(len(P0), 9.); strap = (~main) & (dist < .12) & ~np.isin(np.arange(len(P0)), stiff)
    def hold(X):                                                                                 # the straps leave the buckle where it ends and come down onto the cloth
        if not strap.any() or not len(stiff): return
        u, _, v = np.linalg.svd((P0[stiff] - P0[stiff].mean(0)).T @ (X[stiff] - X[stiff].mean(0))); d = np.diag([1, 1, np.sign(np.linalg.det(u @ v))]); r = (P0[strap] - P0[stiff].mean(0)) @ (u @ d @ v) + X[stiff].mean(0)
        k = np.clip(1 - (dist[strap] - .004) / .03, 0, 1)[:, None]; X[strap] = k * r + (1 - k) * X[strap]
    build(X); n0 = None; best = (1e9, X); u0 = np.where(outer[:, None], P - P0, 0); clean = X.copy()
    for wide, soften in ((.05, 3), (.03, 1)):                                                     # small repairs, the best result counts
        keep[:] = 1; X = clean.copy(); build(X); soft = np.zeros(len(P)); us = u0.copy()
        for it in range(24):
            i, j = crossing(X, Tm); n = len(np.unique(np.r_[i, j])); n0 = n if n0 is None else n0; best = min(best, (n, X.copy()) if np.linalg.norm(X - clean, axis=1)[outer].max() < .025 else best, key=lambda b: b[0])
            if not n: break
            bad = np.zeros(len(P)); bad[np.unique(np.r_[Tm[i].ravel(), Tm[j].ravel()])] = 1; bad = np.maximum(bad, .5 * (G @ bad > .1)); bad = join(bad[:, None])[:, 0]
            keep[:] = np.maximum(keep * (1 - .3 * bad[rest]), .12)
            if it >= 4:                                                                          # still crossing with a thin lining: let the outer face there move as one with what surrounds it, as nothing crossed at the start
                for _ in range(soften): us = .4 * us + .6 * (O @ us)
                b = bad * outer
                for _ in range(int(np.ceil(wide / step))): b = np.maximum(b, .9 * (O @ b))
                soft = np.minimum(1, soft + .15 * b); X = np.where(outer[:, None], P0 + u0 + soft[:, None] * (us - u0), X)
            build(X)
        if best[0] <= allowed: break
    if best[0] > allowed:
        Y = nudge(best[1], Tm, one, D0, G, .024 if lead else .012); n = len(np.unique(np.r_[crossing(Y, Tm)])); best = min(best, (n, Y), key=lambda b: b[0])
    X = best[1]; print('LOD %-7g cloth through cloth: %d triangles before, %d after %d repairs; outer face moved %.1f mm at most' % (l['res'], n0, best[0], it, 1000 * np.linalg.norm(X - P, axis=1)[outer].max()))
    names = [b for b in W if b in f.BONES]; M = np.stack([W[b] for b in names], 1); M[rest] = np.einsum('pc,pcb->pb', g, M[To[t]])                                          # lining and straps move with the cloth right above them
    if len(stiff): M[stiff] = M[stiff].mean(0)
    if strap.any() and len(stiff): k = np.clip(1 - (dist[strap] - .004) / .03, 0, 1)[:, None]; M[strap] = k * M[stiff[0]] + (1 - k) * M[strap]
    f.set_weights(l, {b: w for b, w in zip(names, f.limit(M).T)}); l['pts'][:, :3] = X; l['nor'][:] = o['nor']; f.renormal(l, P0, X); return P0, X, To, at(X), {b: w for b, w in f.weights(l).items() if b in f.BONES}


def again(l, o):
    """Pull apart what a later step made cross."""
    X = l['pts'][:, :3].astype(float); P0 = o['pts'][:, :3].astype(float); T = f.tris(o['F']); pc = f.pieces(P0, T); D, lay, _ = f.outward(P0, T, f.weights(o)); Tm = T[(pc == 0)[T].all(1)]
    if len(crossing(X, Tm)[0]) <= len(crossing(P0, Tm)[0]): return
    Y = nudge(X, Tm, np.unique(P0.round(5), axis=0, return_inverse=True)[1].ravel(), D, f.graph(P0, T, lay, pc), .02); l['pts'][:, :3] = Y; f.renormal(l, X, Y)


def settle(l, o, lead, moves, cap=.02, top=.60, over=0., soft=0, keep=1.):
    """The last word for a coarser level: in no pose does it lie under the finest one. The lining goes along."""
    P0, X = o['pts'][:, :3].astype(float), l['pts'][:, :3].astype(float); T = f.tris(o['F']); pc = f.pieces(P0, T); _, lay, _ = f.outward(P0, T, f.weights(o)); W = f.weights(l); up = (pc == 0) & (lay == 1); Tu = T[up[T].all(1)]; Z, R, N, B = lead[1:]
    free = 1 - np.clip(np.maximum(W.get('head', np.zeros(len(X))), (X[:, 1] > top) * 1.) / .25, 0, 1); Y = X.copy()
    free = free * keep
    if (pc != 0).any(): free *= np.clip((Tree(X[(pc != 0) & (X[:, 1] < .62)]).query(X)[0] - .015) / .03, 0, 1) if ((pc != 0) & (X[:, 1] < .62)).any() else 1   # the buckle stays on top
    e = np.unique(np.sort(np.concatenate([Tu[:, [0, 1]], Tu[:, [1, 2]], Tu[:, [2, 0]]]), 1), axis=0); near = Tree(X[up]).query_pairs(1e-4, output_type='ndarray'); e = np.concatenate([e, np.nonzero(up)[0][near]]); deg = np.bincount(e.ravel(), minlength=len(X))[:, None] + 1.
    def spread(d, n=8):                                                                          # stiff cloth: what lifts one point lifts the cloth around it
        for _ in range(n): t = d.copy(); np.add.at(t, e[:, 0], d[e[:, 1]]); np.add.at(t, e[:, 1], d[e[:, 0]]); d = t / deg
        return d
    for turn, M in [(k, M) for k in range(4) for M in moves]:
        A = np.tile(np.eye(3) * 1e-6, (len(X), 1, 1))
        for b, w in W.items():
            if b in f.BONES: A += w[:, None, None] * M.get(b, np.eye(3, 4))[:, :3]
        q, z = (skin(Y, W, M), skin(Z, B, M)) if M else (Y, Z); d = cover(q, Tu, free, z, R, f.vnormals(z, R) * np.sign((f.vnormals(Z, R) * N).sum()), .001 if not M else .003, 12, {3: .003, 4: .007}.get(int(l['res']), 0) + over, .07 if not M else .012 + 4 * over) - q; d = np.linalg.solve(A, d[:, :, None])[:, :, 0]; d = spread(d, (12, 8, 3, 2 if soft else 0)[turn]) * free[:, None]; h = np.linalg.norm(d, axis=1); Y += d * np.minimum(1, cap / np.maximum(h, 1e-9))[:, None]
        d = Y - X; h = np.linalg.norm(d, axis=1); Y = X + d * np.minimum(1, cap / np.maximum(h, 1e-9))[:, None]
        if soft and M is moves[-1] and turn < 3:                                                  # raised cloth lies smooth, not in creases: it keeps the shape it had, only higher
            h = np.linalg.norm(Y - X, axis=1); w = np.clip(spread(h[:, None], 4)[:, 0] / .006, 0, 1)[:, None] * free[:, None] * .7
            for _ in range(soft):
                t = Y.copy(); np.add.at(t, e[:, 0], Y[e[:, 1]]); np.add.at(t, e[:, 1], Y[e[:, 0]]); b = X.copy(); np.add.at(b, e[:, 0], X[e[:, 1]]); np.add.at(b, e[:, 1], X[e[:, 0]]); Y = Y + w * ((t / deg - Y) - .5 * (b / deg - X))
    d = Y - X; low = np.nonzero((pc == 0) & (lay == 0))[0]; u = np.nonzero(up)[0]; e, k = Tree(X[u]).query(X[low], 4); w = 1 / (e + .001) ** 2; Y[low] += (d[u][k] * (w / w.sum(1)[:, None])[:, :, None]).sum(1); l['pts'][:, :3] = Y; f.renormal(l, X, Y)
    print('LOD %-7g laid on the finest level: moved %.1f mm at most' % (l['res'], 1000 * np.linalg.norm(d, axis=1).max()))


def coarser(job):
    l, o, thick, lead, box, moves = job; tidy(l, o, thick, lead)
    if box and not 9999 < l['res'] < 20000: f.hood(l, box, .004, cap=.05); again(l, o)
    settle(l, o, lead, moves[:1] if 9999 < l['res'] < 20000 else moves); return l


def main():
    a = argparse.ArgumentParser(); a.add_argument('cloak'); a.add_argument('out'); a.add_argument('--start', required=True); a.add_argument('--helmet', nargs='+', help='keep the coarser levels clear of these'); a.add_argument('--thick', type=float, default=.005); a.add_argument('--poses', help='npz as for poke_cloak.py: the coarser levels cover what the finest covers in these, too'); a.add_argument('--names', default='r_aim,r_crouch'); a.add_argument('--finest', action='store_true', help='for tests: leave the coarser levels as they are'); a = a.parse_args(); head, lods = f.load(a.cloak)
    box = None; moves = [{}]
    if a.poses: z = np.load(a.poses); moves += [{k.split('/')[1]: z[k] for k in z.files if k.split('/')[0] == n} for n in a.names.split(',')]
    if a.helmet:
        S = np.concatenate([f.sample(h['pts'][:, :3].astype(float), f.tris(h['F']), .001) for h in (min(f.load(p)[1], key=lambda l: l['res']) for p in a.helmet)]); box = f.Solid(S, S.min(0) - .15, S.max(0) + .15, .002); box.box = np.array([S.min(0), S.max(0)])
    pairs = list(zip(lods, f.load(a.start)[1])); first = next(k for k, (l, _) in enumerate(pairs) if len(l['pts'])); lead = tidy(*pairs[first], a.thick)
    if not a.finest:                                                                             # the coarser levels only need the finest one, so they go side by side
        more = [k for k, (l, _) in enumerate(pairs) if len(l['pts']) and k > first]
        with ProcessPoolExecutor(4) as pool:
            for k, l in zip(more, pool.map(coarser, [(*pairs[k], a.thick, lead, box, moves) for k in more])): lods[k] = l
    f.save(a.out, head, lods)


if __name__ == '__main__': main()
