"""Reshape the recon cloak so it lies over a vest. Needs numpy and scipy.

    python tools/fit_cloak.py in.p3d out.p3d vest.p3d [vest.p3d ...] [--helmet helmet.p3d ...] [--png fit.png] [--clear 0.010]

Only editable (MLOD) files. The vests are only read, to measure how far out the cloth has to go.
Each cloth point is pushed out along the direction the cloth faces until it clears every vest, and the
cloth between those points is pulled taut, so it bridges gaps and pouches as fabric does. Points that rest
on the vest take over the vest's bone weights in part, so that cloth and vest bend together.
Loose pieces (sleeve bands, straps) ride on the cloth under them, and small stiff ones (the buckle) move as one
rigid piece. UVs, textures and triangles stay as they are.
With --helmet the hood is widened in the same way until it clears those helmets, and it turns with the head. Without
it the hood stays as it is. Vests can be left out to change only the hood.
--draped is for a cloak that tools/drape_cloak.py has laid on the vest: it is only moved by up to --reach. The number,
0 to 1, says how much it takes over the vest's weights where it rests on it. Which works best depends on the vest.
With --body character.p3d it also takes them over from the wearer, for vests that leave the upper arm bare.
"""
import argparse, struct, sys
import numpy as np
from scipy.spatial import cKDTree as Tree
from scipy import ndimage as ndi, sparse as sp
from scipy.sparse.csgraph import connected_components

ARM = ('leftarm', 'leftarmroll', 'leftforearm', 'rightarm', 'rightarmroll', 'rightforearm')
UPPER = np.array([(.19, .475, .035), (.414, .23, .08)])  # shoulder and elbow of the left arm, standing
H = .004  # grid cell of the vest solid, metres
# The Recon Cloaks mod's texture and material, and our copies of them; save() swaps the paths
OWN = 'z\\73stb\\addons\\armor\\data\\facewear\\data\\reconhood\\'
PATHS = {'reconcloaks\\reconcloaks_characters\\headgear\\data\\h_reconcloak_oli_co.paa': OWN + 'recon_cloak_oli_co.paa',
         'reconcloaks\\reconcloaks_characters\\headgear\\data\\h_reconcloak.rvmat': OWN + 'recon_cloak.rvmat'}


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


def fix_uv(l):
    """The original has a few corners on tiny faces with texture coordinates in the hundreds. Arma stores the coordinates in
    16 bits over their whole range, so those few make the texture jagged everywhere. Each gets the one of the same point in a neighboring face."""
    raw, o, C = bytearray(l['raw']), 0, []
    for i in range(len(l['F'])):
        k = struct.unpack_from('<I', raw, o)[0]
        C += [(i, o + 12 + 16 * j, *struct.unpack_from('<I4xff', raw, o + 4 + 16 * j)) for j in range(k)]
        o = raw.index(b'\0', o + 72) + 1; o = raw.index(b'\0', o) + 1
    ok, good = lambda c: all(-.02 <= x <= 1.02 for x in c[3:]), {}
    bad = [j for j, c in enumerate(C) if not ok(c)]
    if not bad: return
    uv = next(t for t in l['tags'] if t[1] == b'#UVSet#' and t[2][:4] == b'\0' * 4); d = bytearray(uv[2])
    for c in C:
        if ok(c): good.setdefault(c[2], []).append(c[3:])
    for j in bad:
        same = [c[3:] for c in C[max(0, j - 3):j + 4] if c[0] == C[j][0] and ok(c)]
        near = good.get(C[j][2]) or same
        u = min(near, key=lambda x: sum(np.hypot(x[0] - y[0], x[1] - y[1]) for y in same))
        struct.pack_into('<ff', raw, C[j][1], *u); struct.pack_into('<ff', d, 4 + 8 * j, *u)
    l['raw'], uv[2] = bytes(raw), bytes(d)


