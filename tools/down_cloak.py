"""Make the hood-down cloak for a vest from the finished hood-up cloak for that vest. Needs numpy and scipy.

    python tools/down_cloak.py down.p3d fitted.p3d out.p3d --start original.p3d [--room .156] [--thick .045] [--poses poses.npz]

down.p3d is the Recon Cloaks mod's own cloak with the hood down. Below the collar it has the same points as original.p3d, the
hood-up cloak that the fitted ones were made from. Those points go where the fitted cloak has them, with its bone weights,
and the lowered hood moves along with the collar as one soft piece. The author's hood lies close to a bare neck, so it is
opened to --room meters around the middle of the head, for helmets, and its folds then lie within --thick meters.
The two cloaks have different triangles. In the end every level is raised where it lies under the fitted cloak, which clears
the armor standing still, and with --poses the levels for further away also while aiming and crouching: that makes them bumpier,
which nobody sees from there. Up close what shows in other poses is up to refit_cloak.py --down.
"""
import argparse
import numpy as np
from scipy.spatial import cKDTree as Tree
import fit_cloak as f
from pose_cloak import cut
from tidy_cloak import settle


def smooth(x):
    x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)


def main():
    a = argparse.ArgumentParser(); a.add_argument('down'); a.add_argument('fitted'); a.add_argument('out'); a.add_argument('--start', required=True); a.add_argument('--room', type=float, default=.156); a.add_argument('--thick', type=float, default=.045); a.add_argument('--poses'); a.add_argument('--finest', action='store_true', help='for tests: only the finest level'); a = a.parse_args()
    head, D = f.load(a.down); at = lambda L, r: next(l for l in L if l['res'] == r); xyz = lambda l: l['pts'][:, :3].astype(float)
    o, c = at(f.load(a.start)[1], 1100.), at(f.load(a.fitted)[1], 1100.); O, C = xyz(o), xyz(c); assert len(O) == len(C)
    d1 = at(D, 1100.); X1 = xyz(d1); q, j = Tree(O).query(X1); same = q < .001
    # the hood takes the average move of the collar around it, the wider the further up it is
    low = np.unique(j[same]); ring = low[(O[low, 1] > .47) & (np.abs(O[low, 0]) < .21)]
    def carried(X, wide):
        w = np.exp(-((X[:, None] - O[ring][None]) ** 2).sum(-1) / (2 * wide ** 2)) + 1e-30; w /= w.sum(1)[:, None]; return w @ (C - O)[ring]
    mv = np.where(same[:, None], (C - O)[j], 0.); up = ~same; lift = np.minimum(q / .06, 1)[:, None]
    mv[up] = (1 - lift[up]) * carried(X1[up], .02) + lift[up] * carried(X1[up], .07); Y1 = X1 + mv
    # Room for a helmet that turns: around the middle of the head the folds of the hood move out and lie closer together
    r, an = np.hypot(Y1[:, 0], Y1[:, 2]), np.arctan2(Y1[:, 0], Y1[:, 2]); top = up & (Y1[:, 1] > .60)
    def edge(end):   # inner or outer edge of the hood by direction, the same left and right
        g = np.radians(np.arange(-180, 181, 6)); v = np.array([end(r[top & (np.abs(np.abs(an) - abs(k)) < .16)], initial=9 if end is np.min else 0) for k in g]); ok = (v > 0) & (v < 9); v = np.interp(np.abs(g), *(lambda q: (np.abs(g)[ok][q], v[ok][q]))(np.argsort(np.abs(g)[ok])))
        k = np.exp(-np.arange(-4, 5) ** 2 / 6); return np.interp(an, g, np.convolve(np.pad(v, 4, 'edge'), k / k.sum(), 'valid'))
    r0, r1 = edge(np.min), edge(np.max); to0 = np.maximum(r0, a.room - .012 * np.abs(np.sin(an))); to1 = np.maximum(r1, to0 + a.thick); new = to0 + np.clip((r - r0) / (r1 - r0), 0, 1.1) * (to1 - to0)
    w = smooth((Y1[:, 1] - .535) / .095) * np.where(same, smooth((Y1[:, 1] - .59) / .03), 1) * (1 - smooth((np.abs(an) - 1.9) / .7)); grow = (1 + w * (new / np.maximum(r, 1e-6) - 1))[:, None]; Y1 = Y1 * np.where([True, False, True], grow, 1); mv = Y1 - X1
    print('%s: collar moved %.0f mm on average, folds of the hood up to %.0f mm for the helmet' % (a.out.split('/')[-1], 1000 * np.linalg.norm(mv[same & (X1[:, 1] > .5)], axis=1).mean(), 1000 * (np.abs(grow[:, 0] - 1) * r).max()))
    n = len(X1); W = f.weights(c); W0 = f.weights(d1)
    bones = sorted((set(W) | set(W0)) - {'camo', 'head'}); full = {b: np.where(same, W.get(b, np.zeros(len(O)))[j], 0.) for b in bones}
    nb = np.nonzero(same)[0]; dd, jj = Tree(X1[nb]).query(X1[up], 8); w = 1 / (dd + .004) ** 2; w /= w.sum(1)[:, None]; far = smooth(dd[:, 0] / .05)
    for b in bones: own = W0.get(b, np.zeros(n))[up]; full[b][up] = (1 - far) * (full[b][nb][jj] * w).sum(1) + far * own
    t = sum(full.values()) + 1e-9; full = {b: v / t for b, v in full.items()}
    T1 = Tree(X1); S = f.load(a.down)[1]; moves = [{}]
    if a.poses: z = np.load(a.poses); moves += [{k.split('/')[1]: z[k] for k in z.files if k.split('/')[0] == n} for n in ('r_low', 'r_aim', 'r_crouch')]
    o1, c1 = at(f.load(a.start)[1], 1.), at(f.load(a.fitted)[1], 1.); T = f.tris(o1['F']); P0, Z = xyz(o1), xyz(c1); dr, lay, _ = f.outward(P0, T, f.weights(o1)); R = T[((f.pieces(P0, T) == 0) & (lay == 1))[T].all(1)]; N = f.vnormals(Z, R)
    lead = P0, Z, R, N * np.sign((f.vnormals(P0, R) * dr).sum()), {b: w for b, w in f.weights(c1).items() if b in f.BONES}
    for l, s in zip(D, S):
        X = xyz(l)
        if not len(X) or a.finest and l['res'] > 1: continue
        dd, jj = T1.query(X, 6); w = 1 / (dd + .0005) ** 2; w /= w.sum(1)[:, None]; Y = X + (mv[jj] * w[..., None]).sum(1); l['pts'][:, :3] = Y; f.renormal(l, X, Y); f.set_weights(l, {b: (v[jj] * w).sum(1) for b, v in full.items()})
        # the lowered hood rides along with the cape it lies on, a little above it at its lower edge
        hood = (w * (up & (np.abs(X1[:, 0]) < .15) & (X1[:, 1] > .54))[jj]).sum(1) > .5; settle(l, s, lead, moves if 2 < l['res'] < 100 else moves[:1], .03, .64, .002, 5, 1. - hood); Z = l['pts'][:, :3].astype(float)
        if hood.any() and not hood.all(): e, k = Tree(Y[~hood]).query(Y[hood], 12); g = np.exp(-(e / .03) ** 2) + 1e-9; m = np.einsum('pk,pkx->px', g / g.sum(1)[:, None], (Z - Y)[~hood][k]) * (1 - smooth(e[:, 0] / .12))[:, None]; out = Y[hood] * [1, 0, 1]; out /= np.linalg.norm(out, axis=1)[:, None] + 1e-9; Z[hood] = Y[hood] + m + .002 * (1 - smooth(e[:, 0] / .05))[:, None] * out; l['pts'][:, :3] = Z; f.renormal(l, Y, Z)
        if l['res'] < 9999: cut(l, s)
    f.save(a.out, head, D)


if __name__ == '__main__': main()
