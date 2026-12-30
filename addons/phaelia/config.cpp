#include "script_component.hpp"

class CfgPatches
{
    class 73_COP
    {
        authors[] = {"IS1. A. Grayson","73rd STB S-4"};
        name = "Creed of Phaelia";
        
        units[]=
        {
            "73_COP_Cult_Bomber",
            "73_COP_Cult_Crewman",
            "73_COP_Cult_Platoon_Lead",
            "73_COP_Friar_Lead",
            "73_COP_Cult_SF_MG",
            "73_COP_Prophet_Bodyguard",
            "73_COP_Cult_Grenadier",
            "73_COP_Cult_Company_Lead",
            "73_COP_Prophet_Lead",
            "73_COP_Cult_Sniper",
            "73_COP_Cult_SF_TeamLead",
            "73_COP_Cult_Rifleman",
            "73_COP_Cult_SL",
            "73_COP_Cult_SF_Rifleman",
            "73_COP_Cult_SF_Marksman",
            "73_COP_Cult_Medic",
            "73_COP_Cult_MG",
            "73_COP_Friar_Bodyguard",
            "73_COP_STB73_B_TacShirt_Full_Gloves_Bloused_Kneepads_Woodland",
            "73_COP_O_T_Soldier_F",
            "73_COP_STB73_B_TacShirt_Full_Gloves_Bloused_Kneepads_Black",
            "73_COP_STB73_B_TacShirt_Full_Gloves_Bloused_Kneepads_Arctic",
            "73_COP_STB73_B_TacShirt_Full_Gloves_Bloused_Kneepads_Arid",
            "73_COP_B_CTRG_Soldier_F",
            "73_COP_Cult_Bomber_backpack",
            "73_COP_Cult_Platoon_Lead_backpack",
            "73_COP_Friar_Lead_backpack",
            "73_COP_Cult_SF_MG_backpack",
            "73_COP_Prophet_Bodyguard_backpack",
            "73_COP_Cult_Grenadier_backpack",
            "73_COP_Cult_Company_Lead_backpack",
            "73_COP_Prophet_Lead_backpack",
            "73_COP_Cult_Sniper_backpack",
            "73_COP_Cult_SF_TeamLead_backpack",
            "73_COP_Cult_Rifleman_backpack",
            "73_COP_Cult_SL_backpack",
            "73_COP_Cult_SF_Rifleman_backpack",
            "73_COP_Cult_SF_Marksman_backpack",
            "73_COP_Cult_Medic_backpack",
            "73_COP_Cult_MG_backpack",
            "73_COP_Friar_Bodyguard_backpack",
            "73_COP_Cult_ATGM_APC",
            "73_COP_Cult_Radar",
            "73_COP_Cult_Light_Tank",
            "73_COP_Cult_MK20_APC",
            "73_COP_Cult_Transport",
            "73_COP_Cult_LAAG_Hog",
            "73_COP_Cult_Device_Vehicle",
            "73_COP_Cult_APC_carrier",
            "73_COP_Cult_Bardelas",
            "73_COP_Cult_FSV",
            "73_COP_Cult_Leopard_2",
            "73_COP_Cult_Light_Transport_Helicopter",
            "73_COP_Cult_Medium_Tank",
            "73_COP_Cult_Armed_Boat",
            "73_COP_Cult_IFV",
            "73_COP_Cult_HEMTT_Transport",
            "73_COP_Cult_MLRS",
            "73_COP_Cult_SPG",
            "73_COP_Cult_Offroad_HMG",
            "73_COP_Cult_SPAA",
            "73_COP_Cult_Falcon_Transport",
            "73_COP_Cult_Patriot_System",
            "73_COP_Cult_Medium_Tank_2",
            "73_COP_Cult_VBIED"
        };
        weapons[]=
        {
            "STB73_M6J_TCP_muzzle_flash_127_01_acc_flashlight_TCP_optic_M81ERO_TCP_bipod_handGuard_M6G",
            "STB73_M7_SMG_TCP_optic_M81ERO",
            "STB73_BR55HBM1_CQC_NSWep_BR55M1_FlashHider_NSWep_BR55_Flashlight_TCP_optic_M81ERO",
            "STB73_HMG_M250_TCP_muzzle_snds_523_02_TCP_optic_M81ERO_Blue",
            "NSWep_BR55HBM1GL_TCP_optic_M27RCO",
            "STB73_SRS99AM_Stealth_NSWep_SRS99AM_Suppressor_Cloth_NSWep_ORACLE_N_Optic_E",
            "STB73_BR55HBM1_DMR_NSWep_BR55M1_Suppressor_NSWep_BR55_Flashlight_TCP_optic_M27RCO",
            "STB73_M392_DMR_TCP_muzzle_snds_523_02_TCP_optic_M27RCO",
            "STB73_GMG_M247A1_TCP_optic_M81ERO",
            "73_COP_STB73_U_B_TacShirt_Full_Gloves_Bloused_Kneepads_Woodland",
            "73_COP_U_O_T_Soldier_F",
            "73_COP_STB73_U_B_TacShirt_Full_Gloves_Bloused_Kneepads_Black",
            "73_COP_STB73_U_B_TacShirt_Full_Gloves_Bloused_Kneepads_Arctic",
            "73_COP_STB73_U_B_TacShirt_Full_Gloves_Bloused_Kneepads_Arid",
            "73_COP_U_B_CTRG_Soldier_F"
        };
        
        requiredVersion = "2.20.153701";
        requiredAddons[] =
        {
            "STB73_Main",
            "STB73_armor",
            "TCP_Characters_BLUFOR_UNSC_Army_Uniforms_CBUU",
            "TCP_Characters_BLUFOR_UNSC_Army_Vests_M43A",
            "STB73_Weapons",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Autorifleman_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Autorifleman_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Grenadier_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Marksman_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Medic_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_NCO_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_RTO_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Rifleman_4",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Sapper_1",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_Sniper_2",
            "TCP_Characters_BLUFOR_UNSC_Army_Backpacks_ANPRC171"
        };
    };
};

class CfgFactionClasses
{
    class 73_COP
    {
        displayName = "Creed of Phaelia";
        side = 0;
        flag = "ca\Ca_E\data\flag_opfor_co.paa";
        icon = "ca\Ca_E\data\flag_opfor_co.paa";
        priority = 0;
    };
};
class TCP_uniformDecals;

#include "categories.hpp"
class CfgWeapons
{
    #include "weapons.hpp"
    #include "uniforms.hpp"
    #include "vests.hpp"
};

class CfgVehicles
{
    #include "uniformBases.hpp"
    #include "backpacks.hpp"
    #include "vehicles.hpp"
    #include "units.hpp"
};

class CfgGroups
{
    #include "groups.hpp"
};
