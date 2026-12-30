"""Refit the hood-up Recon Cloak to the TCP vests: one command from the original cloak to the checked model. Needs numpy and scipy.

    python tools/refit_cloak.py Breacher Sharpshooter            these shapes, side by side, each with its _Army twin
    python tools/refit_cloak.py all --jobs 3 --out some/folder   every shape, three at a time, not into the mod
    python tools/refit_cloak.py Breacher --rounds 2 --keep       continue from the drape, room and bones of the last run
    python tools/refit_cloak.py Breacher --finish                only step 5 again, from the cloth as it hung before
    python tools/refit_cloak.py Breacher --down                  the hood-down cloak from the finished hood-up one, with the same last steps

What it does for a shape, all settings are in SHAPES below:
1. fit_cloak     first taut fit on what the vest's class shows (parts in HIDE are left out)
2. drape_cloak   lets it hang; fit_cloak --draped gives resting cloth the bones of the plate under it; tidy_cloak
3. pose test     poke_cloak in TEST poses; where something shows, that spot gets the bones of the plate, then the last spots are
                 raised (all but prone). If more than FEW are left it gets more room, and again from 2 (--rounds)
4. _Army twin    the same shoulders under a hood for the Army helmets
5. tidy_cloak lays every other level (first person, further away) on the finest one; pose_cloak, line_fold; then the last spots
   are raised on each level by itself; check_cloak, and the pose test once more on every level of the finished model

Where the files are comes from tools/refit_local.json, which is not in git:
    {"tcp": "P:/tcp", "character": ".../A3_character_example.p3d", "poses": "poses.npz", "test_poses": "poses_test.npz", "rifle": "rifle.npz", "work": "D:/cloak_work"}
"tcp" is the folder with editable TCP models, only read. poses: see pose_cloak.py. In "work" each shape gets its log, its sheet and its room.
"""
import argparse, json, os, shutil, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy.spatial import cKDTree as Tree
import cloak, fit_cloak as f, poke_cloak as p

HERE = os.path.dirname(os.path.abspath(__file__)); M43D, M43A = ('characters/BLUFOR/UNSC/' + s for s in ('Marines/Vests/M43D/M43D_', 'Army/Vests/M43A/M43A_'))
HELM = 'characters/BLUFOR/UNSC/'; MARINE = [HELM + 'Marines/Headgear/helmet_ECH55D/h_helmet_ECH55D_' + s for s in ('Black', 'DP')]
ARMY = [HELM + 'Army/Headgear/helmet_' + s for s in ('CH43A/h_helmet_CH43A', 'CH43A/h_helmet_CH43A_ChinstrapOffset', 'ECH43A/h_helmet_ECH43A_Black', 'ECH35J/h_helmet_ECH35J_Black')]
HIDE = 'wristdefaultl,wristdefaultr,wristtacpad,wristugps,collararmored,collarflak'  # hidden by the base classes; the pose test does include the collars
TEST = ['rest', 'down', 'r_low', 'r_aim', 'r_crouch', 'r_kneel', 'r_prone']; REPAIR = TEST[1:]; LIFT = TEST[:-1]; FEW = 10; COMMON = dict(clear=.005, draped=1, cord=.12, more=[])
# fit: what the cloth lies on. test: what must not show, normally the variant with the most parts
SHAPES = {'Breacher': dict(fit=[M43D + 'BREACHER_1'], test=[M43D + 'BREACHER_4']), 'Sharpshooter': dict(fit=[M43D + 'SHARPSHOOTER_1'], test=[M43D + 'SHARPSHOOTER_4']),
          'ODST': dict(fit=[M43D + 'ODST_1'], test=[M43D + 'ODST_4']), 'Pads': dict(fit=[M43D + 'Pads_1', M43D + 'Pads_4'], test=[M43D + 'Pads_4']),
          'Light': dict(fit=[M43D + 'Light_1', M43D + 'Light_4'], test=[M43D + 'Light_4']), 'None': dict(fit=[M43D + 'Light'], test=[M43D + 'Light']),
          'A_BaseSec': dict(fit=[M43A + 'BaseSec_1'], test=[M43A + 'BaseSec_3'])}


