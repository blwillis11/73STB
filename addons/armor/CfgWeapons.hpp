class CfgWeapons
{
    class VestItem;
    class TCP_V_M43A_BaseSec_3_Black;
    class TCP_V_M43D_Light_Black;
    class ItemCore;
    class UniformItem;

    class DetectorCore;
    class MineDetector: DetectorCore
    {
        class ItemInfo
        {
            mass=0;
        };
    };

    class TCP_V_M43A_Light_Base;
    class TCP_V_M43D_Light_Base: TCP_V_M43A_Light_Base
    {
        class ItemInfo;
    };
    class STB73_M43D_Base: TCP_V_M43D_Light_Base {
        class ItemInfo: ItemInfo
        {
           VEST_HITPOINT_INFO
           containerClass="STB73_vest_supply";
           mass=VEST_MASS;
           vestType="Rebreather";
        };
    };

    #include "data\vest\m43DBase.hpp"

    
    NEW_VEST_43A(Black,Standard,Aviator)
    VEST_M43D_CAMOS(Standard)
    VEST_M43D_CAMOS(Company)
    VEST_M43D_CAMOS(Atlas)
    VEST_M43D_CAMOS(Hades)


    TCP_WEP_CLASS_DEF

    WEP_UNI_CLASS(Black)
    WEP_UNI_CLASS(Green)
    WEP_UNI_CLASS(Gray)
    WEP_UNI_CLASS(Olive) 
    WEP_UNI_CLASS(Tan)
    WEP_UNI_CLASS(White)
    WEP_UNI_CLASS(Arid)
    WEP_UNI_CLASS(Arctic)
    WEP_UNI_CLASS(Urban)
    WEP_UNI_CLASS(Woodland)

    WEP_TSHIRT_CLASS(Instructor)
    WEP_TSHIRT_CLASS(SrLeader)
    WEP_TSHIRT_CLASS(Cadre)    

    class TCP_H_Helmet_ECH55D_Base;
    class TCP_H_Helmet_ECH55D_Black_Black: TCP_H_Helmet_ECH55D_Base
    {
        class ItemInfo;
    };
    class TCP_H_Helmet_ECH55D_Black_Black_DP;
    class HeadgearItem;

    class STB73_Helmet_ECH55D_Base: TCP_H_Helmet_ECH55D_Black_Black
	{
        scope=1;
        class ItemInfo:ItemInfo
        {
            class HitpointsProtectionInfo
            {
                class Face
                {
                    hitpointName="HitFace";
                    armor=LVL3_ARMOR;
                    passThrough=LVL3_PASS;
                };
                class Head
                {
                    hitpointName="HitHead";
                    armor=LVL4_ARMOR;
                    passThrough=LVL4_PASS;
                };
            };
        };
	};
    class STB73_Helmet_ECH55D_DP_Base: TCP_H_Helmet_ECH55D_Black_Black_DP
	{
	};

    ECH55D_HELMET_VISORS(Company)
    ECH55D_HELMET_VISORS(Standard)
    ECH55D_HELMET_VISORS(Atlas)
    ECH55D_HELMET_VISORS(Hades)

    ECH55D_CUS_HELMET_CAMOS(Dove,Blue)
    ECH55D_CUS_HELMET_CAMOS(Mendez,Gold)
    ECH55D_CUS_HELMET_CAMOS(Ninja,Silver)
    ECH55D_CUS_HELMET_CAMOS(Price,Black)
    ECH55D_CUS_HELMET_CAMOS(Smith,Black)
    ECH55D_CUS_HELMET_CAMOS(Stauss,Gold)
    ECH55D_CUS_HELMET_CAMOS(Winters,Gold)
    //ECH55D_CUS_HELMET_CAMOS(Mitchel,Red)
    ECH55D_CUS_HELMET_CAMOS(Salmon,Black)
    ECH55D_CUS_HELMET_CAMOS(Ridge,Red)
    ECH55D_CUS_HELMET_CAMOS(Kraine,Gold)
    //ECH55D_CUS_HELMET_CAMOS(Baron,Gold)
    ECH55D_CUS_HELMET_CAMOS(Ramirez,Red)
    
    class OPTRE_FC_CH255_Helmet;
    class OPTRE_FC_VX19_Helmet: OPTRE_FC_CH255_Helmet
    {
        class ItemInfo;
    };
    class STB73_VX19_Helmet_Base: OPTRE_FC_VX19_Helmet
    {
        scope=2;
        scopeArsenal=2;
        author=AUTHOR;
        displayName="[73] VX19 Flight Helmet [Aviator]";
        ace_hearing_protection = 0.80;
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\73_VX19_aviator_co.paa",
            "optre_fc_units\marines\data\h3_pilothelmet_visor_co.paa",
            "optre_unsc_units\army\data\ghillie_woodland_co.paa",
            "optre_unsc_units\army\data\soft_packs_co.paa"
        };
        class XtdGearInfo
        {
            Model="STB73_ACE_VX19_Helmet";
            Roles="Aviator";
        };
        class ItemInfo:ItemInfo
        {
            class HitpointsProtectionInfo
            {
                class Face
                {
                    hitpointName="HitFace";
                    armor=LVL3_ARMOR;
                    passThrough=LVL3_PASS;
                };
                class Head
                {
                    hitpointName="HitHead";
                    armor=LVL4_ARMOR;
                    passThrough=LVL4_PASS;
                };
            };
        };
    };
    class STB73_VX19_Helmet_Senior: STB73_VX19_Helmet_Base
    {
        scope=2;
        scopeArsenal=2;
        author=AUTHOR;
        displayName="[73] VX19 Flight Helmet [Sr Aviator]";
        ace_hearing_protection = 0.80;
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\73_VX19_senioraviator_co.paa",
            "optre_fc_units\marines\data\h3_pilothelmet_visor_co.paa",
            "optre_unsc_units\army\data\ghillie_woodland_co.paa",
            "optre_unsc_units\army\data\soft_packs_co.paa"
        };
        class XtdGearInfo
        {
            Model="STB73_ACE_VX19_Helmet";
            Roles="Sr Aviator";
        };
    };

    class OPTRE_UNSC_CH252D_Helmet_Base;
    class OPTRE_UNSC_Recon_Helmet: OPTRE_UNSC_CH252D_Helmet_Base
    {
        class ItemInfo;
    };

    class STB73_Recon_Helmet_Base: OPTRE_UNSC_Recon_Helmet
    {
        scope=1;
        scopeArsenal=1;
        author=AUTHOR;
        displayName="[73] Recon Helmet [Standard]";
        ace_hearing_protection = 0.80;
        TCP_visrClasses[] = {"TCP_H_Helmet_ECH43A_Gray_Black","TCP_H_Helmet_ECH43A_Gray_Black_DP"};
        TCP_visrRscTitlesClass = "RscTCPVisrAirAssault";
        class ItemInfo:ItemInfo
        {
            class HitpointsProtectionInfo
            {
                class Face
                {
                    hitpointName="HitFace";
                    armor=LVL3_ARMOR;
                    passThrough=LVL3_PASS;
                };
                class Head
                {
                    hitpointName="HitHead";
                    armor=LVL4_ARMOR;
                    passThrough=LVL4_PASS;
                };
            };
        };
    };
    class STB73_Recon_Helmet_Grayson: STB73_Recon_Helmet_Base
    {
        scope=2;
        scopeArsenal=2;
        author=AUTHOR;
        displayName="[73] Recon Helmet [Grayson]";
        ace_hearing_protection = 0.80;
        hiddenSelectionsTextures[] = {
            "z\73STB\addons\armor\data\helmets\custom\Grayson\ReconHelmet_CO.paa",
            "z\73STB\addons\armor\data\helmets\custom\Grayson\ReconVisor_CO.paa",
            "optre_unsc_units\army\data\ghillie_woodland_co.paa",
            "optre_unsc_units\army\data\soft_packs_co.paa"
        };
        class ItemInfo:ItemInfo
        {
            class HitpointsProtectionInfo
            {
                class Face
                {
                    hitpointName="HitFace";
                    armor=LVL3_ARMOR;
                    passThrough=LVL3_PASS;
                };
                class Head
                {
                    hitpointName="HitHead";
                    armor=LVL4_ARMOR;
                    passThrough=LVL4_PASS;
                };
            };
        };
    };

    class TCP_H_Beret_UNSC_Circle_Black;
    class STB73_beret: TCP_H_Beret_UNSC_Circle_Black
    {
        displayName = "[73] STB Beret";
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\Trident\73_beret.paa"
        };
    };
    class H_Beret_Colonel;
    class STB73_aviation_beret: H_Beret_Colonel
    {
        displayName = "[73] VC-713 Beret";
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\vc713Beret_co.paa"
        };
    };

    class TCP_H_UtilityCover_Black;
    class STB73_H_utility_cover_arid: TCP_H_UtilityCover_Black
    {
        displayName = "[73] Utility Cover";
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\utilityCover\arid\h_utilityCover_CO.paa"
        };
    };
    class STB73_H_utility_cover_arctic: TCP_H_UtilityCover_Black
    {
        displayName = "[73] Utility Cover";
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\utilityCover\arctic\h_utilityCover_CO.paa"
        };
    };
    class STB73_H_utility_cover_urban: TCP_H_UtilityCover_Black
    {
        displayName = "[73] Utility Cover";
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\utilityCover\urban\h_utilityCover_CO.paa"
        };
    };
    class STB73_H_utility_cover_woodland: TCP_H_UtilityCover_Black
    {
        displayName = "[73] Utility Cover";
        hiddenSelectionsTextures[]=
        {
            "z\73STB\addons\armor\data\helmets\utilityCover\woodland\h_utilityCover_CO.paa"
        };
    };

    class Binocular;
    class NVGoggles: Binocular
    {
        class ItemInfo;
    };
    class OPTRE_NVG : NVGoggles
    {
        hoa_sling_slingWithHelmet = 0;
        model="";
    };
    class OPTRE_NVGT_C : NVGoggles
    {
        hoa_sling_slingWithHelmet = 0;
        model="";
    };

    class STB73_NeckSeal : NVGoggles
    {
        displayName = "Neck Vacseal (Black)";
        model = "\TCP\Characters\BLUFOR\UNSC\Marines\Facewear\Neck_Vacseal\g_Neck_Vacseal.p3d";
        hiddenSelectionsTextures[] = {"\TCP\Characters\BLUFOR\UNSC\Marines\Facewear\Neck_Vacseal\data\camo\Black\g_Neck_Vacseal_CO.paa"};
        picture = "\TCP\Characters\BLUFOR\UNSC\Marines\Facewear\Neck_Vacseal\data\ui\Black\icon_facewear_Neck_Vacseal_CA.paa";
        hiddenSelections[] = {"camo"};
        visionMode[] = {"Normal","NVG","TI"};
        class ItemInfo: ItemInfo
        {
            modelOff = "\TCP\Characters\BLUFOR\UNSC\Marines\Facewear\Neck_Vacseal\g_Neck_Vacseal.p3d";
            uniformModel = "\TCP\Characters\BLUFOR\UNSC\Marines\Facewear\Neck_Vacseal\g_Neck_Vacseal.p3d";
        };
        CBRN_protectionLevel = "4";
        hoa_sling_hideWhenSlung = 1; // 0-Nothing 1-Hide item when slung
        hoa_sling_slingWithHelmet = 0;
    };

    class UavTerminal_base;
    class InventoryUavTerminalItem_Base_F;
	class TCP_TACPAD: UavTerminal_base
	{
		author="$STR_TCP_Data_Author";
		dlc="TCP";
		scope=2;
		class Library
		{
			artist="Hawkinism & tScar";
			libTextDesc="$STR_TCP_Weapons_Equipment_TACPAD_TACPAD_description";
		};
		displayName="$STR_TCP_Weapons_Equipment_TACPAD_displayName";
		descriptionShort="$STR_TCP_Weapons_Equipment_TACPAD_descriptionShort";
		picture="\TCP\Weapons\Equipment\TACPAD\data\ui\icon_TACPAD_CA.paa";
		model="\TCP\Weapons\Equipment\TACPAD\tacpad.p3d";
        ctab_devicetype=3;
        simulation="ItemGPS";
        class ItemInfo: InventoryUavTerminalItem_Base_F
		{
			side=1;
            mass=20;
			createConnectionRadius=5;
		};
	};

    // Age of Reclamation and Naval Special Weapons leave an empty "class ItemInfo;" here. Arma reads it as a weapon
    // and shows a "No entry" box at the main menu. ItemCore has every value Arma looks for. Keep this last, so no
    // item above can inherit from it.
    class ItemInfo: ItemCore
    {
        scope=1;
    };
};
