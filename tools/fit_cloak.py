"""Reshape the recon cloak so it lies over a vest. Needs numpy and scipy.

    python tools/fit_cloak.py in.p3d out.p3d vest.p3d [vest.p3d ...] [--png fit.png] [--clear 0.008]

Only editable (MLOD) files. The vests are only read, to measure how far out the cloth has to go.
Each cloth point is pushed out along the direction the cloth faces until it clears every vest, and the
cloth between those points is pulled taut, so it bridges gaps and pouches as fabric does. Points that rest
on the vest take over the vest's bone weights in part, so that cloth and vest bend together.
Hood, UVs, textures and triangles stay as they are.
"""
import argparse, struct, sys
import numpy as np
from scipy.spatial import cKDTree as Tree
from scipy import ndimage as ndi, sparse as sp

ARM = ('leftarm', 'leftarmroll', 'leftforearm', 'rightarm', 'rightarmroll', 'rightforearm')
H = .004  # grid cell of the vest solid, metres


# ---- MLOD ----
def load(path):
    b = open(path, 'rb').read()
    if b[:4] != b'MLOD': sys.exit(f'{path}: not an editable (MLOD) model')
    z = lambda o: (b[o:b.index(b'\0', o)], b.index(b'\0', o) + 1)
    o, lods = 12, []
    for _ in range(struct.unpack_from('<I', b, 8)[0]):
        head = b[o:o + 28]; npt, nn, nf = struct.unpack_from('<3I', head, 12); o += 28
        pts = np.frombuffer(b, '<f4', npt * 4, o).reshape(-1, 4).copy(); o += npt * 16
        nor = np.frombuffer(b, '<f4', nn * 3, o).reshape(-1, 3).copy(); o += nn * 12
        s, F, N = o, [], []
        for _ in range(nf):
            k = struct.unpack_from('<I', b, o)[0]; r = struct.unpack_from('<16I', b, o + 4)
            F.append([r[4 * i] for i in range(k)]); N.append([r[4 * i + 1] for i in range(k)])
            _, o = z(o + 72); _, o = z(o)
        raw, tags = b[s:o], []
        assert b[o:o + 4] == b'TAGG'; o += 4
        while True:
            act = b[o:o + 1]; name, o = z(o + 1); n = struct.unpack_from('<I', b, o)[0]
            tags.append([act, name, b[o + 4:o + 4 + n]]); o += 4 + n
            if name == b'#EndOfFile#': break
        lods.append(dict(head=head, pts=pts, nor=nor, F=F, N=N, raw=raw, tags=tags, res=struct.unpack_from('<f', b, o)[0])); o += 4
    return b[:12], lods


def save(path, head, lods):
    with open(path, 'wb') as f:
        f.write(head)
        for l in lods:
            f.write(l['head'] + l['pts'].astype('<f4').tobytes() + l['nor'].astype('<f4').tobytes() + l['raw'] + b'TAGG')
            for a, n, d in l['tags']: f.write(a + n + b'\0' + struct.pack('<I', len(d)) + d)
            f.write(struct.pack('<f', l['res']))


def weights(l):
    out = {}
    for _, n, d in l['tags']:
        if n[:1] != b'#':
            w = np.frombuffer(d, 'u1', len(l['pts'])).astype(float)
            out[n.decode('latin1').lower()] = np.where(w == 0, 0, np.where(w == 1, 1, (256 - w) / 255))
    return out


def set_weights(l, W):
    """W: bone -> weights. Existing bone selections are replaced and missing ones are added."""
    enc = lambda w: np.where(w < 1 / 255, 0, np.where(w > 254 / 255, 1, 256 - np.rint(w * 255))).astype('u1').tobytes()
    seen = set()
    for t in l['tags']:
        k = t[1].decode('latin1').lower()
        if t[1][:1] != b'#' and k in W: t[2] = enc(W[k]) + t[2][len(l['pts']):]; seen.add(k)
    new = [[b'\1', k.encode(), enc(w) + bytes(len(l['F']))] for k, w in W.items() if k not in seen and w.max() > .01]
    l['tags'][-1:-1] = new


def tris(F): return np.array([[f[0], f[i], f[i + 1]] for f in F for i in range(1, len(f) - 1)], int).reshape(-1, 3)