def save(path, head, lods):
    for l in lods:
        fix_uv(l)
        for old, new in PATHS.items(): l['raw'] = l['raw'].replace(old.encode() + b'\0', new.encode() + b'\0')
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


def shown(l, hide=()):
    """The triangles of a vest that a soldier sees: without proxies and without the parts its class hides through hiddenSelections."""
    keep = np.ones(len(l['F']), bool)
    for _, n, d in l['tags']:
        if n.startswith(b'proxy:') or n.decode('latin1').lower() in hide: keep &= np.frombuffer(d, 'u1')[len(l['pts']):] == 0
    return tris([F for F, k in zip(l['F'], keep) if k])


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


def under(l, T, step=.004):
    """Points between the plates that ride on an upper arm and that arm. With them the solid has no slot that cloth could slip into behind a plate."""
    P, W = l['pts'][:, :3].astype(float), weights(l); arm = sum(W.get(b, 0) for b in ARM) + np.zeros(len(P)); k = (arm[T] > .5).all(1) & (P[T][:, :, 1].max(1) > .30)
    if not k.any(): return np.zeros((0, 3))
    S = sample(P, T[k], step); S = np.unique((S[len(P):] / step).round(), axis=0) * step; a = np.where(S[:, :1] > 0, 1, -1) * [1, 0, 0] * UPPER[0] + [0, 1, 1] * UPPER[0]; b = np.where(S[:, :1] > 0, 1, -1) * [1, 0, 0] * UPPER[1] + [0, 1, 1] * UPPER[1]
    t = (((S - a) * (b - a)).sum(1) / ((b - a) ** 2).sum(1)).clip(0, 1.15)[:, None]; c = a + t * (b - a); d = c - S; L = np.linalg.norm(d, axis=1); n = np.maximum((L / step).astype(int), 1); i = np.repeat(np.arange(len(S)), n); m = np.arange(n.sum()) - np.repeat(np.cumsum(n) - n, n)
    return S[i] + d[i] * (m / n[i])[:, None]


class Solid:
    """Distance to the surface of all vests; clear() is positive outside."""
    def __init__(self, S, lo, hi, H=H):
        self.lo = lo; self.H = H; n = np.ceil((hi - lo) / H).astype(int) + 1; g = np.zeros(n, bool)
        i = np.rint((S - lo) / H).astype(int); i = i[((i >= 0) & (i < n)).all(1)]; g[tuple(i.T)] = True
        self.d = ndi.distance_transform_edt(~g).astype('f4') * H

    def __call__(self, p): return ndi.map_coordinates(self.d, ((p - self.lo) / self.H).reshape(-1, 3).T, order=1, mode='nearest').reshape(p.shape[:-1])


# ---- the cloth ----
def fnormals(P, T): return np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])


def vnormals(P, T):
    n = np.zeros_like(P); f = fnormals(P, T)
    for k in range(3): np.add.at(n, T[:, k], f)
    return n / (np.linalg.norm(n, axis=1)[:, None] + 1e-12)


def pieces(P, T):
    """Number of the connected piece each point belongs to; 0 is the largest one. Points in the same place are joined."""
    _, u = np.unique(np.round(P, 5), axis=0, return_inverse=True); u = u.ravel(); e = u[np.concatenate([T[:, [0, 1]], T[:, [1, 2]]])]
    c = connected_components(sp.coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (u.max() + 1,) * 2), directed=False)[1][u]
    return np.argsort(np.argsort(-np.bincount(c), kind='stable'), kind='stable')[c]


def ride(P, piece):
    """Points of the loose pieces with the cloth points they follow and how much, and the points of the stiff group."""
    main = np.nonzero(piece == 0)[0]; loose = np.nonzero(piece > 0)[0]; d, j = Tree(P[main]).query(P[loose], min(6, len(main)))
    w = 1 / (d + .003) ** 2; stiff = [k for k in range(1, piece.max() + 1) if np.ptp(P[piece == k], axis=0).max() < .06]
    return loose, main[j], w / w.sum(1)[:, None], np.nonzero(np.isin(piece, stiff))[0]


