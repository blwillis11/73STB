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
            "STB73_dress_navy_white",
            "STB73_dress_navy_blue",
            "STB73_dress_cap",
            "STB73_dress_cap_marines",
            "STB73_dress_cap_navy",
            "STB73_dress_cap_oni",
            "STB73_dress_cap_army",
            "STB73_dress_cap_airforce"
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
            file = "z\73STB\addons\armor\dress\functions";
            class dressInit {
                description = "Dress uniform - event handlers that keep name, rank and ribbons up to date";
                postInit = 1;
            };
            class dressBranch {
                description = "Dress uniform - branch of a unit and its entry in pins.hpp";
            };
            class dressCap {
                description = "Dress uniform - gives a dress cap the emblem of the wearer's branch";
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
    #include "pins.hpp"
    #include "roster.hpp"
};
