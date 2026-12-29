"""Give the lining at the front of both upper arms the texture of the cloth over it.

When an arm is raised to aim, the cloth folds there and the lining turns outward. The lining's own texture is nearly
black, so it showed as a black patch on the chest. Only texture coordinates change, the shape stays as it is.

    python tools/line_fold.py cloak.p3d out.p3d --start original.p3d
"""
import argparse, struct
import numpy as np
import fit_cloak as f

SPOT, REACH = (.23, .43, -.085), .10  # on the original cloak, for the left arm; the right one is its mirror image


def corners(raw, F):
    at = 0; out = []
    for q in F: out.append(at); at = raw.index(b'\0', raw.index(b'\0', at + 72) + 1) + 1
    return out


def dress(l, o):
    O = o['pts'][:, :3].astype(float); T0 = f.tris(o['F']); layer = f.outward(O, T0, f.weights(o))[1]; piece = f.pieces(O, T0)
    raw = bytearray(l['raw']); at = corners(l['raw'], l['F']); uv = [np.array([struct.unpack_from('<2f', raw, a + 4 + 16 * i + 8) for i in range(len(q))]) for a, q in zip(at, l['F'])]
    cloth = [(np.array(q)[[0, i, i + 1]], uv[k][[0, i, i + 1]]) for k, q in enumerate(l['F']) if piece[q[0]] == 0 and (layer[list(q)] == 1).all() for i in range(1, len(q) - 1)]
    C = np.array([O[q] for q, _ in cloth]); U = np.array([u for _, u in cloth]); mid = C.mean(1); first = np.cumsum([0] + [len(q) for q in l['F']]); n = 0; new = {}
    for k, q in enumerate(l['F']):
        p = O[list(q)]; c = p.mean(0)
        if piece[q[0]] or (layer[list(q)] == 1).any() or np.linalg.norm(c * [np.sign(c[0]), 1, 1] - SPOT) > REACH: continue
        j = np.linalg.norm(mid - c, axis=1).argmin(); a, b, d = C[j]; M = np.stack([b - a, d - a], 1); w = np.linalg.lstsq(M, (p - a).T, rcond=None)[0].T
        new[k] = U[j][0] + w @ np.stack([U[j][1] - U[j][0], U[j][2] - U[j][0]]); n += 1
        for i, x in enumerate(new[k]): struct.pack_into('<2f', raw, at[k] + 4 + 16 * i + 8, *x)
    for t in l['tags']:
        if t[1] == b'#UVSet#':
            s = np.frombuffer(t[2][4:], '<f4').reshape(-1, 2).copy()
            for k, x in new.items(): s[first[k]:first[k + 1]] = x
            t[2] = t[2][:4] + s.tobytes()
    l['raw'] = bytes(raw); print('LOD %-7g %d lining faces take the texture of the cloth over them' % (l['res'], n))


def main():
    a = argparse.ArgumentParser(); a.add_argument('cloak'); a.add_argument('out'); a.add_argument('--start', required=True); a = a.parse_args()
    head, lods = f.load(a.cloak); start = f.load(a.start)[1]
    for l, o in zip(lods, start):
        if len(l['pts']) and l['res'] < 9999: dress(l, o)
    f.save(a.out, head, lods)


if __name__ == '__main__': main()
