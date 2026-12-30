"""Build the mod once and upload it as our two Workshop mods.

    python tools/publish.py              both mods
    python tools/publish.py armor        only the armor mod (addons/armor)
    python tools/publish.py aux          only the aux mod (every other addon)
    python tools/publish.py --dry-run    build and show what would be uploaded, without uploading

Steam has to be running and logged in as the owner of the Workshop mods. The title, description and pictures on
the Workshop are left alone, only the files and the change note are sent.

Both mods are signed with our own key, 73rd_ODST_Aux, by the signing tool in Arma 3 Tools, so servers keep the same
.bikey for every version. The private key stays next to that tool and is never copied, only the .bikey is uploaded.

--last-build uploads the build you already have, for example when Steam stopped halfway.
"""
import argparse
import datetime
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

MOD = Path(__file__).resolve().parent.parent
MODS = {
    "armor": {"title": "73rd STB Armor Pack v2", "id": 3295946793},
    "aux": {"title": "73rd STB Aux Mod", "id": 3326671387},
}
ARMOR_ADDONS = {"armor"}  # these go in the armor mod, everything else goes in aux
PREFIX = "73STB_"
KEY = "73rd_ODST_Aux"  # its .biprivatekey and .bikey are in the DSSignFile folder of Arma 3 Tools
LOGOS = ("logo_73stb_ca.paa", "logo_73stb_small_ca.paa")  # the pictures mod.cpp names, they go in both mods

RELEASE = MOD / ".hemttout" / "release"
STAGE = MOD / ".hemttout" / "publish"
LAST_BUILD = MOD / ".hemttout" / "last_publish_build.txt"  # version of the build that --last-build uploads
UPLOADS = MOD / ".hemtt" / "published.json"  # the mods uploaded with each version. In git, so every copy of the mod knows
VERSION_FILE = MOD / "addons" / "main" / "script_version.hpp"
CHANGELOG = MOD / "CHANGELOG.md"

PROJECT_TOML = """name = "{title}"
author = "73rd S-4 Team"
prefix = "73STB"

[version]
major = {major}
minor = {minor}
patch = {patch}
git_hash = 0

# The finished PBOs, their signatures, the key, and the mod's name and logo
[files]
include = ["addons/*", "keys/*", "*.md", "mod.cpp", {logos}]

[hemtt.publish]
changelog = "NOTES.txt"
"""


def mod_cpp(title):
    """The root mod.cpp, which has our logo, under this Workshop mod's own name"""
    text = (MOD / "mod.cpp").read_text(encoding="utf-8")
    return re.sub(r'^(name|tooltip|tooltipOwned) = ".*";', lambda m: f'{m.group(1)} = "{title}";', text, flags=re.M)


def hemtt():
    """The hemtt.exe in the mod folder, or the installed one if that is too old to upload"""
    local = MOD / "hemtt.exe"
    found = [str(local) if os.name == "nt" and local.is_file() else None, shutil.which("hemtt")]
    for exe in filter(None, found):
        if subprocess.run([exe, "publish", "--help"], capture_output=True).returncode == 0:
            return exe
    sys.exit("No HEMTT that can upload was found. Install HEMTT 1.24 or newer: winget install BrettMayson.HEMTT")


def signing_folder():
    """The DSSignFile folder of Arma 3 Tools, or None if it is not on this computer"""
    try:
        import winreg
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, r"Software\Bohemia Interactive\arma 3 tools") as key:
            folder = Path(winreg.QueryValueEx(key, "path")[0]) / "DSSignFile"
    except (ImportError, OSError):
        return None
    needed = ("DSSignFile.exe", f"{KEY}.biprivatekey", f"{KEY}.bikey")
    return folder if all((folder / name).is_file() for name in needed) else None


def git(*args):
    result = subprocess.run(["git", *args], cwd=MOD, capture_output=True, text=True, encoding="utf-8")
    return result.stdout.strip() if result.returncode == 0 else ""


def uploads():
    return json.loads(UPLOADS.read_text(encoding="utf-8")) if UPLOADS.is_file() else {}


def record_upload(version, mod):
    done = uploads()
    done[show(version)] = sorted({*done.get(show(version), []), mod})
    UPLOADS.write_text(json.dumps(done, indent=4) + "\n", encoding="utf-8")


def edit(path, change):
    """Change a text file and keep its line endings"""
    newline = "\r\n" if b"\r\n" in path.read_bytes() else "\n"
    text = change(path.read_text(encoding="utf-8"))
    path.write_text(text, encoding="utf-8", newline=newline)


def current_version():
    text = VERSION_FILE.read_text(encoding="utf-8")
    return tuple(int(re.search(rf"#define {part} (\d+)", text).group(1)) for part in ("MAJOR", "MINOR", "PATCHLVL"))


