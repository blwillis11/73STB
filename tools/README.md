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

A job that other mods could use goes there, not here.

## More shared tools, in the OCI repository

[`tools/` in Outer-Colony-Insurgency](https://github.com/blwillis11/Outer-Colony-Insurgency/tree/main/tools) also works on any mod. Use it for what `hws.py` doesn't do:

| Job | Script in its `tools/arma` |
|---|---|
| Config check without the game: undefined units and crews, braces, group files that never load, things a Zeus can't see | `check_mod.py <mod folder>` |
| List or copy files out of a `.pbo` | `pbo.py` |
| A built `config.bin` as text | `derap.py` |
| Shape of a built model (ODOL), also as a picture | `odol.py`, `render.py` |
| Soldiers in Arma's own poses, for pictures | `rtm.py`, `skin.py` |

## Only for 73STB

Each explains itself at the top of the file, and with `--help` where it has options.

| Job | Command |
|---|---|
| Build both Workshop mods and upload them. Asks first, `--dry-run` uploads nothing | `python tools/publish.py [armor\|aux]` |
| Fill the dress uniform's awards list from the unit website | `python tools/update_dress_roster.py` |
| Recon Cloak: count cloth that passes through cloth | `python tools/check_cloak.py <model.p3d>` |
| Recon Cloak: the steps of a refit to a vest | `drape_cloak.py`, `fit_cloak.py`, `tidy_cloak.py`, `line_fold.py`, `pose_cloak.py` |

Never put in git: signing keys, Arma's `.rpt` logs, the awards list with members' names, or files taken from other people's mods.