def lift(P, Q, T, D, layer, piece, strap):
    """Raise straps that sink into the curved cloth to the height above it that they had before."""
    m = T[(layer[T] == 1).all(1) & (piece[T[:, 0]] == 0)]; t = T[np.isin(T[:, 0], strap)]; Q = Q.copy()
    n = 12; i, j = np.meshgrid(np.arange(n + 1), np.arange(n + 1)); k = i + j <= n; b = np.stack([n - i[k] - j[k], i[k], j[k]], 1) / n
    at = lambda X, F: np.einsum('kc,fcx->fkx', b, X[F]).reshape(-1, 3)
    def height(X, x):
        f = fnormals(X, m); f *= np.sign((f * D[m].sum(1)).sum(1))[:, None]; f = np.repeat(f / (np.linalg.norm(f, axis=1)[:, None] + 1e-12), len(b), 0)
        s = at(X, m); j = Tree(s).query(x)[1]; return ((x - s[j]) * f[j]).sum(1), f[j]
    h0 = height(P, at(P, t))[0].reshape(len(t), -1); near = Tree(P[strap]).query_ball_point(P[strap], .012)
    for _ in range(4):
        h, f = height(Q, at(Q, t)); low = np.clip(h0 - h.reshape(h0.shape), 0, None); up = np.zeros(len(P)); dn = np.zeros_like(P)
        for c in range(3): np.maximum.at(up, t[:, c], low.max(1)); np.add.at(dn, t[:, c], f.reshape(len(t), -1, 3).mean(1))
        go = np.array([up[strap[q]].max() for q in near]); d = np.array([dn[strap[q]].sum(0) for q in near]); Q[strap] += d / (np.linalg.norm(d, axis=1)[:, None] + 1e-12) * go[:, None]
    was = height(P, P[strap])[0]; h, f = height(Q, Q[strap]); Q[strap] += (np.where(was < -.0005, np.minimum(was - .002 - h, 0), 0))[:, None] * f   # tucked-in ends stay tucked in
    return Q


def graph(P, T, layer, piece):
    """Row-normalised neighbour matrix: mesh edges, plus the point just across the cloth's thickness."""
    n = len(P); e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    w = 1 / np.maximum(np.linalg.norm(P[e[:, 0]] - P[e[:, 1]], axis=1), .004)
    A = sp.coo_matrix((w, (e[:, 0], e[:, 1])), (n, n)).tocsr(); A = A.maximum(A.T)
    for s in (0, 1):
        a, b = np.nonzero(layer == s)[0], np.nonzero(layer != s)[0]
        if len(a) and len(b):
            d, j = Tree(P[b]).query(P[a]); m = (d < .02) & (piece[a] == piece[b[j]]); A = A + sp.coo_matrix((np.full(m.sum(), 400.), (a[m], b[j[m]])), (n, n)).tocsr()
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


def renormal(l, P, Q):
    """Rotate each stored normal with its surface, which keeps hard and soft edges."""
    n0, n1 = np.zeros((len(l['nor']), 3)), np.zeros((len(l['nor']), 3)); V = np.concatenate([np.array(f)[None] for f in l['N']] , 1)[0] if l['N'] else []
    for X, n in ((P, n0), (Q, n1)):
        k = 0
        f = np.array([np.cross(X[v[1]] - X[v[0]], X[v[2]] - X[v[0]]) + (np.cross(X[v[2]] - X[v[0]], X[v[3]] - X[v[0]]) if len(v) > 3 else 0) for v in l['F']])
        np.add.at(n, V, np.repeat(f, [len(v) for v in l['F']], 0))
        n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12
    old = l['nor'].astype(float); sgn = np.sign((old * n0).sum(1))[:, None]; new = old + (n1 - n0) * np.where(sgn == 0, 1, sgn)
    l['nor'][:] = new / (np.linalg.norm(new, axis=1)[:, None] + 1e-12)