def show(version):
    return ".".join(map(str, version))


def changelog_section(name):
    """The text under a "## [name]" heading"""
    match = re.search(rf"^## \[{re.escape(name)}\].*?\n(.*?)(?=^## \[|\Z)", CHANGELOG.read_text(encoding="utf-8"), re.M | re.S)
    return match.group(1).strip() if match else ""


def next_version(version, unreleased):
    major, minor, patch = version
    return (major, minor + 1, 0) if "### Added" in unreleased else (major, minor, patch + 1)


def ask(question):
    try:
        return input(question).strip()
    except EOFError:
        sys.exit("\nNo answer, nothing was uploaded.")


def pick_version(wanted, dry_run):
    current, unreleased = current_version(), changelog_section("Unreleased")
    used = uploads().get(show(current))
    if wanted is None:
        if dry_run or not (unreleased or used):
            return current
        suggested = show(next_version(current, unreleased))
        wanted = ask(f"Version is {show(current)}. New version [{suggested}]: ") or suggested
    if not re.fullmatch(r"\d+\.\d+\.\d+", wanted):
        sys.exit(f'"{wanted}" is not a version, write it like 1.5.0')
    version = tuple(map(int, wanted.split(".")))
    if version < current:
        sys.exit(f"{wanted} is older than the current version, {show(current)}.")
    return version


def save_version(version):
    """Write the version to the mod, and give the changelog's Unreleased notes that version"""
    if version == current_version():
        return
    for part, number in zip(("MAJOR", "MINOR", "PATCHLVL"), version):
        edit(VERSION_FILE, lambda text: re.sub(rf"(#define {part} )\d+", rf"\g<1>{number}", text))
    if changelog_section("Unreleased"):
        heading = f"## [Unreleased]\n\n## [{show(version)}] - {datetime.date.today().isoformat()}"
        edit(CHANGELOG, lambda text: text.replace("## [Unreleased]", heading, 1))
    print(f"Version set to {show(version)} in script_version.hpp and CHANGELOG.md.")


def build(exe, version, signer, dry_run, no_bin):
    LAST_BUILD.unlink(missing_ok=True)
    command = [exe, "release", "--no-archive", "--no-sign"] + (["--no-bin"] if no_bin else [])
    if subprocess.run(command, cwd=MOD).returncode:
        sys.exit("The build failed, nothing was uploaded.")
    if STAGE.is_dir():
        shutil.rmtree(STAGE)
    expected = {p.name.lower() for p in (MOD / "addons").iterdir() if p.is_dir()}
    built = {p.name[len(PREFIX):-4].lower() for p in (RELEASE / "addons").glob("*.pbo")}
    if expected != built:
        sys.exit(f"The build does not match the addons folder: {', '.join(sorted(expected ^ built))}. Nothing was uploaded.")
    if signer:
        sign(exe, signer)
    for mod in MODS:
        stage(mod, version)
    # A dry run may lack the newest ribbons or binarized models, so --last-build does not upload one
    if not dry_run:
        LAST_BUILD.write_text(show(version))


def sign(exe, signer):
    """Sign the finished PBOs with our key, and check every signature against the .bikey that is uploaded"""
    keys = RELEASE / "keys"
    keys.mkdir(exist_ok=True)
    bikey = Path(shutil.copy2(signer / f"{KEY}.bikey", keys))
    for pbo in sorted((RELEASE / "addons").glob("*.pbo")):
        subprocess.run([str(signer / "DSSignFile.exe"), str(signer / f"{KEY}.biprivatekey"), str(pbo)], cwd=pbo.parent)
        check = subprocess.run([exe, "utils", "verify", str(pbo), str(bikey)], capture_output=True, text=True,
                               encoding="utf-8", errors="replace")
        if check.returncode or "Verified!" not in check.stdout:
            sys.exit(f"{pbo.name} is not signed correctly with {KEY}. Nothing was uploaded.\n{check.stdout}{check.stderr}")
    print(f"Signed with {KEY} and checked.")


def link(source, target):
    """The armor PBO is over 1 GB, so share it with the build instead of copying it"""
    target.parent.mkdir(parents=True, exist_ok=True)
    try:
        os.link(source, target)
    except OSError:
        shutil.copy2(source, target)


