// roster_website.hpp holds member names, so it is not in git. Without it the build uses an empty one,
// and nobody gets ribbons from the website until tools/update_dress_roster.py has been run.
let roster = HEMTT_VFS.join("addons").join("armor").join("dress").join("roster_website.hpp");
if !roster.exists() {
    roster.create_file().write("// Empty, run tools/update_dress_roster.py to fill it\n");
    warn("addons/armor/dress/roster_website.hpp is missing, building without the website's awards");
}