def fit(l, S, vest, clear, reach, draped=None):
    cap = np.inf if draped is None else reach                                            # a draped cloak only needs small corrections, and its folds must not run off
    P = l['pts'][:, :3].astype(float); T = tris(l['F']); W = weights(l); D, layer, arm = outward(P, T, W); d0 = D; piece = pieces(P, T); A = graph(P, T, layer, piece)
    loose, on, share, stiff = ride(P, piece)
    for _ in range(25): D = .4 * D + .6 * (A @ D); D /= np.linalg.norm(D, axis=1)[:, None] + 1e-9
    head = W.get('head', 0) + np.zeros(len(P))
    # cloth thickness, so that the outer face keeps its distance from the inner one
    inner = np.nonzero(layer == 0)[0]; th = np.zeros(len(P))
    if len(inner): th = np.where(layer == 1, np.minimum(Tree(P[inner]).query(P)[0], .012), 0)
    c = clear + th
    # skip the inside of the sleeves, which faces the ribs and not outwards
    side = (D * np.stack([np.sign(P[:, 0]), 0 * P[:, 0], 0 * P[:, 0]], 1)).sum(1); ribs = (arm > .5) & (side < -.1)
    t, far = need(P, D, S, c, reach); t = np.where(ribs, 0, t) * (1 - np.clip(head, 0, 1)); far &= ~ribs & (piece == 0)
    u = t.copy()
    for k in range(400): u = np.maximum(t, np.where(head > .9, 0, .995 * (A @ u)))           # taut cloth over the bumps
    for k in range(6): u = .5 * u + .5 * (A @ u)                                       # round off the peaks
    u = np.minimum(u, cap)
    Q = P + D * u[:, None]
    for _ in range(12):                                                                # clean up what rounding let through
        q = S(Q); m = (q < c * .75) & ~ribs & (head < .5)
        if not m.any(): break
        du = np.where(m, c - q, 0); du = np.maximum(du, .7 * (A @ du)); u = np.minimum(u + du, cap); Q = P + D * u[:, None]
    tt = T[((piece == 0) & ~ribs & (head < .5))[T].all(1)]; i, j = np.meshgrid(np.arange(7), np.arange(7)); m = i + j < 7; b = np.stack([6 - i[m] - j[m], i[m], j[m]], 1) / 6
    for _ in range(5):                                                                 # corners may clear while the middle of a big triangle does not
        X = np.einsum('kc,fcx->fkx', b, Q[tt]).reshape(-1, 3); d = np.einsum('kc,fcx->fkx', b, D[tt]).reshape(-1, 3); d /= np.linalg.norm(d, axis=1)[:, None] + 1e-9
        more = need(X, d, S, np.full(len(X), max(clear * .3, .002)), .03)[0].reshape(len(tt), -1).max(1)
        if not more.any(): break
        du = np.zeros(len(P)); np.maximum.at(du, tt.ravel(), np.repeat(more, 3)); u = np.minimum(u + np.maximum(du, .7 * (A @ du)), cap); Q = P + D * u[:, None]
    if len(loose):
        move = Q - P; move[loose] = (move[on] * share[:, :, None]).sum(1)
        if len(stiff):                                                                 # one shift for the whole buckle, far enough to clear
            out = move[stiff].mean(0); out /= np.linalg.norm(out) + 1e-9; at = P[stiff] + move[stiff].mean(0)
            shift = move[stiff].mean(0) + out * need(at, np.repeat(out[None], len(at), 0), S, np.full(len(at), clear * .5), .03)[0].max(); move[stiff] = shift
            strap = np.setdiff1d(loose, stiff); d = Tree(P[stiff]).query(P[strap])[0]; g = np.clip(1 - d / .03, 0, 1)[:, None]; move[strap] = g * shift + (1 - g) * move[strap]
            strap = strap[np.isin(piece[strap], np.unique(piece[strap[d < .02]]))]
            if len(strap): move = lift(P, P + move, T, d0, layer, piece, strap) - P
        Q = P + move; u = np.linalg.norm(move, axis=1)
    l['pts'][:, :3] = Q
    renormal(l, P, Q)
    # weights: move with the vest where the cloth rests on it
    d, j = vest['tree'].query(Q); k = np.clip((.05 + (0 if draped is None else .025) - d + clear) / .05, 0, 1) * np.maximum(np.clip(u / .01, 0, 1), draped or 0) * (1 - np.clip(head, 0, 1))
    near = 1 / (vest['tree'].query(Q, 12)[0] + .004); on_arm = (vest['arm'][vest['tree'].query(Q, 12)[1]] * near).sum(1) / near.sum(1)
    k *= np.maximum(1 - np.clip(arm * 2 - 1, 0, 1), on_arm > .5)                         # on the sleeve only where an arm plate lies under it
    for _ in range(10 if draped is None else 5): k = .5 * k + .5 * (A @ k)
    bones = sorted(set(vest['W']) | {b for b in W if b not in ('camo',)}); M = np.stack([W.get(b, np.zeros(len(P))) for b in bones], 1); base = M.sum(1) > 0
    dd, jj = vest['tree'].query(Q, 12); ww = 1 / (dd + .004); ww /= ww.sum(1)[:, None]
    V_ = np.stack([(vest['W'][b][jj] * ww).sum(1) if b in vest['W'] else np.zeros(len(P)) for b in bones], 1); ok = V_.sum(1) > .5; k = np.where(ok, k, 0)
    M = M / np.maximum(M.sum(1), 1e-6)[:, None] * (1 - k)[:, None] + V_ / np.maximum(V_.sum(1), 1e-6)[:, None] * k[:, None]
    for _ in range(4): M = np.where((k > .02)[:, None], .5 * M + .5 * (A @ M), M)
    M[~base & (k <= .02)] = 0
    M[loose] = (M[on] * share[:, :, None]).sum(1)
    if len(stiff): M[stiff] = M[stiff].mean(0)
    limit(M); set_weights(l, {b: M[:, i] for i, b in enumerate(bones)})
    q = S(Q); chk = ~ribs & (head < .5)
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]]]); s = np.linalg.norm(Q[e[:, 0]] - Q[e[:, 1]], axis=1) / np.maximum(np.linalg.norm(P[e[:, 0]] - P[e[:, 1]], axis=1), 1e-4)
    flip = ((fnormals(P, T) * fnormals(Q, T)).sum(1) < 0).mean()
    print('LOD %-7g points %5d moved %5d  largest %.1f cm  still under the reach limit %d  too close %d  stretch 95%% %.2f  folded over %.2f%%' % (
        l['res'], len(P), (u > .002).sum(), 100 * u.max(), far.sum(), ((q < clear * .4) & chk).sum(), np.quantile(s, .95), 100 * flip))