def stage(mod, version):
    """Make a small HEMTT project that holds only this mod's finished files, for hemtt publish to upload"""
    folder, info = STAGE / mod, MODS[mod]
    for file in (RELEASE / "addons").iterdir():
        addon = file.name[len(PREFIX):].split(".pbo")[0].lower()
        if (addon in ARMOR_ADDONS) == (mod == "armor"):
            link(file, folder / "addons" / file.name)
    for key in (RELEASE / "keys").glob("*.bikey"):
        link(key, folder / "keys" / key.name)
    for name in ("LICENSE", "CREDITS.md", *LOGOS):
        shutil.copy2(MOD / name, folder / name)
    # Without mod.cpp the arsenal shows a puzzle piece instead of our logo
    (folder / "mod.cpp").write_text(mod_cpp(info["title"]), encoding="utf-8")
    (folder / ".hemtt").mkdir()
    major, minor, patch = version
    (folder / ".hemtt" / "project.toml").write_text(
        PROJECT_TOML.format(title=info["title"], major=major, minor=minor, patch=patch,
                            logos=", ".join(f'"{name}"' for name in LOGOS)), encoding="utf-8")
    (folder / "meta.cpp").write_text(f"protocol = 1;\npublishedid = {info['id']};\n", encoding="utf-8")


def upload(exe, mod, version, note, dry_run):
    folder = STAGE / mod
    (folder / "NOTES.txt").write_text(f"# Changelog\n\n## [{show(version)}]\n\n{note}\n", encoding="utf-8")
    # The files are already signed
    command = [exe, "publish", "--no-sign", "--no-archive", "--no-bin", "--dry-run" if dry_run else "--yes"]
    return subprocess.run(command, cwd=folder).returncode == 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("mod", nargs="?", choices=[*MODS, "both"], default="both")
    parser.add_argument("--version", help="version to publish, such as 1.5.0 (asked if left out)")
    parser.add_argument("--note", help="change note for the Workshop, instead of the notes in CHANGELOG.md")
    parser.add_argument("--last-build", action="store_true", help="upload the last build again without building")
    parser.add_argument("--skip-roster", action="store_true", help="keep the ribbons list as it is, do not read the website")
    parser.add_argument("--no-bin", action="store_true", help="skip binarizing, for a quick --dry-run only")
    parser.add_argument("--dry-run", action="store_true", help="build and show what would be uploaded, without uploading")
    args = parser.parse_args()
    if args.no_bin and not args.dry_run:
        parser.error("--no-bin only works with --dry-run")
    if args.last_build and args.version:
        parser.error("--last-build uploads the version it was built with, leave out --version")

    exe = hemtt()
    signer = signing_folder()
    if not signer:
        message = f"The {KEY} key or DSSignFile.exe was not found in Arma 3 Tools."
        if not args.dry_run:
            sys.exit(f"{message} Nothing was uploaded.")
        print(f"Note: {message} This dry run is not signed.")
    mods = list(MODS) if args.mod == "both" else [args.mod]
    branch = git("branch", "--show-current") or "unknown"
    print(f"Branch: {branch}, last commit: {git('log', '-1', '--format=%h %s')}")
    if branch != "master":
        print("Note: this is not the master branch.")
    if git("status", "--porcelain"):
        print("Note: this folder has changes that are not committed. They will be in the upload.")

    if args.last_build:
        if not LAST_BUILD.is_file():
            sys.exit("There is no last build to upload (a dry run does not count). Run without --last-build.")
        version = tuple(map(int, LAST_BUILD.read_text().split(".")))
    else:
        version = pick_version(args.version, args.dry_run)
    note = args.note or changelog_section(show(version)) or changelog_section("Unreleased") or f"Version {show(version)}"

    if not args.dry_run:
        print(f"\nThis uploads version {show(version)} to:")
        for mod in mods:
            print(f"  {MODS[mod]['title']}  https://steamcommunity.com/sharedfiles/filedetails/?id={MODS[mod]['id']}")
        print(f"\nChange note:\n{note}\n")
        if ask("Build and upload? [y/N] ").lower() not in ("y", "yes"):
            sys.exit("Nothing was uploaded.")

    if not args.last_build:
        if not args.dry_run:
            save_version(version)
            if not args.skip_roster and subprocess.run([sys.executable, str(MOD / "tools" / "update_dress_roster.py")]).returncode:
                sys.exit("The ribbons list could not be updated. Fix that, or add --skip-roster to keep the list you have.")
        build(exe, version, signer, args.dry_run, args.no_bin)

    for mod in mods:
        print(f"\n=== {MODS[mod]['title']} ===", flush=True)
        if not upload(exe, mod, version, note, args.dry_run):
            rest = "both" if mods[mods.index(mod):] == list(MODS) else mod
            sys.exit(f"\n{MODS[mod]['title']} was not uploaded. Try again with: python tools/publish.py {rest} --last-build")
        if not args.dry_run:
            record_upload(version, mod)
    print("\nDry run done, nothing was uploaded." if args.dry_run else "\nDone. Commit script_version.hpp, CHANGELOG.md and .hemtt/published.json.")


if __name__ == "__main__":
    main()
