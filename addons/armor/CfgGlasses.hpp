class cfgGlasses
{
    // Glasses configurations go here
    class None;
	class TCP_G_Balaclava_Base: None
	{
        hoa_sling_hideWhenSlung = 1; // 0-Nothing 1-Hide item when slung
        hoa_sling_slingWithHelmet = 0;
	};

	class TCP_G_Neck_Vacseal_Base;
	class TCP_G_Neck_Vacseal_Black : TCP_G_Neck_Vacseal_Base
	{
		CBRN_protectionLevel = "4";
		hoa_sling_hideWhenSlung = 1; // 0-Nothing 1-Hide item when slung
        hoa_sling_slingWithHelmet = 0;
	};
	class STB73_G_Neck_Vacseal_Black : TCP_G_Neck_Vacseal_Black
	{
		CBRN_protectionLevel = "4";
		hoa_sling_hideWhenSlung = 1; // 0-Nothing 1-Hide item when slung
        hoa_sling_slingWithHelmet = 0;
	};

	// One cloak shape per armor type of the M43/D and M43/A vests, the 73rd's and TCP's. TCP_fnc_equipmentTypeChange
	// swaps the worn cloak to baseEquipment + "_" + type when the vest changes; any other vest gets STB73_ReconCloak,
	// which clears them all. A vest must match one type only, TCP joins the names of all that match.
	// The Army's helmets add _Army to that name, for a hood draped over them. The other hood is draped over the ECH55D.
	// The colors below are the same models with another texture, STB73_ReconCloak itself is olive.
	// To turn the cloak on in all colors, set scope = 2 here. The shapes stay at 1, so they never show in an arsenal.
	class STB73_ReconCloak : None
	{
		author = AUTHOR;
		scope = 0;
		displayName = "[73] Recon Cloak (Olive)";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak.p3d";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_oli_co.paa"};
		identityTypes[] = {
        };
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak);

	class STB73_ReconCloak_Black : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Black)";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_blk_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Black";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Black);

	class STB73_ReconCloak_Sand : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Sand)";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_snd_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Sand";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Sand);

	class STB73_ReconCloak_Arid : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Arid)";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_ard_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Arid";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Arid);

	class STB73_ReconCloak_Arctic : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Arctic)";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_arc_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Arctic";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Arctic);

	class STB73_ReconCloak_Urban : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Urban)";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_urb_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Urban";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Urban);

	class STB73_ReconCloak_Woodland : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Woodland)";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_wdl_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Woodland";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Woodland);

	class STB73_ReconCloak_Tiger : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Tiger)";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_tgr_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Tiger";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Tiger);
};