# ---- the vests as one solid ----
def sample(P, T, step=.0025):
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    n = np.ceil(np.maximum(np.linalg.norm(b - a, axis=1), np.linalg.norm(c - a, axis=1)) / step).astype(int).clip(1, 80)
    out = [P]
    for k in np.unique(n):
        i, j = np.meshgrid(np.arange(k + 1), np.arange(k + 1)); m = i + j <= k; u, v = i[m] / k, j[m] / k; s = n == k
        out.append((a[s, None] + u[None, :, None] * (b - a)[s, None] + v[None, :, None] * (c - a)[s, None]).reshape(-1, 3))
    return np.concatenate(out)


class Solid:
    """Distance to the surface of all vests; clear() is positive outside."""
    def __init__(self, S, lo, hi):
        self.lo = lo; n = np.ceil((hi - lo) / H).astype(int) + 1; g = np.zeros(n, bool)
        i = np.rint((S - lo) / H).astype(int); i = i[((i >= 0) & (i < n)).all(1)]; g[tuple(i.T)] = True
        self.d = ndi.distance_transform_edt(~g).astype('f4') * H

    def __call__(self, p): return ndi.map_coordinates(self.d, ((p - self.lo) / H).reshape(-1, 3).T, order=1, mode='nearest').reshape(p.shape[:-1])


# ---- the cloth ----
def fnormals(P, T): return np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])


def vnormals(P, T):
    n = np.zeros_like(P); f = fnormals(P, T)
    for k in range(3): np.add.at(n, T[:, k], f)
    return n / (np.linalg.norm(n, axis=1)[:, None] + 1e-12)


def graph(P, T, layer):
    """Row-normalised neighbour matrix: mesh edges, plus the point just across the cloth's thickness."""
    n = len(P); e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    w = 1 / np.maximum(np.linalg.norm(P[e[:, 0]] - P[e[:, 1]], axis=1), .004)
    A = sp.coo_matrix((w, (e[:, 0], e[:, 1])), (n, n)).tocsr(); A = A.maximum(A.T)
    for s in (0, 1):
        a, b = np.nonzero(layer == s)[0], np.nonzero(layer != s)[0]
        if len(a) and len(b):
            d, j = Tree(P[b]).query(P[a]); m = d < .02; A = A + sp.coo_matrix((np.full(m.sum(), 400.), (a[m], b[j[m]])), (n, n)).tocsr()
    A = A.maximum(A.T); return sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1e-9)) @ A


def outward(P, T, W):
    """Unit direction away from the wearer for both faces of the cloth, and which points are on the outer face."""
    n = vnormals(P, T); arm = sum(W.get(k, 0) for k in ARM) + np.zeros(len(P)); ax = np.stack([0 * P[:, 0], P[:, 1], np.full(len(P), .035)], 1)
    y = P[:, 1]; bend = np.abs(P[:, 0]) > .16   # past the ribs the cloth is a tube round the arm: use the middle of each slice
    for i in np.nonzero(bend & (W.get('head', 0) + 0 * y < .3))[0]:
        m = np.abs(P[:, 0] - P[i, 0]) < .02; ax[i] = P[i, 0], (y[m].min() + y[m].max()) / 2, (P[m, 2].min() + P[m, 2].max()) / 2
    r = P - ax; g = np.sign((n * r).sum(1)); vol = (P[T[:, 0]] * fnormals(P, T)).sum()
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]); A = sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(P),) * 2).tocsr(); A = A + A.T
    A = sp.diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A
    f = g.astype(float)
    for _ in range(6): f = .5 * f + .5 * (A @ f)
    f = np.where(f >= 0, 1., -1.); return n * f[:, None], (f * np.sign(vol) > 0).astype(int), arm


def need(P, D, S, clear, reach):
    """How far each point must travel along D to be past the last vest surface within reach."""
    t = np.arange(0, reach + H, H / 2); bad = S(P[:, None] + D[:, None] * t[None, :, None]) < clear[:, None]
    last = np.where(bad.any(1), len(t) - 1 - bad[:, ::-1].argmax(1), -1); return np.where(last < 0, 0, t[np.minimum(last + 1, len(t) - 1)]), last >= len(t) - 2


