#include "script_component.hpp"

class CfgPatches
{
	class SUBADDON3
	{
		addonRootClass = QUOTE(ADDON);

		name = QUOTE(SUBCOMPONENT3_NAME);
		units[] = {};
		weapons[] = {"STB73_arifle_AUGA7", "STB73_arifle_AUGA7_SB", "STB73_arifle_AUGA7_TH", "STB73_smg_AUGA7"};

		// Used for forcing load order
		requiredAddons[] = {QUOTE(ADDON)};
	};
};
// Fire Modes
class Mode_SemiAuto;
class Mode_Burst;
class Mode_FullAuto;

// Weapon Slots (CBA)
class asdg_OpticRail;
class asdg_OpticRail1913: asdg_OpticRail
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};

class asdg_MuzzleSlot;
class asdg_MuzzleSlot_338: asdg_MuzzleSlot
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};
class asdg_MuzzleSlot_5: asdg_MuzzleSlot
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};
class asdg_MuzzleSlot_762: asdg_MuzzleSlot
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};
class asdg_MuzzleSlot_65: asdg_MuzzleSlot_762 // as in CBA, 6.5 mm also takes 7.62 suppressors
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};
class asdg_MuzzleSlot_95: asdg_MuzzleSlot
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};
class asdg_MuzzleSlot_127: asdg_MuzzleSlot
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};
class asdg_MuzzleSlot_127_hgun: asdg_MuzzleSlot
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};

class asdg_SlotInfo;
class asdg_FrontSideRail: asdg_SlotInfo
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};

class asdg_UnderSlot: asdg_SlotInfo
{
	class compatibleItems; // Allows inheritance to add weapon-specific attachments
};
#include "CfgWeapons.hpp"