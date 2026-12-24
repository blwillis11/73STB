#include "script_component.hpp"

class CfgPatches {
    class STB73_Dress {
        name = Q(COMPONENT_NAME);
        units[] = {};
        weapons[] = {
            "STB73_dress_enlisted",
            "STB73_dress_enlisted_cord",
            "STB73_dress_officer",
            "STB73_dress_officer_cord",
            "STB73_dress_navy",
            "STB73_dress_navy_cord",
            "STB73_dress_navy_white",
            "STB73_dress_navy_white_cord",
            "STB73_dress_navy_blue",
            "STB73_dress_navy_blue_cord",
            "STB73_dress_cap"
        };
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "STB73_Main",
            "STB73_armor"
        };
        authors[] = {"73rd S-4 Team"};
        author = AUTHOR;
        VERSION_CONFIG;
    };
};

class CfgFunctions {
    class STB73 {
        tag = "STB73";
        class Dress {
            file = "z\73STB\addons\dress\functions";
            class dressInit {
                description = "Dress uniform - event handlers that keep name, rank and ribbons up to date";
                postInit = 1;
            };
            class dressUpdate {
                description = "Dress uniform - sets name plate, rank and ribbons on one unit";
            };
        };
    };
};

#include "CfgVehicles.hpp"
#include "CfgWeapons.hpp"
#include "XtdGear.hpp"

class CfgSTB73Dress {
    #include "awards.hpp"
    #include "ranks.hpp"
    #include "roster.hpp"
};
