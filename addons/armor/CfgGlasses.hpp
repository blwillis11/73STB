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
	// The _Down classes have the hood down, one model for all helmets. STB73_hoodToggle names the other one, see fn_cloakInit.sqf.
	// The scope here covers all colors. The shapes stay at 1, so they never show in an arsenal.
	class STB73_ReconCloak : None
	{
		author = AUTHOR;
		scope = 2;
		displayName = "[73] Recon Cloak (Olive)";
		STB73_hoodToggle = "STB73_ReconCloak_Down";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak.p3d";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_oli_co.paa"};
		identityTypes[] = {
        };
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak";
			#include "data\cfg\CloakTypes.hpp"
			#include "data\cfg\CloakHelmets.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak);
	class STB73_ReconCloak_Down : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Olive, Hood Down)";
		STB73_hoodToggle = "STB73_ReconCloak";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak_Down.p3d";
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Down";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES_DOWN(STB73_ReconCloak_Down);

	class STB73_ReconCloak_Black : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Black)";
		STB73_hoodToggle = "STB73_ReconCloak_Black_Down";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_blk_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Black";
			#include "data\cfg\CloakTypes.hpp"
			#include "data\cfg\CloakHelmets.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Black);
	class STB73_ReconCloak_Black_Down : STB73_ReconCloak_Black
	{
		displayName = "[73] Recon Cloak (Black, Hood Down)";
		STB73_hoodToggle = "STB73_ReconCloak_Black";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak_Down.p3d";
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Black_Down";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES_DOWN(STB73_ReconCloak_Black_Down);

	class STB73_ReconCloak_Sand : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Sand)";
		STB73_hoodToggle = "STB73_ReconCloak_Sand_Down";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_snd_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Sand";
			#include "data\cfg\CloakTypes.hpp"
			#include "data\cfg\CloakHelmets.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Sand);
	class STB73_ReconCloak_Sand_Down : STB73_ReconCloak_Sand
	{
		displayName = "[73] Recon Cloak (Sand, Hood Down)";
		STB73_hoodToggle = "STB73_ReconCloak_Sand";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak_Down.p3d";
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Sand_Down";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES_DOWN(STB73_ReconCloak_Sand_Down);

	class STB73_ReconCloak_Arid : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Arid)";
		STB73_hoodToggle = "STB73_ReconCloak_Arid_Down";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_ard_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Arid";
			#include "data\cfg\CloakTypes.hpp"
			#include "data\cfg\CloakHelmets.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Arid);
	class STB73_ReconCloak_Arid_Down : STB73_ReconCloak_Arid
	{
		displayName = "[73] Recon Cloak (Arid, Hood Down)";
		STB73_hoodToggle = "STB73_ReconCloak_Arid";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak_Down.p3d";
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Arid_Down";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES_DOWN(STB73_ReconCloak_Arid_Down);

	class STB73_ReconCloak_Arctic : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Arctic)";
		STB73_hoodToggle = "STB73_ReconCloak_Arctic_Down";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_arc_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Arctic";
			#include "data\cfg\CloakTypes.hpp"
			#include "data\cfg\CloakHelmets.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Arctic);
	class STB73_ReconCloak_Arctic_Down : STB73_ReconCloak_Arctic
	{
		displayName = "[73] Recon Cloak (Arctic, Hood Down)";
		STB73_hoodToggle = "STB73_ReconCloak_Arctic";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak_Down.p3d";
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Arctic_Down";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES_DOWN(STB73_ReconCloak_Arctic_Down);

	class STB73_ReconCloak_Urban : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Urban)";
		STB73_hoodToggle = "STB73_ReconCloak_Urban_Down";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_urb_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Urban";
			#include "data\cfg\CloakTypes.hpp"
			#include "data\cfg\CloakHelmets.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Urban);
	class STB73_ReconCloak_Urban_Down : STB73_ReconCloak_Urban
	{
		displayName = "[73] Recon Cloak (Urban, Hood Down)";
		STB73_hoodToggle = "STB73_ReconCloak_Urban";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak_Down.p3d";
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Urban_Down";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES_DOWN(STB73_ReconCloak_Urban_Down);

	class STB73_ReconCloak_Woodland : STB73_ReconCloak
	{
		displayName = "[73] Recon Cloak (Woodland)";
		STB73_hoodToggle = "STB73_ReconCloak_Woodland_Down";
		hiddenSelectionsTextures[] = {"z\73STB\addons\armor\data\facewear\data\reconHood\recon_cloak_wdl_co.paa"};
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Woodland";
			#include "data\cfg\CloakTypes.hpp"
			#include "data\cfg\CloakHelmets.hpp"
		};
	};
	RECON_CLOAK_SHAPES(STB73_ReconCloak_Woodland);
	class STB73_ReconCloak_Woodland_Down : STB73_ReconCloak_Woodland
	{
		displayName = "[73] Recon Cloak (Woodland, Hood Down)";
		STB73_hoodToggle = "STB73_ReconCloak_Woodland";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak_Down.p3d";
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak_Woodland_Down";
			#include "data\cfg\CloakTypes.hpp"
		};
	};
	RECON_CLOAK_SHAPES_DOWN(STB73_ReconCloak_Woodland_Down);
};