def limit(M):
    """At most four bones for each point, adding up to one."""
    np.put_along_axis(M, np.argsort(-M, 1)[:, 4:], 0, 1); M /= np.maximum(M.sum(1), 1e-6)[:, None]; return M


def hood(l, S, clear, reach=.06, taper=.10, spread=.035, cap=np.inf):
    """Widen the hood until it clears the helmet solid S. The rest of the cloth, taper metres away from it, stays put."""
    P = l['pts'][:, :3].astype(float); T = tris(l['F']); W = weights(l); head = W.get('head', 0) + np.zeros(len(P))
    if not (head > .9).any(): return                                                  # the pilot view has no hood
    D, layer, _ = outward(P, T, W); piece = pieces(P, T); A = graph(P, T, layer, piece); loose, on, share, _ = ride(P, piece)
    for _ in range(25): D = .4 * D + .6 * (A @ D); D /= np.linalg.norm(D, axis=1)[:, None] + 1e-9
    core = np.stack([0 * head, P[:, 1].clip(S.box[0][1], S.box[1][1] - .13), P[:, 2].clip(S.box[0][2], S.box.mean(0)[2])], 1); R = P - core
    D += R / (np.linalg.norm(R, axis=1)[:, None] + 1e-9) * np.clip(3 * head, 0, 1)[:, None]; D /= np.linalg.norm(D, axis=1)[:, None] + 1e-9   # away from the middle of the head, never forwards
    inner = np.nonzero(layer == 0)[0]; c = clear + (np.where(layer == 1, np.minimum(Tree(P[inner]).query(P)[0], .012), 0) if len(inner) else 0)
    free = (S(P) < taper) & (piece == 0); C = A.tocoo(); e2 = np.bincount(C.row, C.data * ((P[C.row] - P[C.col]) ** 2).sum(1), len(P))
    hold = np.where(free, 1 / (1 + e2 / (4 * spread ** 2)), 0)                          # a raised spot fades out over the same distance on every LOD
    t = np.where(free, need(P, D, S, c, reach)[0], 0); tt = T[free[T].all(1)]
    i, j = np.meshgrid(np.arange(9), np.arange(9)); m = i + j < 9; b = np.stack([8 - i[m] - j[m], i[m], j[m]], 1) / 8
    for _ in range(30):
        t = np.minimum(t, cap); u = t.copy()
        for k in range(3000): u = np.maximum(t, hold * (A @ u))
        for k in range(8): u = np.where(free, .5 * u + .5 * (A @ u), 0)
        Q = P + D * u[:, None]; X = np.einsum('kc,fcx->fkx', b, Q[tt]).reshape(-1, 3); d = np.einsum('kc,fcx->fkx', b, D[tt]).reshape(-1, 3); d /= np.linalg.norm(d, axis=1)[:, None] + 1e-9
        more = need(X, d, S, np.einsum('kc,fc->fk', b, c[tt]).ravel(), .03)[0].reshape(len(tt), -1).max(1)
        if more.max() < .0015: break
        du = np.zeros(len(P)); np.maximum.at(du, tt.ravel(), np.repeat(more, 3)); t = np.where(du > 0, np.maximum(t, u) + .5 * du, t)
    move = Q - P; move[loose] = (move[on] * share[:, :, None]).sum(1); Q = P + move; l['pts'][:, :3] = Q; renormal(l, P, Q)
    k = np.clip(1 - (S(Q) - c) / .03, 0, 1) * np.clip(u / .01, 0, 1)
    for _ in range(10): k = np.where(free, .5 * k + .5 * (A @ k), 0)
    bones = [n for n in W if n in BONES]; M = np.stack([W[n] for n in bones], 1) * (1 - k)[:, None]; M[:, bones.index('head')] += k
    set_weights(l, {n: w for n, w in zip(bones, limit(M).T)})
    e = np.concatenate([T[:, [0, 1]], T[:, [1, 2]]]); s = np.linalg.norm(Q[e[:, 0]] - Q[e[:, 1]], axis=1) / np.maximum(np.linalg.norm(P[e[:, 0]] - P[e[:, 1]], axis=1), 1e-4)
    print('LOD %-7g hood: moved %5d  largest %.1f cm  nearest to the helmet %.1f mm  stretch 95%% %.2f  folded over %.2f%%' % (
        l['res'], (u > .002).sum(), 100 * np.linalg.norm(move, axis=1).max(), 1000 * S(np.einsum('kc,fcx->fkx', b, Q[tt])).min(), np.quantile(s[(u[e] > .002).any(1)], .95) if (u > .002).any() else 1, 100 * ((fnormals(P, T) * fnormals(Q, T)).sum(1) < 0).mean()))