def fit(l, S, vest, clear, reach):
    P = l['pts'][:, :3].astype(float); T = tris(l['F']); W = weights(l); D, layer, arm = outward(P, T, W); A = graph(P, T, layer)
    d0 = D
    for _ in range(25): D = .4 * D + .6 * (A @ D); D /= np.linalg.norm(D, axis=1)[:, None] + 1e-9
    head = W.get('head', 0) + np.zeros(len(P))
    # cloth thickness, so that the outer face keeps its distance from the inner one
    inner = np.nonzero(layer == 0)[0]; th = np.zeros(len(P))
    if len(inner): th = np.where(layer == 1, np.minimum(Tree(P[inner]).query(P)[0], .012), 0)
    c = clear + th
    # skip the inside of the sleeves, which faces the ribs and not outwards
    side = (D * np.stack([np.sign(P[:, 0]), 0 * P[:, 0], 0 * P[:, 0]], 1)).sum(1); ribs = (arm > .5) & (side < -.1)
    t, far = need(P, D, S, c, reach); t = np.where(ribs, 0, t) * (1 - np.clip(head, 0, 1)); far &= ~ribs
    u = t.copy()
    for k in range(400): u = np.maximum(t, np.where(head > .9, 0, .995 * (A @ u)))           # taut cloth over the bumps
    for k in range(6): u = .5 * u + .5 * (A @ u)                                       # round off the peaks
    Q = P + D * u[:, None]
    for _ in range(12):                                                                # clean up what rounding let through
        q = S(Q); m = (q < c * .75) & ~ribs & (head < .5)
        if not m.any(): break
        du = np.where(m, c - q, 0); du = np.maximum(du, .7 * (A @ du)); u = u + du; Q = P + D * u[:, None]
    l['pts'][:, :3] = Q
    # normals: rotate each stored normal with its surface, which keeps hard and soft edges
    n0, n1 = np.zeros((len(l['nor']), 3)), np.zeros((len(l['nor']), 3)); V = np.concatenate([np.array(f)[None] for f in l['N']] , 1)[0] if l['N'] else []
    for X, n in ((P, n0), (Q, n1)):
        k = 0
        f = np.array([np.cross(X[v[1]] - X[v[0]], X[v[2]] - X[v[0]]) + (np.cross(X[v[2]] - X[v[0]], X[v[3]] - X[v[0]]) if len(v) > 3 else 0) for v in l['F']])
        np.add.at(n, V, np.repeat(f, [len(v) for v in l['F']], 0))
        n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12
    old = l['nor'].astype(float); sgn = np.sign((old * n0).sum(1))[:, None]; new = old + (n1 - n0) * np.where(sgn == 0, 1, sgn)
    l['nor'][:] = new / (np.linalg.norm(new, axis=1)[:, None] + 1e-12)
    # weights: move with the vest where the cloth rests on it
    d, j = vest['tree'].query(Q); k = np.clip(1 - (d - clear) / .03, 0, 1) * np.clip(u / .01, 0, 1) * (1 - np.clip(head, 0, 1)) * (1 - np.clip(arm * 1.5 - .5, 0, 1)) * .8
    for _ in range(10): k = .5 * k + .5 * (A @ k)
    bones = sorted(set(vest['W']) | {b for b in W if b not in ('camo',)}); M = np.stack([W.get(b, np.zeros(len(P))) for b in bones], 1); base = M.sum(1) > 0
    dd, jj = vest['tree'].query(Q, 12); ww = 1 / (dd + .004); ww /= ww.sum(1)[:, None]
    V_ = np.stack([(vest['W'][b][jj] * ww).sum(1) if b in vest['W'] else np.zeros(len(P)) for b in bones], 1); ok = V_.sum(1) > .5; k = np.where(ok, k, 0)
    M = M / np.maximum(M.sum(1), 1e-6)[:, None] * (1 - k)[:, None] + V_ / np.maximum(V_.sum(1), 1e-6)[:, None] * k[:, None]
    for _ in range(4): M = np.where((k > .02)[:, None], .5 * M + .5 * (A @ M), M)
    top = np.sort(M, 1)[:, -4][:, None]; M = np.where(M >= top, M, 0); M /= np.maximum(M.sum(1), 1e-6)[:, None]; M[~base & (k <= .02)] = 0
    set_weights(l, {b: M[:, i] for i, b in enumerate(bones)})
    q = S(Q); chk = ~ribs & (head < .5)
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]]]); s = np.linalg.norm(Q[e[:, 0]] - Q[e[:, 1]], axis=1) / np.maximum(np.linalg.norm(P[e[:, 0]] - P[e[:, 1]], axis=1), 1e-4)
    flip = ((fnormals(P, T) * fnormals(Q, T)).sum(1) < 0).mean()
    print('LOD %-7g points %5d moved %5d  largest %.1f cm  still under the reach limit %d  too close %d  stretch 95%% %.2f  folded over %.2f%%' % (
        l['res'], len(P), (u > .002).sum(), 100 * u.max(), far.sum(), ((q < clear * .4) & chk).sum(), np.quantile(s, .95), 100 * flip))


