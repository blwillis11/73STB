#include "script_component.hpp"
#include "script_macros.hpp"

class CfgPatches {
    class STB73_armor {
        name = Q(COMPONENT_NAME);
        units[] = {};
        weapons[] = {
        };
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "TCP_Characters",
            "TCP_Characters_BLUFOR_UNSC_Marines_Headgear_helmet_ECH55D",
            "TCP_Characters_BLUFOR_UNSC_Marines_Vests_M43D",
            // The backpacks changed in data\cfg\BackpackVests.hpp and VehBackpacks.hpp
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Ammo_Bearer_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Assaulter_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Assaulter_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Autorifleman_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Breacher_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Engineer_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Grenadier_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Marksman_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Marksman_3",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Medic_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Medic_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_NCO_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_NCO_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_NCO_3",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Rifleman_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Rifleman_3",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Rifleman_4",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Sapper_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Sniper_2",
            "OPTRE_UNSC_Units_Army",
            "OPTRE_FC_Units_Marines",
            // Load first, see class ItemInfo in CfgWeapons.hpp and class EventHandlers in CfgVehicles.hpp
            "aor_vehicles",
            "aor_elite_armor_optre_compat",
            "aor_elite_armor_halo2A",
            "aor_elite_armor_haloReach",
            "aor_slugmen_armor",
            "NSWep_Armours_Old"
        };
        authors[] = {"Salmon"}; // sub array of authors, considered for the specific addon, can be removed or left empty {}
        author = AUTHOR; // primary author name, either yours or your team's, considered for the whole mod
        VERSION_CONFIG;
    };
};

// configs go here


class CfgFunctions {
    class STB73 {
        tag = "STB73";
        class Armor {
            file = "z\73STB\addons\armor\functions";
            class cloakInit {
                description = "Recon Cloak - swaps its shape in the cases TCP does not see";
                postInit = 1;
            };
        };
    };
};

class TCP_equipmentTypes;
class TCP_uniformDecals;

#include "CfgWeapons.hpp"
#include "CfgVehicles.hpp"
#include "CfgGlasses.hpp"
#include "data\XtdGear.hpp"

class CfgUnitInsignia {
    class STB73_logo_insignia {
        displayName = "73rd STB Insignia";
        author = AUTHOR;
        texture = "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa";
        material = "\A3\Ui_f\data\GUI\Cfg\UnitInsignia\default_insignia.rvmat";
    };
    class STB73_ACO_logo_insignia {
        displayName = "73rd STB ACo Insignia";
        author = AUTHOR;
        texture = "z\73STB\addons\armor\data\insignia\aco_patch_co.paa";
        material = "\A3\Ui_f\data\GUI\Cfg\UnitInsignia\default_insignia.rvmat";
    };
    class STB73_VC713_logo_insignia {
        displayName = "73rd STB VC-713 Insignia";
        author = AUTHOR;
        texture = "z\73STB\addons\armor\data\insignia\vc713_patch_co.paa";
        material = "\A3\Ui_f\data\GUI\Cfg\UnitInsignia\default_insignia.rvmat";
    };
};