# ---- picture ----
def draw(items, view, W=620, c=(0, .47, .03), s=.98, up=0):
    a, b = np.radians(view), np.radians(up); R = np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]]) @ np.array([[-np.cos(a), 0, np.sin(a)], [0, 1, 0], [np.sin(a), 0, np.cos(a)]])   # the wearer's left is at +x, and on the right of a picture from the front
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
    a = argparse.ArgumentParser(); a.add_argument('cloak'); a.add_argument('out'); a.add_argument('vests', nargs='*'); a.add_argument('--helmet', nargs='+', default=[]); a.add_argument('--helmet-clear', type=float, default=.007)
    a.add_argument('--png'); a.add_argument('--clear', type=float, default=.010); a.add_argument('--reach', type=float, default=.14); a.add_argument('--draped', type=float); a.add_argument('--hide', default=''); a.add_argument('--body'); a = a.parse_args()
    head, lods = load(a.cloak); before = [(l['pts'][:, :3].astype(float).copy(), tris(l['F'])) for l in lods]
    allp = np.concatenate([l['pts'][:, :3] for l in lods if len(l['pts'])]); lo, hi = allp.min(0) - a.reach - .03, allp.max(0) + a.reach + .03
    show = None; shadow = lambda l: 9999 < l['res'] < 20000
    def read(paths): return [min(load(p)[1], key=lambda l: l['res']) for p in paths]
    if a.vests:
        S, VP, VW = [], [], []
        for v in read(a.vests): P, T = v['pts'][:, :3].astype(float), shown(v, a.hide.split(',')); S += [sample(P, T), under(v, T)]; VP.append(P); VW.append(weights(v)); show = show or (P, T)
        for l in read([a.body] if a.body else []):                                        # points spread over the wearer, only for the weights
            P, T, w = l['pts'][:, :3].astype(float), tris(l['F']), weights(l); w = {b: w[b] for b in w if b in BONES}; T = T[(sum(w.values()) > .5)[T].all(1)]
            b = np.array([[5 - i - j, i, j] for i in range(6) for j in range(6 - i)]) / 5; over = lambda A: np.einsum('kc,fc...->fk...', b, A[T]).reshape(-1, *A.shape[1:]); VP.append(over(P)); VW.append({n: over(x) for n, x in w.items()})
        bones = {b for w in VW for b in w if b in BONES}
        vest = dict(tree=Tree(np.concatenate(VP)), W={b: np.concatenate([w.get(b, np.zeros(len(p))) for w, p in zip(VW, VP)]) for b in bones})
        vest['arm'] = sum(vest['W'].get(b, 0) for b in ARM) + np.zeros(len(vest['tree'].data))
        solid = Solid(np.concatenate(S), lo, hi)
        for l in lods:
            if len(l['pts']): fit(l, solid, vest, a.clear * (.4 if shadow(l) else 1), a.reach, a.draped)   # shadow sits a little inside
    if a.helmet:
        M = [(h['pts'][:, :3].astype(float), tris(h['F'])) for h in read(a.helmet)]; S = np.concatenate([sample(P, T, .001) for P, T in M]); show = show or M[0]
        solid = Solid(S, S.min(0) - .15, S.max(0) + .15, .002); solid.box = np.array([S.min(0), S.max(0)])
        for l in lods:
            if len(l['pts']): hood(l, solid, a.helmet_clear - (.001 if shadow(l) else 0), cap=np.inf if a.draped is None else a.reach)
    save(a.out, head, lods)
    if a.png:
        from PIL import Image
        G, C = (95, 105, 125), (165, 160, 110); new = (lods[0]['pts'][:, :3].astype(float), before[0][1]); vw = [(180, 0), (225, 0), (90, 0), (0, 0), (180, 50)]
        Image.fromarray(np.vstack([np.hstack([draw([(*show, G), (*k, C)], x, up=u) for x, u in vw]) for k in (before[0], new)])).save(a.png)


BONES = {'pelvis', 'spine', 'spine1', 'spine2', 'spine3', 'neck', 'neck1', 'head', 'leftshoulder', 'rightshoulder', *ARM, 'leftforearmroll', 'rightforearmroll'}
if __name__ == '__main__': main()