def at_(v, w, k): return np.einsum('ij,ij->i', v.g[1][k], w[v.T[v.g[0][k]]])


def local():
    try: s = json.load(open(os.path.join(HERE, 'refit_local.json')))
    except FileNotFoundError: sys.exit('tools/refit_local.json is missing, see the top of this file')
    return s


def shade(path, poses, under=.004, most=.03, rounds=12):
    """A shadow model above the cloth throws hard dark patches on it. Its whole surface goes a few mm under the cloth, standing and in the poses. No other level changes."""
    head, L = f.load(path); a = min((l for l in L if len(l['pts'])), key=lambda l: l['res']); b = next(l for l in L if abs(l['res'] - 10000) < 1); P, Q = a['pts'][:, :3].astype(float), b['pts'][:, :3].astype(float); Q0 = Q.copy(); W, V = f.weights(a), f.weights(b)
    T, U = f.tris(a['F']), f.tris(b['F']); D, lay, _ = f.outward(P, T, W); T = T[~(lay[T] == 0).any(1)]; sign = np.sign((f.fnormals(P, T) * D[T].sum(1)).sum()); ga, gb = p.grid(P, T, .003), p.grid(Q, U, .005); at = U[gb[0]]; r0 = p.at(Q0, U, gb); X = []
    same = np.unique(np.round(Q0, 5), axis=0, return_inverse=True)[1].ravel()                          # points on one spot move together, so the shape stays closed
    for x in p.poses(poses, ['rest', 'r_low', 'r_aim', 'r_crouch', 'r_prone']).values(): A = p.skin(P, W, x); N = f.fnormals(A, T); N = N / (np.linalg.norm(N, axis=1)[:, None] + 1e-12) * sign; S = p.at(A, T, ga); X.append((x, Tree(S), S, N[ga[0]]))
    _, t0, s0, n0 = X[0]
    for _ in range(rounds):
        high = np.zeros(len(at))
        for x, t, S, N in X: q = p.at(p.skin(Q, V, x), U, gb); d, k = t.query(q); h = ((q - S[k]) * N[k]).sum(1); high = np.maximum(high, np.where((d * d - h * h < .006 ** 2) & (np.linalg.norm(r0 - s0[k], axis=1) < .04) & (h < .03), h + under, 0))      # spots of other body parts do not count
        if (high > .001).mean() < .004: break
        push = np.zeros(same.max() + 1); np.maximum.at(push, same[at].ravel(), (high[:, None] * np.clip(gb[1] * 1.5, 0, 1)).ravel()); Q -= .8 * push[same][:, None] * n0[t0.query(Q)[1]]
        m = Q - Q0; Q = Q0 + m * np.minimum(1, most / (np.linalg.norm(m, axis=1) + 1e-12))[:, None]
    b['pts'][:, :3] = Q; f.renormal(b, Q0, Q); f.save(path, head, L); return int((np.linalg.norm(Q - Q0, axis=1) > 1e-4).sum())

