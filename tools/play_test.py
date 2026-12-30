"""Try a version of the mod in Arma 3 without publishing it. Windows only.

    python tools/play_test.py build [commit]        build a commit (default: the last one here), signed, into the play folder
    python tools/play_test.py play [--check]        open the hands-on mission on the normal screen, for a person

--check only says whether it could start now, and never starts Arma.
build uses the building and signing steps of publish.py and never uploads. It works on its own copy of the commit, not on this folder.
play refuses to start while any Arma 3 runs, because it may be somebody's game.
Tests that run by themselves go through the arma-test tools of the Hannibal repo.
Settings come from tools/refit_local.json, which is not in git:
    {"arma": ".../Arma 3", "workshop": ".../workshop/content/107410", "play": "folder for the play build"}
"""
import argparse, json, os, re, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(HERE)

# CBA, ACE, KAT, Age of Reclamation, Trebuchet, First Contact, Cole Protocol, Naval Special Weapons, Flat Map, ACE Arsenal Extended
MODS = '450814997 463939057 2020940806 3683921847 769440155 1572627279 3389065865 3030763630 3609709832 2522638637'.split(); OURS = ('main', 'armor')
TRYOUT = os.path.join(HERE, 'arma', 'CloakTryout.flat_green_terrain')


def running(): return re.findall(r'"(arma3(?:_x64|profiling_x64|diag_x64|server_x64|_be|battleye|server)?\.exe)"', subprocess.run(['tasklist', '/fo', 'csv', '/nh'], capture_output=True, text=True).stdout, re.I)


def mission(folder, work):
    """A copy of the mission and the file that makes Arma open it with -autotest."""
    to = os.path.join(work, 'mission', os.path.basename(folder)); shutil.rmtree(to, ignore_errors=True); shutil.copytree(folder, to); cfg = os.path.join(work, 'autotest.cfg')
    open(cfg, 'w').write('class TestMissions { class One { campaign = ""; mission = "%s"; }; };\n' % os.path.normpath(to)); return cfg


def build(s, commit):
    commit = subprocess.run(['git', 'rev-parse', '--verify', commit + '^{commit}'], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip(); src = os.path.join(s['play'], 'src')
    if running(): sys.exit('Arma 3 is running. A build slows down a game and Arma keeps the old files open, so nothing was built.')
    if not os.path.isdir(os.path.join(src, '.git')): subprocess.run(['git', 'clone', '-q', '--no-checkout', ROOT, src], check=True)
    subprocess.run(['git', 'fetch', '-q', ROOT, commit], cwd=src, check=True); subprocess.run(['git', 'checkout', '-q', '--detach', commit], cwd=src, check=True)
    code = 'import sys; sys.path.insert(0, "tools"); sys.dont_write_bytecode = True\nimport publish as p\np.build(p.hemtt(), p.current_version(), p.signing_folder(), True, False)'
    log = os.path.join(s['play'], 'build.log')
    with open(log, 'w') as f: code = subprocess.run([sys.executable, '-c', code], cwd=src, stdout=f, stderr=subprocess.STDOUT).returncode
    text = re.sub(r'\x1b\[[0-9;]*m', '', open(log, errors='replace').read()); print('%d errors, %d warnings, full text in %s' % (len(re.findall(r'^error', text, re.M)), len(re.findall(r'^warning', text, re.M)), log)); print(text.strip().splitlines()[-1] if text.strip() else '')
    if code: sys.exit('The build failed, the play folder still has the last one.')
    done = os.path.join(src, '.hemttout', 'release')
    for m in OURS:   # one mod folder per addon, publish.py's own folders hold main together with all the others
        to = os.path.join(s['play'], '@73STB_' + m); new = to + '.new'; shutil.rmtree(new, ignore_errors=True); os.makedirs(os.path.join(new, 'addons')); shutil.copytree(os.path.join(done, 'keys'), os.path.join(new, 'keys'))
        files = [x for x in os.listdir(os.path.join(done, 'addons')) if re.fullmatch(r'73stb_%s\.pbo(\..+\.bisign)?' % m, x, re.I)]
        if len(files) != 2: sys.exit('Expected 73STB_%s.pbo and its signature, found %s. The play folder still has the last one.' % (m, files))
        for x in files: shutil.copy2(os.path.join(done, 'addons', x), os.path.join(new, 'addons', x))
        shutil.rmtree(to, ignore_errors=True); os.replace(new, to)
    open(os.path.join(s['play'], 'commit.txt'), 'w').write(commit); print('Play folder now has', commit[:9])


def mods(s): return [os.path.join(s['workshop'], m) for m in MODS] + [os.path.join(s['play'], '@73STB_' + m) for m in OURS]


def play(s, check):
    m = mods(s); missing = [x for x in [s['arma'], os.path.join(TRYOUT, 'mission.sqm'), *m] if not os.path.exists(x)]
    if missing: sys.exit('Missing, so Arma was not started:\n' + '\n'.join(missing))
    if running(): sys.exit('Arma 3 is running, so nothing was started. Close it if it is yours, or try again in a few minutes.')
    if check: print('Everything is there and no Arma is running.'); return
    if b'steam.exe' not in subprocess.run(['tasklist'], capture_output=True).stdout.lower(): sys.exit('Steam is not running. Start Steam first.')
    p = subprocess.Popen([os.path.join(s['arma'], 'arma3_x64.exe'), '-noSplash', '-skipIntro', '-noLauncher', '-world=empty', '-autotest=' + mission(TRYOUT, s['play']), '-mod=' + ';'.join(m)], cwd=s['arma']); print('Arma 3 is starting (process %d). The mission opens by itself.' % p.pid)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); q = a.add_subparsers(dest='what', required=True); b = q.add_parser('build'); b.add_argument('commit', nargs='?', default='HEAD'); b = q.add_parser('play'); b.add_argument('--check', action='store_true')
    a = a.parse_args()
    try: s = json.load(open(os.path.join(HERE, 'refit_local.json')))
    except FileNotFoundError: sys.exit('tools/refit_local.json is missing, see the top of this file')
    s['play'] = os.path.abspath(s['play']); os.makedirs(s['play'], exist_ok=True)
    if a.what == 'build': build(s, a.commit)
    else: play(s, a.check)


if __name__ == '__main__': main()
