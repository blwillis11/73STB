#include "script_component.hpp"

// Drop pod modeled by Yngvar. Needs CBA, and Operation TREBUCHET for the seated pose.
class CfgPatches {
    class STB73_DropPod {
        name = Q(COMPONENT_NAME);
        units[] = {"STB73_DropPod"};
        weapons[] = {};
        requiredVersion = 2.10; // the scripts use commands newer than REQUIRED_VERSION
        requiredAddons[] = {
            "STB73_Main",
            "A3_Static_F",
            "cba_common"
        };
        authors[] = {"Yngvar", "Salmon"};
        author = AUTHOR;
        VERSION_CONFIG;
    };
};

#include "CfgFunctions.hpp"
#include "CfgSounds.hpp"
#include "CfgVehicles.hpp"
