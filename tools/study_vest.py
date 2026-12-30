"""Measure a vest or helmet on the wearer's left and right, and how far a cloak lies off it. Needs numpy and scipy.

    python tools/study_vest.py list [M43D]                                  vest models, their classes' hidden parts
    python tools/study_vest.py vest M43D_BREACHER_1 [...]                   shape of the shoulders, left and right
    python tools/study_vest.py helmet path/to/helmet.p3d [...]              the same for helmets, at head height
    python tools/study_vest.py gap M43D_BREACHER_1 before.p3d after.p3d     distance from the cloth to the armor, in mm

Vests are measured as they look in game: the parts that a class lists in hiddenSelections without a texture are left out.
The gap table splits the cloth over a shoulder into the part over a plate that rides on the upper arm and all of it.
Positions are in m, up from the pelvis; left is the wearer's left. "tcp" and "character" come from tools/refit_local.json,
or --tcp and --character. Add --json out.json to keep the numbers.
"""
import argparse, glob, json, os, re
import numpy as np
from scipy.spatial import cKDTree as Tree
import fit_cloak as f
from drape_cloak import body
from poke_cloak import grid, at

HERE = os.path.dirname(os.path.abspath(__file__)); UNSC = 'characters/BLUFOR/UNSC'; LEVELS = np.arange(.25, .60, .05)


def classes(tcp):
    """model name -> (class, parts it hides)"""
    C = {}; out = {}
    for path in glob.glob(os.path.join(tcp, UNSC, '*/Vests/*/CfgWeaponsBase.hpp')):
        s = re.sub(r'//[^\n]*', '', open(path, encoding='utf8', errors='replace').read())
        for m in re.finditer(r'\nclass (TCP_V_\w+)_Base\s*(?::\s*(\w+))?\s*\{(.*?)\n\};', s, re.S):
            mo = re.search(r'\bmodel\s*=\s*QPATHTOF\((\w+)\.p3d\)', m[3]); h = re.search(r'hiddenSelections\[\]\s*=\s*\{([^}]*)\}', m[3]); par = C.get((m[2] or '').replace('_Base', ''), (None, [], None))
            C[m[1]] = (mo[1] if mo else par[0], [x.lower() for x in re.findall(r'"(\w+)"', h[1])] if h else par[1], os.path.dirname(path))
    for n, (mo, h, d) in C.items():
        if mo and mo not in out: out[mo] = (n, [x for x in h if not re.match(r'camo\d*$|decals?$', x)], os.path.join(d, mo + '.p3d'))
    return out


def spots(P, T, step=.004): return at(P, T, grid(P, T, step)) if len(T) else np.zeros((0, 3))


class Vest:
    def __init__(s, path, hide=()):
        l = min(f.load(path)[1], key=lambda l: l['res']); s.P = l['pts'][:, :3].astype(float); T = f.shown(l, hide); W = f.weights(l); arm = sum(W.get(b, 0) for b in f.ARM) + np.zeros(len(s.P)); k = (arm[T] > .5).all(1) & (s.P[T][:, :, 1].max(1) > .30)
        s.plate, s.rest = spots(s.P, T[k]), spots(s.P, T[~k])


def box(S, sd): S = S[S[:, 0] * sd > 0]; x = S[:, 0] * sd; return dict(inner=x.min(), outer=x.max(), low=S[:, 1].min(), top=S[:, 1].max(), front=S[:, 2].min(), rear=S[:, 2].max())


def reach(S, sd, levels, half=.006):
    out = {}
    for y in levels: k = S[(abs(S[:, 1] - y) < half) & (S[:, 0] * sd > 0)]; out['%.2f' % y] = [round(float(v), 3) for v in ((k[:, 0] * sd).max(), k[:, 2].min(), k[:, 2].max())] if len(k) else None
    return out


def mirror(S):
    L, R = S[S[:, 0] > 0], S[S[:, 0] < 0] * [-1, 1, 1]; return 1000 * np.quantile(np.concatenate([Tree(L).query(R)[0], Tree(R).query(L)[0]]), [.5, .9, 1]) if len(L) and len(R) else None


