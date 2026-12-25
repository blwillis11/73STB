#include "script_component.hpp"

class CfgPatches
{
	class SUBADDON3
	{
		addonRootClass = QUOTE(ADDON);

		name = QUOTE(SUBCOMPONENT3_NAME);
		units[] = {};
		weapons[] = {"STB73_bipod_AUGA7_M301", "STB73_bipod_AUGA7_SCQS", "STB73_bipod_AUGA7_VGrip", "STB73_bipod_AUGA7_Handle", "STB73_acc_AUGA7_PEQ", "STB73_acc_AUGA7_Flashlight", "STB73_muzzle_AUGA7_snds", "STB73_optic_AUGA7_RDSV3", "STB73_optic_AUGA7_RDSCQB", "STB73_optic_AUGA7_RDSV3_X2", "STB73_optic_AUGA7_EVOSB", "STB73_optic_AUGA7_EVOSD", "STB73_optic_AUGA7_RDSV3_X2_Side", "STB73_optic_AUGA7_RDSV3_X2_P1", "STB73_optic_AUGA7_RDSV3_X2_P2", "STB73_optic_AUGA7_RDSV3_X2_P3", "STB73_optic_AUGA7_RDSV3_X2_P4", "STB73_optic_AUGA7_RDSV3_X2_P5", "STB73_optic_AUGA7_RDSV3_X2_P6", "STB73_optic_AUGA7_RDSV3_X2_P7", "STB73_optic_AUGA7_RDSV3_X2_P8", "STB73_optic_AUGA7_RDSV3_X2_P9"};

		// Used for forcing load order
		requiredAddons[] = {QUOTE(ADDON)};
	};
};

#include "CfgWeapons.hpp"
#include "RscDisplayAUGCounter.hpp"

// The optics fit any 1913 rail. Muzzle, side and underbarrel items are added to the AUG A7's own slots in data\AR\AUG\CfgWeapons.hpp
class asdg_OpticRail;
class asdg_OpticRail1913: asdg_OpticRail
{
	class compatibleItems
	{
		STB73_optic_AUGA7_RDSV3 = 1;
		STB73_optic_AUGA7_RDSCQB = 1;
		STB73_optic_AUGA7_RDSV3_X2 = 1;
		STB73_optic_AUGA7_EVOSB = 1;
		STB73_optic_AUGA7_EVOSD = 1;
		STB73_optic_AUGA7_RDSV3_X2_Side = 1;
		STB73_optic_AUGA7_RDSV3_X2_P1 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P2 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P3 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P4 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P5 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P6 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P7 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P8 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P9 = 1;
	};
};

class CowsSlot;
class CowsSlot_Rail: CowsSlot
{
	class compatibleItems
	{
		STB73_optic_AUGA7_RDSV3 = 1;
		STB73_optic_AUGA7_RDSCQB = 1;
		STB73_optic_AUGA7_RDSV3_X2 = 1;
		STB73_optic_AUGA7_EVOSB = 1;
		STB73_optic_AUGA7_EVOSD = 1;
		STB73_optic_AUGA7_RDSV3_X2_Side = 1;
		STB73_optic_AUGA7_RDSV3_X2_P1 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P2 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P3 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P4 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P5 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P6 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P7 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P8 = 1;
		STB73_optic_AUGA7_RDSV3_X2_P9 = 1;
	};
};
