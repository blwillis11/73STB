"""Count triangles of a cloak that pass through each other. Needs numpy and scipy (through fit_cloak.py).

    python tools/check_cloak.py cloak.p3d [cloak.p3d ...]

Prints, per detail level, how many triangles cross another one: at the hood's lower edge left and right, at the
clasp, and elsewhere. The last number leaves out the straps and the clasp: that is cloth through cloth. Straps and clasp are separate parts that lie on the cloth, so the original has some too.
"""
import sys
import numpy as np
from fit_cloak import load, tris, pieces


def crossings(X, T):
    """Triangles with an edge that passes through another triangle they share no corner with."""
    A = X[T]; c = A.mean(1); r = np.linalg.norm(A - c[:, None], axis=2).max(1); N = np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]); hit = np.zeros(len(T), bool)
    _, W = np.unique(X.round(6), axis=0, return_inverse=True); K = W.ravel()[T]   # corners by place, as edges can be split
    for i in range(len(T)):
        j = np.nonzero(((c - c[i]) ** 2).sum(1) < (r + r[i]) ** 2)[0]; j = j[~(K[j][:, :, None] == K[i][None, None]).any((1, 2))]
        if not len(j): continue
        n, B = N[j], A[j]
        for a in range(3):
            p, q = A[i, a], A[i, (a + 1) % 3]; d0, d1 = ((p - B[:, 0]) * n).sum(1), ((q - B[:, 0]) * n).sum(1); s = d0 * d1 < 0
            if not s.any(): continue
            h = p + (d0 / np.where(s, d0 - d1, 1))[:, None] * (q - p)
            for k in range(3): s = s & ((np.cross(B[:, (k + 1) % 3] - B[:, k], h - B[:, k]) * n).sum(1) > 0)
            if s.any(): hit[i] = True; hit[j[s]] = True
    return hit


if __name__ == '__main__':
    for path in sys.argv[1:]:
        print(path)
        for l in load(path)[1]:
            if not len(l['pts']): continue
            X, T = l['pts'][:, :3].astype(float), tris(l['F']); pc = pieces(X, T)[T[:, 0]]; own = crossings(X, T[pc == 0]).sum(); g = X[T].mean(1)[crossings(X, T)]   # piece 0 is the cloth itself
            clasp = (abs(g[:, 0]) < .06) & (g[:, 2] < -.06) & (g[:, 1] < .56); edge = ~clasp & (g[:, 1] > .5) & (g[:, 1] < .68)
            print('  LOD %-7g hood edge left %3d right %3d  clasp %3d  elsewhere %3d  | cloth alone, straps and buckle left out %3d' % (l['res'], (edge & (g[:, 0] > 0)).sum(), (edge & (g[:, 0] <= 0)).sum(), clasp.sum(), (~clasp & ~edge).sum(), own))