def tell(name, S, levels, plate=None):
    d = dict(name=name); print('\n' + name); m = mirror(S if plate is None else plate) if plate is None or len(plate) else None
    if m is not None: print('  left against mirrored right: median %.0f, 90%% %.0f, most %.0f mm' % tuple(m)); d['mirror_mm'] = [round(float(x), 1) for x in m]
    for sd, side in ((1, 'left'), (-1, 'right')):
        q = S if plate is None else plate
        if len(q): d[side] = {k: round(float(v), 3) for k, v in box(q, sd).items()}; print('  %-5s' % side, '  '.join('%s %.3f' % x for x in d[side].items()))
        d[side + '_levels'] = reach(S, sd, levels); print('        height: outer, front, rear ', '  '.join('%s: %s' % (y, ', '.join('%.3f' % x for x in v)) for y, v in d[side + '_levels'].items() if v))
    return d


def gaps(v, wearer, cloaks):
    out = []; tp = Tree(v.plate) if len(v.plate) else None; tr = Tree(np.concatenate([v.rest, wearer])); print('  %-34s %-5s %-6s %s' % ('mm from the cloth to the armor', '', 'layer', 'over the plate: 25% / half / 75%   whole shoulder: half, >25 mm, <8 mm'))
    for c in cloaks:
        l = f.load(c)[1][0]; P = l['pts'][:, :3].astype(float); T = f.tris(l['F']); _, lay, _ = f.outward(P, T, f.weights(l)); pc = f.pieces(P, T); r = dict(cloak=os.path.basename(c)); main = np.bincount(pc).argmax()
        for sd, side in ((1, 'left'), (-1, 'right')):
            for n, k in (('inner', 0), ('outer', 1)):
                S = spots(P, T[((lay == k) & (pc == main))[T].all(1)], .005); S = S[(S[:, 0] * sd > .17) & (S[:, 1] > .24) & (S[:, 1] < .62)]; a = 1000 * tp.query(S)[0] if tp else np.full(len(S), 1e4); b = 1000 * tr.query(S)[0]; g = np.minimum(a, b); q = g[a < b] if (a < b).any() else g
                r[side + '_' + n] = w = dict(plate=[round(float(x), 1) for x in np.quantile(q, [.25, .5, .75])], all=round(float(np.median(g)), 1), over25=round(float(100 * (g > 25).mean())), under8=round(float(100 * (g < 8).mean()))); print('  %-34s %-5s %-6s %3.0f / %3.0f / %3.0f %34.0f, %d%%, %d%%' % (r['cloak'], side, n, *w['plate'], w['all'], w['over25'], w['under8']))
        out.append(r)
    return out


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); a.add_argument('what', choices=('list', 'vest', 'helmet', 'gap')); a.add_argument('names', nargs='*'); a.add_argument('--tcp'); a.add_argument('--character'); a.add_argument('--json'); a = a.parse_args()
    try: s = json.load(open(os.path.join(HERE, 'refit_local.json')))
    except FileNotFoundError: s = {}
    tcp, man = a.tcp or s.get('tcp'), a.character or s.get('character'); C = classes(tcp) if tcp else {}; out = []
    def vest(n):
        if n.endswith('.p3d'): return Vest(n)
        if n not in C: raise SystemExit('No such vest model: %s. See the list command; it needs "tcp".' % n)
        return Vest(C[n][2], C[n][1])
    if a.what == 'list':
        for n, (c, h, _) in sorted(C.items()):
            if not a.names or any(x.lower() in n.lower() for x in a.names): print('%-26s %-34s hides %s' % (n, c, ', '.join(h) or 'nothing')); out.append(dict(model=n, cls=c, hides=h))
    elif a.what == 'vest':
        for n in a.names: v = vest(n); out.append(tell(n, np.concatenate([v.plate, v.rest]), LEVELS, v.plate))
    elif a.what == 'helmet':
        for n in a.names: l = min(f.load(n)[1], key=lambda l: l['res']); out.append(tell(os.path.basename(n), spots(l['pts'][:, :3].astype(float), f.shown(l)), np.arange(.56, .80, .04)))
    else: v = vest(a.names[0]); print(a.names[0]); out = gaps(v, spots(*body(man)), a.names[1:])
    if a.json: json.dump(out, open(a.json, 'w'), indent=1)


if __name__ == '__main__': main()
