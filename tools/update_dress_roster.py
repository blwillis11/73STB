"""Fill the dress uniform's award list from the 73rd's website.

Run it from the mod folder before building:  python tools/update_dress_roster.py

It reads the public roster (no sign-in) with the address and public key in the website's config.js and writes
addons/armor/dress/roster_website.hpp. Entries made by hand in addons/armor/dress/roster.hpp are never touched and come first.
"""
import argparse
import json
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

MOD = Path(__file__).resolve().parent.parent
DRESS = MOD / "addons" / "armor" / "dress"
OLD_DRESS = MOD / "addons" / "dress"  # where the dress uniforms were until December 2026
PAGE = 500


def website_settings(path):
    text = path.read_text(encoding="utf-8")
    url = re.search(r'SUPABASE_URL:\s*"([^"]+)"', text)
    key = re.search(r'SUPABASE_ANON_KEY:\s*"([^"]+)"', text)
    if not url or not key:
        sys.exit(f"No website address and public key in {path}")
    return url.group(1).rstrip("/"), key.group(1)


def fetch_members(url, key):
    """Everyone still in the unit, with their awards."""
    members = []
    while True:
        query = urllib.parse.urlencode({
            "select": "id,name,status,awards(name,times_awarded)",
            "status": "not.in.(Discharged,Retired)",
            "order": "id",
            "limit": PAGE,
            "offset": len(members),
        })
        request = urllib.request.Request(f"{url}/rest/v1/members?{query}", headers={"apikey": key})
        with urllib.request.urlopen(request, timeout=30) as response:
            page = json.load(response)
        members += page
        if len(page) < PAGE:
            return members


def award_classes():
    """Award name on the website -> class name in awards.hpp, highest first."""
    text = (DRESS / "awards.hpp").read_text(encoding="utf-8")
    return {name.lower(): cls for cls, name in re.findall(r'class (\w+) \{\s*displayName = "([^"]+)"', text)}


def split_name(name):
    """Initial and last name, the same way fn_dressUpdate.sqf splits them: "B. Smith" -> ("B", "SMITH")"""
    words = [w for w in re.split(r"[ .]+", name.replace('"', "").upper()) if w]
    if not words:
        return "", ""
    return (words[0][0] if len(words) > 1 else ""), words[-1]


def build(members, classes):
    """The file's text, and warnings for staff."""
    warnings = []
    by_name, by_last = {}, {}
    for member in members:
        initial, last = split_name(member["name"])
        by_name.setdefault((last, initial), []).append(member)
        by_last.setdefault(last, []).append(member)

    entries = []
    for last, initial in sorted(by_name):
        people = by_name[last, initial]
        held = [m for m in people if m["awards"]]
        if not last or not held:
            continue
        # Someone else has this last name too: the game then needs the initial as well
        shared = len(by_last[last]) > 1
        if len(people) > 1 or (shared and not initial):
            who = ", ".join(sorted(m["name"] for m in (people if len(people) > 1 else by_last[last])))
            warnings.append(f"Skipped {', '.join(sorted(m['name'] for m in held))}: cannot tell {who} apart. "
                            "Add them to roster.hpp by hand, with their Steam64 ID.")
            continue
        name = f"{initial}. {last}" if initial else last
        if shared:
            warnings.append(f"{held[0]['name']} shares a last name, their TCP name needs the initial: {name}")
        # The same award can be on file more than once, and each entry has its own count
        names, times = set(), {}
        for award in held[0]["awards"]:
            names.add(award["name"])
            times[award["name"].lower()] = times.get(award["name"].lower(), 0) + (award.get("times_awarded") or 1)
        for missing in sorted(n for n in names if n.lower() not in classes):
            warnings.append(f"{held[0]['name']}: \"{missing}\" is not in awards.hpp, its ribbon will not show.")
        worn = {n.lower() for n in names}
        awards = [cls for award, cls in classes.items() if award in worn]
        counts = [times[award] for award in classes if award in worn]
        if awards:
            listed = ", ".join(f'"{a}"' for a in awards)
            repeats = f"    times[] = {{{', '.join(map(str, counts))}}};\n" if max(counts) > 1 else ""
            flag = "    shared = 1;\n" if shared else ""
            entries.append(f'class Web_{len(entries) + 1} {{\n    name = "{name}";\n{flag}    awards[] = {{{listed}}};\n{repeats}}};\n')

    head = "// Made by tools/update_dress_roster.py from the website. Do not edit, the next run replaces it.\n"
    return head + "".join(entries), len(entries), warnings


def remove_old_list():
    """The list is not in git, so pulling the move left it behind, and the build trips over a folder with nothing else in it"""
    old = OLD_DRESS / "roster_website.hpp"
    if old.is_file():
        old.unlink()
    if OLD_DRESS.is_dir() and not any(OLD_DRESS.iterdir()):
        OLD_DRESS.rmdir()


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--config", type=Path, help="the website's config.js")
    args = parser.parse_args()

    config = args.config
    if not config:
        # The website folder sits next to the folder the mod is in
        config = next((p / "STB73Website" / "config.js" for p in MOD.parents if (p / "STB73Website" / "config.js").is_file()), None)
        if not config:
            sys.exit("Website folder not found. Give its settings file with --config path\\to\\STB73Website\\config.js")

    try:
        members = fetch_members(*website_settings(config))
    except (OSError, ValueError) as error:
        sys.exit(f"Could not read the website, the list is unchanged: {error}")
    if not members:
        sys.exit("The website returned no members, the list is unchanged.")

    text, count, warnings = build(members, award_classes())
    (DRESS / "roster_website.hpp").write_text(text, encoding="utf-8", newline="\n")
    print(f"{count} people with ribbons written to addons/armor/dress/roster_website.hpp")
    remove_old_list()
    for warning in warnings:
        print("  !", warning)


if __name__ == "__main__":
    main()
