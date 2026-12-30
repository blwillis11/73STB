"""One command for the usual Recon Cloak steps. Needs git, numpy and scipy; sheet also needs Pillow.

    python tools/cloak.py down  [shape ...]              make the hood-down models from the finished hood-up ones
    python tools/cloak.py check [model.p3d ...]          count cloth that passes through cloth, for all models by default
    python tools/cloak.py sheet out.png [model.p3d ...]  draw models from five sides, one row each

Run down again whenever hood-up models have changed. Shapes are None Light Pads ODST Sharpshooter Breacher A_BaseSec and
Base (the one without a name, for any other vest); without a name, all of them are made, side by side on all processors.
The two source models are read from git's history: the hood-up cloak that all shapes started from and the author's hood-down one.
"""
import json, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); HOOD = os.path.join(ROOT, 'addons', 'armor', 'data', 'facewear', 'data', 'reconHood')
SHAPES = 'Base None Light Pads ODST Sharpshooter Breacher A_BaseSec'.split()
SOURCE = {'up': '320e566:addons/armor/data/facewear/data/reconHood/ReconCloak.p3d', 'down': 'af8ecca:tools/cloak_src/ReconCloak_Down.p3d'}


def model(shape, down=False): return os.path.join(HOOD, 'ReconCloak' + '_Down' * down + ('' if shape == 'Base' else '_' + shape) + '.p3d')


def source(name, folder):
    path = os.path.join(folder, name + '.p3d')
    with open(path, 'wb') as f: subprocess.run(['git', 'show', SOURCE[name]], cwd=ROOT, stdout=f, check=True)
    return path


def run(script, *args):
    r = subprocess.run([sys.executable, os.path.join(ROOT, 'tools', script), *args], capture_output=True, text=True); return r.stdout + (r.stderr if r.returncode else ''), r.returncode


def every(jobs):
    with ThreadPoolExecutor(os.cpu_count()) as pool: done = list(pool.map(lambda j: run(*j), jobs))
    for text, _ in done: print(text, end='')
    if any(code for _, code in done): sys.exit(1)


def sheet(out, models, W=520, views=((0, .2), (180, .2), (215, .35), (90, .1), (180, 1.))):
    """Plain grey picture of the finest level, front faces only as in Arma. 0 is from behind, 180 from the front."""
    import numpy as np
    from PIL import Image
    import fit_cloak as f
    rows = []
    for m in models:
        l = min((l for l in f.load(m)[1] if len(l['pts'])), key=lambda l: l['res']); P = l['pts'][:, :3].astype(float); T = f.tris(l['F']); N = f.vnormals(P, T); N /= np.linalg.norm(N, axis=1)[:, None] + 1e-12; row = []
        for az, el in views:
            a = np.radians(az); fw = np.array([np.sin(a), 0, np.cos(a)]); r = np.array([-np.cos(a), 0, np.sin(a)]); up = np.array([0, 1, 0]) * np.cos(el) - fw * np.sin(el); d = -(fw * np.cos(el) + np.array([0, np.sin(el), 0]))
            mid, s = np.array([0, .47, .03]), W * .98; x, y, z = (P - mid) @ r * s + W / 2, W / 2 - (P - mid) @ up * s, (P - mid) @ d; L = -d * .6 + r * .45 + np.array([0, .75, 0]); L /= np.linalg.norm(L); depth = np.full((W, W), 9e9); im = np.full((W, W), 235.)
            for t in T:
                X, Y = x[t], y[t]; D = (Y[1] - Y[2]) * (X[0] - X[2]) + (X[2] - X[1]) * (Y[0] - Y[2]); x0, x1, y0, y1 = max(int(X.min()), 0), min(int(X.max()) + 2, W), max(int(Y.min()), 0), min(int(Y.max()) + 2, W)
                if D >= -1e-9 or x1 <= x0 or y1 <= y0: continue
                gx, gy = np.meshgrid(np.arange(x0, x1), np.arange(y0, y1)); b0 = ((Y[1] - Y[2]) * (gx - X[2]) + (X[2] - X[1]) * (gy - Y[2])) / D; b1 = ((Y[2] - Y[0]) * (gx - X[2]) + (X[0] - X[2]) * (gy - Y[2])) / D
                b = np.stack([b0, b1, 1 - b0 - b1], 2); q = b @ z[t]; k = (b.min(2) >= -1e-6) & (q < depth[y0:y1, x0:x1]); depth[y0:y1, x0:x1][k] = q[k]; im[y0:y1, x0:x1][k] = 60 + 130 * np.abs(b[k] @ N[t] @ L)
            row.append(im)
        rows.append(np.hstack(row))
    Image.fromarray(np.clip(np.vstack(rows), 0, 255).astype('u1')).save(out)


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ('down', 'check', 'sheet'): sys.exit(__doc__)
    what, args = sys.argv[1], sys.argv[2:]; models = [p for s in SHAPES for p in (model(s), model(s, True)) + (model('Army' if s == 'Base' else s + '_Army'),)]
    if what == 'down':
        wrong = set(args) - set(SHAPES)
        if wrong: sys.exit('No such shape: ' + ', '.join(wrong))
        try: poses = ['--poses', json.load(open(os.path.join(ROOT, 'tools', 'refit_local.json')))['test_poses']]      # see refit_cloak.py
        except FileNotFoundError: poses = []
        with tempfile.TemporaryDirectory() as t: up, down = source('up', t), source('down', t); every([('down_cloak.py', down, model(s), model(s, True), '--start', up, *poses) for s in args or SHAPES])
    elif what == 'check': every([('check_cloak.py', m) for m in args or models if os.path.exists(m)])
    else: sheet(args[0], args[1:] or [m for m in models if os.path.exists(m)])


if __name__ == '__main__': main()
