#include "script_component.hpp"

class CfgPatches {
    class STB73_Vehicles {
        name = Q(COMPONENT_NAME);
		units[] = 
        {
            "STB73_M494_Oryx",
            "STB73_M494_Oryx_AIE",
            "STB73_M411_APC",
            "STB73_M412_IFV",
            "STB73_M413_MGS",
            "STB73_SDV_ODST", 
            "STB73_Boat_Transport",
            "STB73_HDV134_Resupply",
            "STB73_HDV134_TT",
            "STB73_HDV134_TT_C",
            "STB73_M12",
            "STB73_M12_LRV",
            "STB73_M12G1_LRV",
            "STB73_M813_TT",
            "STB73_M274_ATV",
            "STB73_OQ40_Minibee",
            "STB73_AV14_Hornet_CAS",
            "STB73_AV14_Hornet_CAP",
            "STB73_D77H_SOCOM_Pelican",
            "STB73_UNSC_falcon_S",
            "STB73_UNSC_falcon",
            "STB73_UNSC_MH_144_Falcon",
            "STB73_UNSC_MH_144S_Falcon",
            "STB73_AV22_Sparrowhawk",
            "STB73_AV22A_Sparrowhawk",
            "STB73_AV22B_Sparrowhawk",
            "STB73_AV22C_Sparrowhawk",
            "STB73_AV18_Dragonfly",
            "STB73_F29_Nandao_VTOL",
            "STB73_VT37X",
            "STB73_VT37X_CAS",
            "STB73_VT37X_EW",
            "STB73_VT37X_CAP",
            "STB73_YSS_1000_A_VTOL_Single",
            "STB73_M875",
            "STB73_M808BM_MBT",
            "STB73_M808B2_MBT",
            "STB73_cart",
            "STB73_M22_Hooligan",
            "STB73_M22_Hooligan_AmmoBox",
            "STB73_M23_Gurrier",
            "STB73_M23_Gurrier_AmmoBox"
        }; 
        weapons[] = {
            "STB73_M22_Hooligan_Carry",
            "STB73_M22_Hooligan_Shoulder",
            "STB73_M23_Gurrier_Carry"
        };
        magazines[] = {
            "STB73_5Rnd_60mm_HE",
            "STB73_5Rnd_60mm_Smoke",
            "STB73_5Rnd_60mm_Illum",
            "STB73_1Rnd_60mm_HE",
            "STB73_1Rnd_60mm_Smoke",
            "STB73_1Rnd_60mm_Illum"
        };
        requiredVersion = 2.08; // the mortars' functions need it
        requiredAddons[] = {
            "OPTRE_UNSC_Units_Army",
            "OPTRE_FunctionsLibrary",
			"STB73_Functions",
            // The mortars
            "A3_Static_F_Mortar_01",
            "A3_Weapons_F",
            "A3_Weapons_F_Exp_Launchers_RPG7",
            "A3_Ui_F",
            "A3_Anims_F_Config_Sdr",
            "cba_main",
            "ace_csw",
            "ace_mk6mortar",
            "ace_artillerytables"
        };
        authors[] = {"Salmon"}; // sub array of authors, considered for the specific addon, can be removed or left empty {}
        author = AUTHOR; // primary author name, either yours or your team's, considered for the whole mod
        VERSION_CONFIG;
    };
};
class EventHandlers;
class Mode_SemiAuto;
#include "data\VT37X_ui.hpp"
#include "data\VT37X_moves.hpp"

// configs go here

#include "CfgWeapons.hpp"
#include "CfgVehicles.hpp"
#include "CfgFunctions.hpp"
#include "CfgSounds.hpp"
#include "CfgEventHandlers.hpp"

class ace_csw_groups
{
    #include "data\M22\csw_groups.hpp"
    #include "data\M23\csw_groups.hpp"
};

// Halo look for the artillery computer, only while in the M22 Hooligan
class RscStandardDisplay;
class RscDisplayArtillery: RscStandardDisplay
{
    onLoad = "_this call STB73_fnc_mortarComputerLoad";
};
