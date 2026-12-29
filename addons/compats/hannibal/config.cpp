#include "script_component.hpp"

// Fits the items of Hannibal Weapon Systems into the 73rd. That mod is required: it holds the AUG A7, HVAP-1, mortars,
// Jackdaw, drop pod and drop bay, which used to be here.
class CfgPatches
{
	class SUBADDON
	{
		addonRootClass = QUOTE(ADDON);

		name = QUOTE(SUBCOMPONENT_NAME);
		units[] = {};
		requiredVersion = REQUIRED_VERSION;
		requiredAddons[] = {
			QUOTE(ADDON),
			"STB73_Units",
			"HWS_Weapons",
			"HWS_Weapons_AUG",
			"HWS_Weapons_AUG_Attachments",
			"HWS_Jackdaw",
			"HWS_DropPod",
			"HWS_DropBay",
			"HWS_Mortars"
		};
	};
};

// The 73rd's shells for the launcher and shotgun of the AUG A7
class CfgMagazineWells
{
	class HWS_40mm_M301_MagWell
	{
		STB73_Magazines[] = {
			"STB73_1Rnd_40mm_Shell_Signal_Green",
			"STB73_1Rnd_40mm_Shell_Signal_Red",
			"STB73_1Rnd_40mm_Shell_Signal_White",
			"STB73_1Rnd_40mm_Shell_Signal_Yellow",
			"STB73_1Rnd_40mm_Shell_HE",
			"STB73_1Rnd_40mm_Shell_TD",
			"STB73_1Rnd_40mm_Shell_Smoke_Blue",
			"STB73_1Rnd_40mm_Shell_Smoke_Green",
			"STB73_1Rnd_40mm_Shell_Smoke_Red",
			"STB73_1Rnd_40mm_Shell_Smoke_White",
			"STB73_1Rnd_40mm_Shell_Smoke_Yellow",
			"STB73_1Rnd_40mm_Shell_Smoke_Orange",
			"STB73_1Rnd_40mm_Shell_Smoke_Purple"
		};
	};
	class HWS_12Gauge_SCQS_MagWell
	{
		STB73_Magazines[] = {
			"STB73_6Rnd_12Gauge_Pellets",
			"STB73_6Rnd_12Gauge_Slugs",
			"STB73_6Rnd_12Gauge_Smoke"
		};
	};
};

// The 73rd's crews and places in the editor. Hannibal has no unit of its own, so it uses the game's pilots and a civilian
class CfgVehicles
{
	class HWS_VT37X_Base;
	class HWS_VT37X: HWS_VT37X_Base
	{
		faction = "STB73_STB";
		editorCategory = "STB73_STB";
		editorSubcategory = "STB73_Planes_EdSubCat";
		crew = "STB73_ODST_U_Pilot";
		typicalCargo[] = {"STB73_ODST_U_Pilot"};
	};

	class StaticMGWeapon;
	class HWS_DropPod: StaticMGWeapon
	{
		side = 1;
		faction = "STB73_STB";
		editorCategory = "STB73_STB";
		editorSubcategory = "STB73_SOEIV_EdSubCat";
		crew = "STB73_ODST_U_Soldier";
	};
};
