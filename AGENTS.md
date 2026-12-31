# Working on the 73rd STB mod

An Arma 3 mod for the 73rd STB unit, built with [HEMTT](https://github.com/BrettMayson/HEMTT) (prefix `73STB`, main prefix `z`). The default branch is `master`.

**This repository is public.** Never commit signing keys, members' names or awards, Arma's `.rpt` logs, files taken from other people's mods (without their permission), or private details about the owner.

## Start here

1. [docs/handover/open-work.md](docs/handover/open-work.md): the to-do list.
2. [docs/handover/decisions.md](docs/handover/decisions.md): what the owner has decided and what was learned, by topic. Read the part for your job before changing it.
3. [tools/README.md](tools/README.md): **look here before writing a script.**
4. Private notes (the owner's PC folders, signing, what is open in the private repo) are in `docs/handover-73stb.md` of [Hannibal Weapon Systems](https://github.com/blwillis11/Hannibal-Weapon-Systems).

If you learn something the next agent needs, add it to these files in the same pull request, and keep the to-do list current.

## The owner's rules

- **Models:** a Sonnet model for bug fixes, scoped features and running tests. A Haiku model (as a subagent) for repository searches, file reading and background summaries.
- **Bakes:** run texture bakes on the owner's PC with its GPU ("use my gpu for bakes"), not on a CPU elsewhere.
- **Merging:** work on a branch and open a pull request. Show the owner the result, and merge only on their OK.
- **Workshop uploads:** each one needs the owner's own yes, naming the mod and version.
- **In-game tests:** they take over the owner's screen, so ask first. The exception is the testkit suite, which runs without asking.
- **Judge looks in Arma**, not only in renders. Previews have misled before.
- **No test pictures or videos** unless asked for; report the result.
- **Tools:** turn repeated steps into scripts ("save processes as a tool"). Check for an existing tool first, including public Arma and Blender ones. A script any mod could use goes in Hannibal's `tools/`, not here. Don't copy those tools into this repository.

## Where things are

| Folder | What |
|---|---|
| `addons/armor` | Vests, helmets, Recon Cloak, dress uniforms (`dress/`). **This folder alone is the Armor Workshop mod**; all other addons are the Aux mod |
| `addons/compats` | Optional links to other mods (`hannibal`, `cwp`, `ordnance`, `helmetfx`, `tcp_hud`) |
| `addons/functions`, `main`, `mainmenu`, `traitselector` | Scripts and modules, core config, main menu, trait selector |
| `addons/units`, `phaelia`, `weapons`, `vehicles`, `objects`, `medical` | Content |
| `tests/`, `.hemtt/arma-test.json` | testkit suite and the Workshop mods it loads |
| `tools/` | Scripts for this mod only |

**Moved to Hannibal Weapon Systems** (a separate, private repository; class names start `HWS_`): mortars, drop pod, drop bay, AUG A7, HVAP-1 and the FV-37 Jackdaw (VT37X). Work on those there, never here.

## Hard rules in the code

- **Hannibal stays optional.** Anything naming an `HWS_` class goes in `addons/compats/hannibal` (`skipWhenMissingDependencies`) and nowhere else.
- **Armor must not need Aux:** keep `STB73_Main` out of `requiredAddons` in `addons/armor`. Aux needs Armor.
- `addons/armor/dress/roster_website.hpp` holds members' names. It is ignored by git; `git add -f` on the folder would pick it up, so unstage it.
- `.gitignore` excludes `*.p3d` and `pngs`: add new ones with `git add -f`.

## Build, check, test, publish

Get the shared tools once, beside this folder, as [tools/README.md](tools/README.md) says. Then:

| Job | Command |
|---|---|
| Before every push | `python3 ../Hannibal-Weapon-Systems/tools/hws.py check --base origin/master` |
| Build | `hemtt check`, `hemtt build`; `hemtt launch` opens the test mission |
| Tests without Arma | `python3 ../Hannibal-Weapon-Systems/tools/hws.py test` |
| Tests in Arma (owner's PC) | `python ../Hannibal-Weapon-Systems/tools/arma-test/build.py stb1`, then `python ../Hannibal-Weapon-Systems/tools/hws.py test --stage "In game" --set build=stb1` |
| Publish to the Workshop | `python tools/publish.py [armor\|aux] [--dry-run]`, see [decisions.md](docs/handover/decisions.md#publishing) |

There is no CI in this repository. The version is in `addons/main/script_version.hpp`, changes go under "Unreleased" in `CHANGELOG.md`, and uploads are recorded in `.hemtt/published.json`.

One Arma test runs at a time on the owner's PC, shared with the owner's other mods: always go through the test queue (tools/testkit and tools/arma-test in the shared tools), never start a second runner.
