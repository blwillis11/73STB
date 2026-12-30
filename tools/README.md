# Tools

Repeated jobs are saved as commands, so nobody has to work them out again. **Look here before writing a script, and add a row once you do a job a second time.**

## Shared by all our Arma mods

These live in one place, [`tools/` in Hannibal-Weapon-Systems](https://github.com/blwillis11/Hannibal-Weapon-Systems/tree/main/tools), and work on whichever mod you start them from. Its README has the full list. Get them once, beside this folder (a few seconds, it doesn't download the Hannibal mod):

```
cd ..
git clone --depth 1 --filter=blob:none --sparse https://github.com/blwillis11/Hannibal-Weapon-Systems
git -C Hannibal-Weapon-Systems sparse-checkout set tools
python3 Hannibal-Weapon-Systems/tools/hws.py setup
```

Then, from the 73STB folder:

| Job | Command |
|---|---|
| **Before every push:** missing files, damaged models and textures, textures that lost sharpness | `python3 ../Hannibal-Weapon-Systems/tools/hws.py check --base origin/master` |
| A model with its textures from several sides, `--rev origin/master` puts the old one above it | `python3 ../Hannibal-Weapon-Systems/tools/hws.py picture <x.p3d> -o out.jpg` |
| What is in a model, or with `--rev` what changed | `python3 ../Hannibal-Weapon-Systems/tools/hws.py model <x.p3d>` |
| The same for an animation | `python3 ../Hannibal-Weapon-Systems/tools/hws.py animation <x.rtm>` |
| `.paa` to `.png`, and back | `python3 ../Hannibal-Weapon-Systems/tools/hws.py png <x_co.paa> -o <folder>`, `... paa <x_co.png>` |
| Units, crews and groups that don't exist or that a Zeus can't see | `python3 ../Hannibal-Weapon-Systems/tools/hws.py configs` |
| What is in a `.pbo`, or a built config as text | `... pbo <x.pbo>`, `... config <config.bin>` |

A job that other mods could use goes there, not here.

## Tests

`tests/testkit.toml` lists what is tested, `tests/in_game.sqf` holds the checks in Arma. They run with testkit, which is in the shared tools too. The report is `tests/results/results.html`.

| Job | Command |
|---|---|
| Files, configs and scripts, without Arma: under a minute | `python3 ../Hannibal-Weapon-Systems/tools/hws.py test` |
| In Arma, on the PC with the test queue: a build first, then the tests | `python ../Hannibal-Weapon-Systems/tools/arma-test/build.py stb1`, then `python ../Hannibal-Weapon-Systems/tools/hws.py test --stage "In game" --set build=stb1` |
| Only some cases | `... --only "dress;cloak"` |

The checks in Arma wait for their turn in the queue and run on a desktop nobody sees. Until `tools/arma-test` is merged, it is on Hannibal's branch `claude/test-tools`. **When something breaks in the mod, add a case for it to `tests/in_game.sqf`.**

## Only for 73STB

Each explains itself at the top of the file, and with `--help` where it has options.

| Job | Command |
|---|---|
| Build both Workshop mods and upload them. Asks first, `--dry-run` uploads nothing | `python tools/publish.py [armor\|aux]` |
| Fill the dress uniform's awards list from the unit website | `python tools/update_dress_roster.py` |
| Recon Cloak: quick hood-down models from the hood-up ones, in seconds, to look at. `refit_cloak.py <shape> --down` makes the finished ones | `python tools/cloak.py down [shape ...]` |
| Recon Cloak: count cloth that passes through cloth, on all models | `python tools/cloak.py check [model.p3d ...]` |
| Recon Cloak: pictures from five sides | `python tools/cloak.py sheet <out.png> [model.p3d ...]` |
| Recon Cloak: refit one or more shapes to their vests, all steps and checks. On the PC only, it needs TCP's models | `python tools/refit_cloak.py --help` |
| Measure a vest or helmet, left and right apart, and its gap to a cloak | `python tools/study_vest.py --help` |
| Recon Cloak: count spots where armor comes through, in seven poses | `python tools/poke_cloak.py --help` |
| Build a version and open the hands-on cloak mission. It does nothing while Arma runs | `python tools/play_test.py --help` |
| Recon Cloak: the single steps that `refit_cloak.py` runs | `drape_cloak.py`, `fit_cloak.py`, `tidy_cloak.py`, `line_fold.py`, `pose_cloak.py`, `down_cloak.py`, `check_cloak.py` |

Never put in git: signing keys, Arma's `.rpt` logs, the awards list with members' names, or files taken from other people's mods.
