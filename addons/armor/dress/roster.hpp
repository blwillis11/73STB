// Who wears which ribbons on the dress uniform. A change needs a mod update.
// The website's awards are in roster_website.hpp, which tools/update_dress_roster.py makes on your PC (not in git, it has names).
// Entries here are for exceptions and win over it.
//
// Copy the example, give the class any unique name and fill in:
//   name     initial and last name, as in the player's TCP rank settings (upper or lower case does not matter)
//   uid      optional, the player's Steam64 ID. If it is set only this account gets the entry, whatever name is set
//   awards   class names from awards.hpp, in any order. They are sorted by the list there
//   times    optional, how often each award was given, in the same order as awards. Repeats show as stars on the ribbon
//   badge    optional, 0 hides the silver branch pin. Everyone else wears it
//
// This repository is public, so everything written here can be read by anyone.
class Roster {
    /*
    class Example {
        name = "B. SMITH";
        uid = "";
        awards[] = {"Bronze_Star", "Community_Service_Achievement_Ribbon"};
        times[] = {1, 3};
        badge = 0;
    };
    */

    #include "roster_website.hpp"
};