class Job:
    def __init__(s, name, a, set_):
        s.name, s.a, s.set = name, a, set_; s.o = {**COMMON, **SHAPES[name]}; s.dir = os.path.join(set_['work'], name); os.makedirs(s.dir, exist_ok=True); s.log = open(os.path.join(s.dir, 'log.txt'), 'a')
        s.tcp = lambda l: [os.path.join(set_['tcp'], x + '.p3d') for x in l]; s.at = lambda n: os.path.join(s.dir, n)

    def say(s, *t): print('%s %-13s' % (time.strftime('%H:%M:%S'), s.name), *t, flush=True)

    def run(s, tool, *args):
        t = time.time(); r = subprocess.run([sys.executable, os.path.join(HERE, tool + '.py'), *map(str, args)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True); s.log.write('%s %s\n%s(%.0f s)\n' % (tool, ' '.join(map(str, args)), r.stdout, time.time() - t)); s.log.flush()
        if r.returncode: raise RuntimeError('%s failed, see %s' % (tool, s.log.name))
        return r.stdout

    def hang(s, out, helmets, *more):
        o = s.o; fit, h = s.tcp(o['fit']), s.tcp(helmets); hide = ['--hide', HIDE, '--clear', o['clear']]; room = ['--room', s.at('room.npz')] if os.path.exists(s.at('room.npz')) else []
        s.run('drape_cloak', s.at('first.p3d'), s.at('d_' + out), *fit, *hide, '--start', s.up, '--body', s.set['character'], '--helmet', *h, '--ease', 0, '--cord', o['cord'], '--cord-width', .12, *room, *o['more'], *more)
        s.run('fit_cloak', s.at('d_' + out), s.at('f_' + out), *fit, *hide, '--helmet', *h, '--reach', .02, '--draped', o['draped'], '--body', s.set['character'])

    def tidy(s, out, helmets, finest=False):
        s.follows(s.at('f_' + out), s.at('g_' + out)); h = s.tcp(helmets)
        s.run('tidy_cloak', s.at('g_' + out), s.at(out), '--start', s.up, '--helmet', *h, *(['--finest'] if finest else ['--poses', s.set['test_poses']]))

    def poke(s, path, helmets, names=TEST):
        """What shows through, per pose; and the spots, for more room."""
        C = p.Cloak(path, s.up); X = p.poses(s.set['test_poses'], names); A = [p.Armor(v) for v in s.tcp(s.o['test'])] + [p.Armor(s.set['character'], body=True)]
        def one(q):
            (n, x), v = q
            if isinstance(v, str): S, h = p.helmet(path, v, x); return n, os.path.basename(v)[2:-4], len(h), C.r[Tree(C.r).query(S)[1]] if len(h) else S, h
            k, h, j = C.poke(v, x); m = C.head[j] < .1; k, h, j = k[m], h[m], j[m]; return n, v.name, len(k), C.r[j], h, v.r[k], {b: at_(v, w, k) for b, w in v.W.items() if b in f.BONES}
        with ThreadPoolExecutor(3) as e: r = list(e.map(one, [(q, v) for q in X.items() for v in A + s.tcp(helmets)]))
        return {'%s %s' % (n, v): int(c) for n, v, c, *_ in r if c}, r

    def levels(s, path):
        """The same for the levels for first person and for further away, on the vest it was fitted to."""
        X = p.poses(s.set['test_poses'], ['rest', 'r_low', 'r_aim', 'r_crouch']); v = p.Armor(s.tcp(s.o['fit'])[0])
        def one(res): C = p.Cloak(path, s.up, res); r = [(n, C.poke(v, x)) for n, x in X.items()]; return 'LOD %g: ' % res + (', '.join('%s %d' % (n, c) for n, (k, h, j) in r for c in [(C.head[j] < .1).sum()] if c) or 'nothing')
        return ' | '.join(map(one, (1100., 2., 3., 4.)))

    def room(s, r):
        z = np.load(s.at('d_up.npz')); X0, X1, T = z['X0'], z['X1'], z['T']; fn = s.at('room.npz'); old = np.load(fn)['room'] if os.path.exists(fn) else np.zeros(len(X0)); want = np.zeros(len(X0)); t = Tree(X1)
        for _, _, c, R, h, *more in r:
            if not c: continue
            if more:
                m = np.linalg.norm(more[0] - R, axis=1) < .03; R, h = R[m], h[m]                                            # with enough room already, it is the bones that differ
                if not m.any(): continue
            q = np.unique((R / .006).round(), axis=0, return_inverse=True)[1].ravel(); m = np.zeros(q.max() + 1); np.maximum.at(m, q, h + .003); pt = np.zeros((q.max() + 1, 3)); pt[q] = R
            for x, a in zip(pt, m): i = np.array(t.query_ball_point(x, .055), int); want[i] = np.maximum(want[i], a * np.clip(1.3 - np.linalg.norm(X1[i] - x, axis=1) / .042, 0, 1))
        G = f.graph(X0, T, np.ones(len(X0), int), np.zeros(len(X0), int))
        soft = want
        for _ in range(6): soft = np.maximum(.5 * soft + .5 * (G @ soft), .85 * want)      # smooth round it, but the spot itself keeps what it needs
        want = soft
        new = np.minimum(old + 1.1 * want, .05); np.savez(fn, room=new); return 'extra room up to %.0f mm, on %.0f%% of the cloth' % (1000 * new.max(), 100 * (new > .002).mean())

    def bones(s, r):
        got = False
        for _, _, c, R, h, *more in r:
            if c and more: s.follow(R, more[1]); got = True
        return got

    def follow(s, R, B):
        """Note spots where the cloth has to go along with the armor under it: place, bones, and how far, more each time."""
        fn = s.at('follow.npz'); names = sorted(f.BONES); new = np.stack([B.get(b, np.zeros(len(R))) for b in names], 1); q = np.unique((R / .012).round(), axis=0, return_inverse=True)[1].ravel(); n = np.bincount(q)
        mean = lambda V: np.stack([np.bincount(q, x) for x in V.T], 1) / n[:, None]; P, W = mean(R), mean(new); ok = W.sum(1) > .5; P, W = P[ok], W[ok] / W[ok].sum(1)[:, None]; old = np.load(fn) if os.path.exists(fn) else dict(P=np.zeros((0, 3)), W=np.zeros((0, len(names))), k=np.zeros(0)); k = np.full(len(P), .5)
        if len(old['k']) and len(P):
            d, j = Tree(old['P']).query(P); k = np.where(d < .025, 1 - .5 * (1 - old['k'][j]), .5)
        np.savez(fn, P=np.concatenate([old['P'], P]), W=np.concatenate([old['W'], W]), k=np.concatenate([old['k'], k]))

    def copy(s, a, b):
        for n in ('f_up.p3d', 'd_up.npz', 'follow.npz'):
            if os.path.exists(s.at(a + n)): shutil.copyfile(s.at(a + n), s.at(b + n))
            elif os.path.exists(s.at(b + n)): os.remove(s.at(b + n))

    def follows(s, path, out):
        head, L = f.load(path)
        if os.path.exists(s.at('follow.npz')): s.rebone(L)
        if os.path.exists(s.at('lift.npz')): s.raised(L)
        f.save(out, head, L)

    def raised(s, L, spots='lift.npz'):
        z = np.load(s.at(spots)); a = min((l for l in L if len(l['pts'])), key=lambda l: l['res']); P = a['pts'][:, :3].astype(float); T = f.tris(a['F']); D, lay, _ = f.outward(P, T, f.weights(a)); T = T[(lay[T] == 1).all(1)]; N = f.vnormals(P, T); u = np.unique(T); N = N[u] * np.sign((N[u] * D[u]).sum(1))[:, None]; t = Tree(P[u])
        for l in L:
            if not len(l['pts']): continue
            X = l['pts'][:, :3].astype(float); d, j = t.query(X, 8); w = 1 / (d + .004) ** 2; n = (w[:, :, None] * N[j]).sum(1); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-12; h = np.zeros(len(X))
            for q, m in zip(z['P'], z['h']): e = np.linalg.norm(X - q, axis=1) / .055; h = np.maximum(h, m * np.where(e < 1, 1 - (np.maximum(e - .25, 0) / .75) ** 2 * (3 - 2 * np.maximum(e - .25, 0) / .75), 0))
            Y = X + n * h[:, None]; l['pts'][:, :3] = Y; f.renormal(l, X, Y)

    def lift(s, r, spots='lift.npz'):
        """Note spots to raise the cloth by what is missing there, without letting it hang again."""
        fn = s.at(spots); old = np.load(fn) if os.path.exists(fn) else dict(P=np.zeros((0, 3)), h=np.zeros(0)); P, H = [old['P']], [old['h']]
        for _, _, c, R, h, *more in r:
            if not c or not more: continue
            q = np.unique((R / .012).round(), axis=0, return_inverse=True)[1].ravel(); m = np.zeros(q.max() + 1); np.maximum.at(m, q, h); at = np.stack([np.bincount(q, x) for x in R.T], 1) / np.bincount(q)[:, None]
            had = np.zeros(len(at))
            if len(old['h']): d, j = Tree(old['P']).query(at); had = np.where(d < .03, old['h'][j], 0)
            P.append(at); H.append(np.minimum(had + m + .006, .035))
        np.savez(fn, P=np.concatenate(P), h=np.concatenate(H))

    def touch(s, src):
        """Tidying and the pose fixes move the cloth by a few mm. Raise what shows through after them, on each level by itself."""
        path, spots = s.at('done_' + src), 'touch_%s.npz' % src; before = f.load(path)[1]; body = [p.Armor(s.set['character'], body=True)]; X = p.poses(s.set['test_poses'], LIFT); note = []; vests = {v: p.Armor(s.tcp([v])[0]) for v in {*s.o['test'], *s.o['fit']}}
        for res in (1., 1100., 2., 3., 4.):
            A = [vests[v] for v in (s.o['test'] if res == 1 else s.o['fit'])] + (body if res in (1, 1100) else []); todo = [(v, x) for v in A for x in X.values()]
            least = 1e9
            for i in range(4):
                C = p.Cloak(path, s.up, res)
                def one(q): v, x = q; k, h, j = C.poke(v, x); m = (C.head[j] < .1) & (h < .03); return 0, 0, m.sum(), C.r[j][m], h[m], v.r[k][m]
                with ThreadPoolExecutor(4) as e: r = list(e.map(one, todo))
                n = sum(x[2] for x in r); note.append('%g: %d' % (res, n)); todo = [q for q, x in zip(todo, r) if x[2]]      # raising only covers more, so clean poses stay clean
                if n < least: least = n; best = next(l for l in f.load(path)[1] if abs(l['res'] - res) < 1e-3 * max(res, 1))
                if n <= (2 * FEW if res == 1 else 0) or i == 3: break                            # up close a bump would be worse than a few points
                if os.path.exists(s.at(spots)): os.remove(s.at(spots))
                s.lift(r, spots); head, L = f.load(path); s.raised([l for l in L if abs(l['res'] - res) < 1e-3 * max(res, 1)], spots); f.save(path, head, L)
            head, L = f.load(path); f.save(path, head, [best if abs(l['res'] - res) < 1e-3 * max(res, 1) else l for l in L])      # the pass that left the least
        s.better(path, before); s.say(src, 'raised after the last steps, points left per level:', ', '.join(note))

    def better(s, path, before):
        """Raising can push coarse triangles into another spot. Per level the version stays that shows less in the poses seen most."""
        head, L = f.load(path); v = p.Armor(s.tcp(s.o['fit'])[0]); X = p.poses(s.set['test_poses'], ['rest', 'r_low', 'r_aim', 'r_crouch']); other = path + '.before'; f.save(other, head, before)
        def shows(q): C = p.Cloak(q[0], s.up, q[1]); return sum((C.head[j] < .1).sum() for k, h, j in (C.poke(v, x) for x in X.values()))
        R = (1100., 2., 3., 4.)
        with ThreadPoolExecutor(4) as e: n = list(e.map(shows, [(q, r) for r in R for q in (path, other)]))
        old = [r for i, r in enumerate(R) if n[2 * i + 1] < n[2 * i]]; f.save(path, head, [b if any(abs(l['res'] - r) < 1e-3 * max(r, 1) for r in old) else l for l, b in zip(L, before)]); os.remove(other)
        s.say(os.path.basename(path), 'levels: raised/before', dict(zip(R, zip(map(int, n[::2]), map(int, n[1::2])))))

    def rebone(s, L):
        z = np.load(s.at('follow.npz')); names = sorted(f.BONES)
        for l in L:
            if not len(l['pts']): continue
            X = l['pts'][:, :3].astype(float); W = f.weights(l); M = np.stack([W.get(b, np.zeros(len(X))) for b in names], 1); d = np.linalg.norm(X[:, None] - z['P'][None], axis=2); g = z['k'] * np.clip(1.4 - d / .035, 0, 1); G = g.max(1); m = (G > .01) & (M.sum(1) > .01)
            M[m] = M[m] / M[m].sum(1)[:, None] * (1 - G[m])[:, None] + (g[m] ** 2 @ z['W']) / (g[m] ** 2).sum(1)[:, None] * G[m][:, None]; f.limit(M); f.set_weights(l, {b: M[:, i] for i, b in enumerate(names)})

    def finish(s, src, out):
        s.run('pose_cloak', s.at(src), s.at('p_' + src), '--start', s.up, '--poses', s.set['poses'], '--rifle', s.set['rifle']); s.run('line_fold', s.at('p_' + src), s.at('done_' + src), '--start', s.up); s.touch(src); shade(s.at('done_' + src), s.set['test_poses']); c = s.run('check_cloak', s.at('done_' + src))
        shutil.copyfile(s.at('done_' + src), os.path.join(s.a.out, out)); return c

    def down(s):
        """The hood-down cloak from the finished hood-up one: down_cloak.py, then the spots where armor still shows."""
        s.up = os.path.join(s.set['work'], 'down.p3d'); out = 'ReconCloak_Down_%s.p3d' % s.name
        s.run('down_cloak', s.up, os.path.join(s.a.out, 'ReconCloak_%s.p3d' % s.name), s.at('done_down.p3d'), '--start', os.path.join(s.set['work'], 'up.p3d'), '--poses', s.set['test_poses'])
        s.touch('down.p3d'); shade(s.at('done_down.p3d'), s.set['test_poses']); shutil.copyfile(s.at('done_down.p3d'), os.path.join(s.a.out, out))
        s.say(out, 'shows through:', s.poke(s.at('done_down.p3d'), [], TEST)[0] or 'nothing'); s.say(out, 'other levels:', s.levels(s.at('done_down.p3d')))

    def shadow(s):
        for n in ('%s', '%s_Army', 'Down_%s'): o = 'ReconCloak_%s.p3d' % (n % s.name); s.say(o, 'shadow points moved:', shade(os.path.join(s.a.out, o), s.set['test_poses']))

    def go(s):
        if s.a.shadow: return s.shadow()
        if s.a.down: return s.down()
        s.up = os.path.join(s.set['work'], 'up.p3d'); marine = MARINE
        if s.a.finish: return s.ends(marine)
        if os.path.exists(s.at('lift.npz')): os.remove(s.at('lift.npz'))
        for n in ('room', 'follow'):
            if not s.a.keep and os.path.exists(s.at(n + '.npz')): os.replace(s.at(n + '.npz'), s.at(n + '_before.npz'))
        s.run('fit_cloak', s.up, s.at('first.p3d'), *s.tcp(s.o['fit']), '--hide', HIDE, '--clear', s.o['clear'], '--helmet', *s.tcp(marine))
        best = 1e9
        for k in range(s.a.rounds + 1):
            if not (not k and s.a.keep and os.path.exists(s.at('f_up.p3d'))): s.hang('up.p3d', marine)                       # else the last drape still stands
            at = 0
            for i in range(5):                                                                 # the bones can be changed without letting the cloth hang again
                s.follows(s.at('f_up.p3d'), s.at('g_up.p3d')); n, r = s.poke(s.at('g_up.p3d'), [], REPAIR); s.say('round %d.%d' % (k, i), 'shows through:', n or 'nothing')
                worth = sum(c * (.1 if 'prone' in q else 1) for q, c in n.items())
                if worth < best: best = worth; at = i; s.copy('', 'best_')         # a repair can also make it worse, so the best one counts
                if not n or i == 4 or i - at > 1 or not s.bones(r): break
            s.copy('best_', ''); s.follows(s.at('f_up.p3d'), s.at('g_up.p3d'))
            for i in range(6):                                                                 # the last spots: raise the cloth right there
                n, r = s.poke(s.at('g_up.p3d'), [], LIFT); s.say('round %d, lift %d' % (k, i), 'shows through:', n or 'nothing')
                if not n or i == 5: break
                s.lift(r); s.follows(s.at('f_up.p3d'), s.at('g_up.p3d'))
            s.tidy('up.p3d', marine, True); n, r = s.poke(s.at('up.p3d'), marine[:1]); s.say('round', k, 'with the helmet:', n or 'nothing')
            if sum(n.values()) <= FEW or k == s.a.rounds: break
            s.say(s.room(r))
        s.ends(marine)

    def ends(s, marine):
        """Both hoods, every level and the last tests, from the shoulders as they stand."""
        def twin(): s.a.finish or s.hang('army.p3d', ARMY, '--below', s.at('d_up.npz')); s.tidy('army.p3d', ARMY)
        def last(src, out, h, first):
            first(); c = s.finish(src, out); s.say(out, 'cloth through cloth:\n' + c.rstrip()); s.say(out, 'shows through:', s.poke(s.at('done_' + src), h, TEST)[0] or 'nothing'); s.say(out, 'other levels:', s.levels(s.at('done_' + src)))
        with ThreadPoolExecutor(2) as e:                                                       # the two hoods share only the shoulders, which stand by now
            for x in [e.submit(last, 'up.p3d', 'ReconCloak_%s.p3d' % s.name, marine[:1], lambda: s.tidy('up.p3d', marine)), e.submit(last, 'army.p3d', 'ReconCloak_%s_Army.p3d' % s.name, ARMY, twin)]: x.result()


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); a.add_argument('shapes', nargs='+'); a.add_argument('--jobs', type=int, default=2); a.add_argument('--rounds', type=int, default=3); a.add_argument('--keep', action='store_true'); a.add_argument('--finish', action='store_true', help='only the last steps again, from the cloth as it hung before'); a.add_argument('--down', action='store_true', help='make the hood-down cloaks from the finished hood-up ones in --out'); a.add_argument('--shadow', action='store_true', help='only put the shadow models of the finished cloaks in --out under the cloth'); a.add_argument('--out', default=os.path.join(HERE, '../addons/armor/data/facewear/data/reconHood')); a.add_argument('--work')
    a = a.parse_args(); names = list(SHAPES) if a.shapes == ['all'] else a.shapes; wrong = set(names) - set(SHAPES); set_ = local(); set_['work'] = a.work or set_['work']
    if wrong: sys.exit('No such shape: ' + ', '.join(wrong))
    os.makedirs(set_['work'], exist_ok=True); os.makedirs(a.out, exist_ok=True); os.environ['OMP_NUM_THREADS'] = os.environ['OPENBLAS_NUM_THREADS'] = '1'
    if os.name == 'nt': import ctypes; k = ctypes.windll.kernel32; k.GetCurrentProcess.restype = ctypes.c_void_p; k.SetPriorityClass(ctypes.c_void_p(k.GetCurrentProcess()), 0x4000)  # below normal, also for the steps it starts
    up = os.path.join(set_['work'], 'up.p3d')
    for k in ('up', 'down'):
        if not os.path.exists(up.replace('up.p3d', k + '.p3d')): shutil.copyfile(cloak.source(k, set_['work']), up.replace('up.p3d', k + '.p3d'))
    def one(n):
        try: Job(n, a, set_).go(); return True
        except Exception as e: print(n, 'stopped:', repr(e), flush=True)
    with ThreadPoolExecutor(a.jobs) as e: ok = list(e.map(one, names))
    sys.exit(0 if all(ok) else 1)


if __name__ == '__main__': main()