# ---- picture ----
def draw(items, view, W=620, c=(0, .47, .03), s=.98, up=0):
    a, b = np.radians(view), np.radians(up); R = np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]]) @ np.array([[np.cos(a), 0, -np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]])
    im = np.full((W, W, 3), 235.); zb = np.full((W, W), -9.)
    for P, T, col in items:
        X = (P[T] - np.array(c)) @ R.T; n = np.cross(X[:, 1] - X[:, 0], X[:, 2] - X[:, 0]); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12
        sh = .25 + .75 * np.abs(n @ np.array([.35, .5, .79])); px = np.stack([(X[..., 0] / s + .5) * W, (.5 - X[..., 1] / s) * W], -1)
        for i, q in enumerate(px):
            x0, y0 = np.floor(q.min(0)).astype(int).clip(0, W - 1); x1, y1 = (np.ceil(q.max(0)).astype(int) + 1).clip(1, W)
            d = (q[1, 0] - q[0, 0]) * (q[2, 1] - q[0, 1]) - (q[2, 0] - q[0, 0]) * (q[1, 1] - q[0, 1])
            if abs(d) < 1e-9 or x1 <= x0 or y1 <= y0: continue
            x, y = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
            u = ((x - q[0, 0]) * (q[2, 1] - q[0, 1]) - (q[2, 0] - q[0, 0]) * (y - q[0, 1])) / d; v = ((q[1, 0] - q[0, 0]) * (y - q[0, 1]) - (x - q[0, 0]) * (q[1, 1] - q[0, 1])) / d
            z = X[i, 0, 2] + u * (X[i, 1, 2] - X[i, 0, 2]) + v * (X[i, 2, 2] - X[i, 0, 2]); m = (u >= 0) & (v >= 0) & (u + v <= 1) & (z > zb[y0:y1, x0:x1])
            zb[y0:y1, x0:x1][m] = z[m]; im[y0:y1, x0:x1][m] = np.array(col) * sh[i]
    return im.astype('u1')


def main():
    a = argparse.ArgumentParser(); a.add_argument('cloak'); a.add_argument('out'); a.add_argument('vests', nargs='+')
    a.add_argument('--png'); a.add_argument('--clear', type=float, default=.008); a.add_argument('--reach', type=float, default=.14); a = a.parse_args()
    head, lods = load(a.cloak); before = [(l['pts'][:, :3].astype(float).copy(), tris(l['F'])) for l in lods]
    allp = np.concatenate([l['pts'][:, :3] for l in lods if len(l['pts'])]); lo, hi = allp.min(0) - a.reach - .03, allp.max(0) + a.reach + .03
    S, VP, VW, show = [], [], [], None
    for p in a.vests:
        v = min(load(p)[1], key=lambda l: l['res']); P, T = v['pts'][:, :3].astype(float), tris(v['F']); S.append(sample(P, T)); VP.append(P); VW.append(weights(v)); show = show or (P, T)
    bones = {b for w in VW for b in w if b in BONES}
    vest = dict(tree=Tree(np.concatenate(VP)), W={b: np.concatenate([w.get(b, np.zeros(len(p))) for w, p in zip(VW, VP)]) for b in bones})
    solid = Solid(np.concatenate(S), lo, hi)
    for l in lods:
        if len(l['pts']): fit(l, solid, vest, a.clear * (.4 if 9999 < l['res'] < 20000 else 1), a.reach)   # shadow sits a little inside
    save(a.out, head, lods)
    if a.png:
        from PIL import Image
        G, C = (95, 105, 125), (165, 160, 110); new = (lods[0]['pts'][:, :3].astype(float), before[0][1]); vw = [(180, 0), (225, 0), (90, 0), (0, 0), (180, 50)]
        Image.fromarray(np.vstack([np.hstack([draw([(*show, G), (*k, C)], x, up=u) for x, u in vw]) for k in (before[0], new)])).save(a.png)


BONES = {'pelvis', 'spine', 'spine1', 'spine2', 'spine3', 'neck', 'neck1', 'head', 'leftshoulder', 'rightshoulder', *ARM, 'leftforearmroll', 'rightforearmroll'}
if __name__ == '__main__': main()
