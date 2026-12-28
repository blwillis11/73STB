#include "script_component.hpp"
#include "script_macros.hpp"

class CfgPatches {
    class STB73_Weapons {
        name = Q(COMPONENT_NAME);
		units[] = 
        {
        }; 
        weapons[] = {
            "STB73_M392_DMR",
            "STB73_M45",
            "STB73_M45E",
            "STB73_M6C",
            "STB73_M6G",
            "STB73_M6G2",
            "STB73_M8_FlareGun",
            "STB73_M6J",
            "STB73_M7_SMG",
			"STB73_LMG_M731",
            "STB73_MA37GL",
            "STB73_MA37",
            "STB73_MA40GL",
            "STB73_MA40",
            "STB73_MA37K",
            "STB73_HVAP1",
            "STB73_HVAP1_NoStock",
            "STB73_MA5B",
            "STB73_MA5BGL",
			"STB73_MA5C",
			"STB73_MA5CGL",
            "STB73_MA5K",
            "STB73_SRS99AM_Stealth",
            "STB73_Fang",
            "STB73_Fang2",
			"STB73_HMG_M250",
			"STB73_GMG_M247A1"
        };
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "OPTRE_FunctionsLibrary",
			"OPTRE_Weapons",
			"ACE_Javelin",
			"ace_missileguidance",
            "NSWep_Weapons",
            "aor_weapons_covie_blamite", // see class AoR_Blamite in ammo.hpp
            "CBA_Main",
            "STB73_Main"
        };
        authors[] = {"Salmon"}; // sub array of authors, considered for the specific addon, can be removed or left empty {}
        author = AUTHOR; // primary author name, either yours or your team's, considered for the whole mod
        VERSION_CONFIG;
    };
};

class ace_missileguidance_type_Hot;
class ace_missileguidance_type_Sidewinder;
class ace_missileguidance_type_KH25;
class STB73_ace_missileguidance_type_M41_AA: ace_missileguidance_type_Sidewinder
{
	enabled=1;
	canVanillaLock=0;
	pitchRate=30;
	yawRate=30;
	defaultSeekerType="IR";
	seekerTypes[]=
	{
		"IR"
	};
	defaultSeekerLockMode="LOAL";
	seekerLockModes[]=
	{
		"LOAL"
	};
	defaultNavigationType="AugmentedProportionalNavigation";
	navigationTypes[]=
	{
		"AugmentedProportionalNavigation"
	};
	defaultAttackProfile="DIR";
	attackProfiles[]=
	{
		"DIR"
	};
	flareDistanceFilter=100;
	flareAngleFilter=1.6;
	seekLastTargetPos=1;
	seekerAngle=90;
	seekerMinRange=10;
	seekerMaxRange=5000;
};
class STB73_ace_missileguidance_type_M41_SACLOS: ace_missileguidance_type_Hot
{
	enabled=1;
	canVanillaLock=0;
	pitchRate=30;
	yawRate=30;
	defaultSeekerType="SACLOS";
	seekerTypes[]=
	{
		"SACLOS"
	};
	defaultSeekerLockMode="LOAL";
	seekerLockModes[]=
	{
		"LOAL",
		"LOBL"
	};
	defaultNavigationType="Line";
	navigationTypes[]=
	{
		"Line"
	};
	defaultAttackProfile="WIRE";
	attackProfiles[]=
	{
		"WIRE"
	};
	offsetFromCrosshair[]={0,0,0.5};
	seekLastTargetPos=0;
	seekerAngle=60;
	seekerAccuracy=1;
	seekerMinRange=1;
	seekerMaxRange=5000;
};
class STB73_ace_missileguidance_type_M41_Laser: ace_missileguidance_type_KH25
{
	enabled=1;
	canVanillaLock=0;
	pitchRate=30;
	yawRate=30;
	defaultSeekerType="SALH";
	seekerTypes[]=
	{
		"SALH"
	};
	defaultSeekerLockMode="LOAL";
	seekerLockModes[]=
	{
		"LOAL"
	};
	defaultNavigationType="AugmentedProportionalNavigation";
	navigationTypes[]=
	{
		"AugmentedProportionalNavigation"
	};
	defaultAttackProfile="DIR";
	attackProfiles[]=
	{
		"DIR"
	};
	seekLastTargetPos=1;
	seekerAngle=300;
	seekerAccuracy=1;
	seekerMinRange=5;
	seekerMaxRange=2500;
};
class Mode_SemiAuto;	// External class reference
class Mode_Burst;	// External class reference
class Mode_FullAuto;	// External class reference
class OPTRE_MuzzleSlot;
class OPTRE_CowsSlot_Rail;
class OPTRE_Pointers;
class OPTRE_UnderBarrelSlot_rail;
class WeaponSlotsInfo;
class CowsSlot;
class MuzzleSlot;
class PointerSlot;
class UnderBarrelSlot;
// configs go here
#include "data\XtdGearModels.hpp"
#include "data\AR\HVAP1\hvap1_sounds.hpp"
#include "CfgWeapons.hpp"
#include "CfgVehicles.hpp"


class SensorTemplatePassiveRadar;
class SensorTemplateAntiRadiation;
class SensorTemplateActiveRadar;
class SensorTemplateIR: SensorTemplateAntiRadiation
{
    class AirTarget;
    class GroundTarget;
};
class SensorTemplateVisual;
class SensorTemplateMan;
class SensorTemplateLaser;
class SensorTemplateNV;
class SensorTemplateDataLink;
class OPTRE_ace_missileguidance_type_M41_Thermal;
class cfgAmmo {

    #include "data\ammo\ammo.hpp"

};

class cfgMagazines
{
    #include "data\ammo\magazines.hpp"

};

class cfgMagazineWells{
	class STB73_rockets{
		STB73_Magazines[] = {
			"STB73_Mag_HEAT",
			"STB73_Mag_HEAP",
			"STB73_Mag_HEAA",
			"STB73_Mag_HEAT_LASER"
		};
	};
	class STB73_15Rnd_762x51_MagWell{
		STB73_Magazines[] = {
			"STB73_15Rnd_762x51_Mag",
			"STB73_15Rnd_762x51_Mag_Tracer",
			"STB73_15Rnd_762x51_Mag_Tracer_Yellow",
			"STB73_15Rnd_762x51_Mag_Tracer_IR",
			"STB73_15Rnd_762x51_Mag_Dual"
		};
	};
	class STB73_32Rnd_762x51_MagWell{
		STB73_Magazines[] = {
			"STB73_32Rnd_762x51_Mag",
			"STB73_32Rnd_762x51_Mag_Tracer",
			"STB73_32Rnd_762x51_Mag_Tracer_Yellow",
			"STB73_32Rnd_762x51_Mag_Tracer_IR",
			"STB73_32Rnd_762x51_Mag_Dual"
		};
	};
	class STB73_60Rnd_762x51_MagWell{
		STB73_Magazines[] = {
			"STB73_60Rnd_762x51_Mag",
			"STB73_60Rnd_762x51_Mag_Tracer",
			"STB73_60Rnd_762x51_Mag_Tracer_Yellow",
			"STB73_60Rnd_762x51_Mag_Tracer_IR",
			"STB73_60Rnd_762x51_Mag_Dual"
		};
	};
	class STB73_1Rnd_40mm_MagWell{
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
	class STB73_100Rnd_762x51_MagWell{
		STB73_Magazines[] = {
			"STB73_100rnd_762x51_Mag",
			"STB73_100rnd_762x51_Mag_Tracer",
			"STB73_100rnd_762x51_Mag_Tracer_Yellow",
			"STB73_100rnd_762x51_Mag_Tracer_IR"
		};
	};
	class STB73_200Rnd_762x51_MagWell{
		STB73_Magazines[] = {
			"STB73_200rnd_762x51_Mag",
			"STB73_200rnd_762x51_Mag_Tracer",
			"STB73_200rnd_762x51_Mag_Tracer_Yellow",
			"STB73_200rnd_762x51_Mag_Tracer_IR"
		};
	};
	class STB73_15Rnd_762x51_DMR_MagWell{
		STB73_Magazines[] = {
			"STB73_15Rnd_762x51_Mag",
			"STB73_15Rnd_762x51_Mag_Tracer",
			"STB73_15Rnd_762x51_Mag_Tracer_Yellow",
			"STB73_15Rnd_762x51_Mag_Tracer_IR",
			"STB73_15Rnd_762x51_HVAP_Mag",
			"STB73_15Rnd_762x51_HVAP_Mag_Tracer",
			"STB73_15Rnd_762x51_HVAP_Mag_Tracer_Yellow",
			"STB73_15Rnd_762x51_HVAP_Mag_Tracer_IR",
			"STB73_15Rnd_762x51_BTHP_Mag",
			"STB73_15Rnd_762x51_BTHP_Mag_Tracer",
			"STB73_15Rnd_762x51_BTHP_Mag_Tracer_Yellow",
			"STB73_15Rnd_762x51_BTHP_Mag_Tracer_IR"
		};
	};
	class STB73_36Rnd_95x40_MagWell{
		STB73_Magazines[] = {
            "STB73_95x40_36Rnd_Mag",
            "STB73_95x40_36Rnd_Mag_Tracer",
            "STB73_95x40_36Rnd_Mag_Tracer_Yellow",
            "STB73_95x40_36Rnd_Mag_Tracer_IR"
		};
	};
	class STB73_48Rnd_5x23Caseless_MagWell{
		STB73_Magazines[] = {
			"STB73_48Rnd_5x23Caseless_FMJ_Mag",
			"STB73_48Rnd_5x23Caseless_FMJ_Mag_Tracer",
			"STB73_48Rnd_5x23Caseless_FMJ_Mag_Tracer_Yellow",
			"STB73_48Rnd_5x23Caseless_FMJ_Mag_Tracer_IR",
			"STB73_48Rnd_5x23Caseless_NARQ_Mag",
			"STB73_48Rnd_5x23Caseless_NARQ_Mag_Tracer",
		};
	};
	class STB73_60Rnd_5x23Caseless_MagWell{
		STB73_Magazines[] = {
			"STB73_60Rnd_5x23Caseless_FMJ_Mag",
			"STB73_60Rnd_5x23Caseless_FMJ_Mag_Tracer",
			"STB73_60Rnd_5x23Caseless_FMJ_Mag_Tracer_Yellow",
			"STB73_60Rnd_5x23Caseless_FMJ_Mag_Tracer_IR"
		};
	};
	class STB73_60Rnd_5x23_AUG_MagWell{
		STB73_Magazines[] = {
			"STB73_60Rnd_5x23_AUG_Mag",
			"STB73_60Rnd_5x23_AUG_NARQ_Mag"
		};
	};
	class STB73_6Rnd_12Gauge_MagWell
	{
		STB73_Magazines[] = {
			"STB73_6Rnd_12Gauge_Pellets",
			"STB73_6Rnd_12Gauge_Slugs",
			"STB73_6Rnd_12Gauge_Smoke"
		};
	};
	class STB73_12Rnd_127x30_MagWell{
		STB73_Magazines[] = {
			"STB73_12Rnd_127x30_SAP_Mag",
			"STB73_12Rnd_127x30_SAP_Mag_Tracer",
			"STB73_12Rnd_127x30_SAP_Mag_Tracer_Yellow",
			"STB73_12Rnd_127x30_SAP_Mag_Tracer_IR",
			"STB73_12Rnd_127x30_NARQ_Mag",
			"STB73_12Rnd_127x30_NARQ_Mag_Tracer"
		};
	};
	class STB73_24Rnd_127x30_MagWell{
		STB73_Magazines[] = {
			"STB73_24Rnd_127x30_SAP_Mag",
			"STB73_24Rnd_127x30_SAP_Mag_Tracer",
			"STB73_24Rnd_127x30_SAP_Mag_Tracer_Yellow",
			"STB73_24Rnd_127x30_SAP_Mag_Tracer_IR"
		};
	};
	class STB73_36Rnd_127x30_MagWell{
		STB73_Magazines[] = {
			"STB73_36Rnd_127x30_SAP_Mag",
			"STB73_36Rnd_127x30_SAP_Mag_Tracer",
			"STB73_36Rnd_127x30_SAP_Mag_Tracer_Yellow",
			"STB73_36Rnd_127x30_SAP_Mag_Tracer_IR"
		};
	};
	class STB73_32Rnd_45ACP_MagWell{
		STB73_Magazines[] = {
			"STB73_32Rnd_45ACP_Mag"
		};
	};
	class STB73_4Rnd_145x114_MagWell{
		STB73_Magazines[] = {
			"STB73_M232_145x114x4_APFSDS",
			"STB73_M232_145x114x4_APFSDS_TG",
			"STB73_M232_145x114x4_APFSDS_TR",
			"STB73_M232_145x114x4_APFSDS_TC",
			"STB73_M232_145x114x4_APFSDS_TIR"
		};
	};
};

class CBA_DisposableLaunchers {
    STB73_M44_Lykoi_HEAT_Loaded[] = {"STB73_M44_Lykoi_HEAT","STB73_M44_Lykoi_HEAT_Used"};
    STB73_M44_Lykoi_HE_Loaded[] = {"STB73_M44_Lykoi_HE","STB73_M44_Lykoi_HE_Used"};
    STB73_M44_Lykoi_AA_Loaded[] = {"STB73_M44_Lykoi_AA","STB73_M44_Lykoi_AA_Used"};
};

class CfgMovesBasic
{
	class Default;
	class ManActions
	{
		// Empty like the vanilla guns, the stances below set the gesture
		GestureReloadAugA7="";
		GestureReloadAugA7_SB="";
		GestureReloadAugA7_SMG="";
		GestureReloadAugA7_VG="";
		GestureReloadAugA7_UB="";
		GestureReloadAugA7_M301="";
		GestureReloadAugA7_SCQS="";
		GestureReloadAugA7_M301_UGL="";
		GestureReloadAugA7_SCQS_UGL="";
		GestureReloadSTB73_HVAP1="";
	};
	class Actions
	{
		class NoActions: ManActions
		{
			GestureReloadAugA7[]={"GestureReloadAugA7","Gesture"};
			GestureReloadAugA7_SB[]={"GestureReloadAugA7_SB","Gesture"};
			GestureReloadAugA7_SMG[]={"GestureReloadAugA7_SMG","Gesture"};
			GestureReloadAugA7_VG[]={"GestureReloadAugA7_VG","Gesture"};
			GestureReloadAugA7_UB[]={"GestureReloadAugA7_UB","Gesture"};
			GestureReloadAugA7_M301[]={"GestureReloadAugA7_M301","Gesture"};
			GestureReloadAugA7_SCQS[]={"GestureReloadAugA7_SCQS","Gesture"};
			GestureReloadAugA7_M301_UGL[]={"GestureReloadAugA7_M301_UGL","Gesture"};
			GestureReloadAugA7_SCQS_UGL[]={"GestureReloadAugA7_SCQS_UGL","Gesture"};
			GestureReloadSTB73_HVAP1[]={"GestureReloadSTB73_HVAP1","Gesture"};
		};
		class RifleBaseStandActions;
		class RifleProneActions: RifleBaseStandActions
		{
			GestureReloadAugA7[]={"GestureReloadAugA7Prone","Gesture"};
			GestureReloadAugA7_SB[]={"GestureReloadAugA7_SB_Prone","Gesture"};
			GestureReloadAugA7_SMG[]={"GestureReloadAugA7_SMG_Prone","Gesture"};
			GestureReloadAugA7_VG[]={"GestureReloadAugA7_VG_Prone","Gesture"};
			GestureReloadAugA7_UB[]={"GestureReloadAugA7_UB_Prone","Gesture"};
			GestureReloadAugA7_M301[]={"GestureReloadAugA7_M301_Prone","Gesture"};
			GestureReloadAugA7_SCQS[]={"GestureReloadAugA7_SCQS_Prone","Gesture"};
			GestureReloadAugA7_M301_UGL[]={"GestureReloadAugA7_M301_UGL_Prone","Gesture"};
			GestureReloadAugA7_SCQS_UGL[]={"GestureReloadAugA7_SCQS_UGL_Prone","Gesture"};
			GestureReloadSTB73_HVAP1[]={"GestureReloadSTB73_HVAP1_Prone","Gesture"};
		};
		class RifleAdjustProneBaseActions;
		class RifleAdjustRProneActions: RifleAdjustProneBaseActions
		{
			GestureReloadAugA7[]={"GestureReloadAugA7Prone","Gesture"};
			GestureReloadAugA7_SB[]={"GestureReloadAugA7_SB_Prone","Gesture"};
			GestureReloadAugA7_SMG[]={"GestureReloadAugA7_SMG_Prone","Gesture"};
			GestureReloadAugA7_VG[]={"GestureReloadAugA7_VG_Prone","Gesture"};
			GestureReloadAugA7_UB[]={"GestureReloadAugA7_UB_Prone","Gesture"};
			GestureReloadAugA7_M301[]={"GestureReloadAugA7_M301_Prone","Gesture"};
			GestureReloadAugA7_SCQS[]={"GestureReloadAugA7_SCQS_Prone","Gesture"};
			GestureReloadAugA7_M301_UGL[]={"GestureReloadAugA7_M301_UGL_Prone","Gesture"};
			GestureReloadAugA7_SCQS_UGL[]={"GestureReloadAugA7_SCQS_UGL_Prone","Gesture"};
			GestureReloadSTB73_HVAP1[]={"GestureReloadSTB73_HVAP1_Prone","Gesture"};
		};
		class RifleAdjustLProneActions: RifleAdjustProneBaseActions
		{
			GestureReloadAugA7[]={"GestureReloadAugA7Context","Gesture"};
			GestureReloadAugA7_SB[]={"GestureReloadAugA7_SB_Context","Gesture"};
			GestureReloadAugA7_SMG[]={"GestureReloadAugA7_SMG_Context","Gesture"};
			GestureReloadAugA7_VG[]={"GestureReloadAugA7_VG_Context","Gesture"};
			GestureReloadAugA7_UB[]={"GestureReloadAugA7_UB_Context","Gesture"};
			GestureReloadAugA7_M301[]={"GestureReloadAugA7_M301_Context","Gesture"};
			GestureReloadAugA7_SCQS[]={"GestureReloadAugA7_SCQS_Context","Gesture"};
			GestureReloadAugA7_M301_UGL[]={"GestureReloadAugA7_M301_UGL_Context","Gesture"};
			GestureReloadAugA7_SCQS_UGL[]={"GestureReloadAugA7_SCQS_UGL_Context","Gesture"};
			GestureReloadSTB73_HVAP1[]={"GestureReloadSTB73_HVAP1_Context","Gesture"};
		};
		class RifleAdjustFProneActions: RifleAdjustProneBaseActions
		{
			GestureReloadAugA7[]={"GestureReloadAugA7Context","Gesture"};
			GestureReloadAugA7_SB[]={"GestureReloadAugA7_SB_Context","Gesture"};
			GestureReloadAugA7_SMG[]={"GestureReloadAugA7_SMG_Context","Gesture"};
			GestureReloadAugA7_VG[]={"GestureReloadAugA7_VG_Context","Gesture"};
			GestureReloadAugA7_UB[]={"GestureReloadAugA7_UB_Context","Gesture"};
			GestureReloadAugA7_M301[]={"GestureReloadAugA7_M301_Context","Gesture"};
			GestureReloadAugA7_SCQS[]={"GestureReloadAugA7_SCQS_Context","Gesture"};
			GestureReloadAugA7_M301_UGL[]={"GestureReloadAugA7_M301_UGL_Context","Gesture"};
			GestureReloadAugA7_SCQS_UGL[]={"GestureReloadAugA7_SCQS_UGL_Context","Gesture"};
			GestureReloadSTB73_HVAP1[]={"GestureReloadSTB73_HVAP1_Context","Gesture"};
		};
	};
};

class CfgGesturesMale
{
	class Default;
	class States
	{
		class GestureReloadBase;
		class GestureReloadAugA7: GestureReloadBase
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7ReloadAnim.rtm";
			speed=0.33333; // 3.0 s, timed to VK78_Reload_01.ogg
			weaponIK=1;
			headBobStrength=0.1;
			headBobMode=2;
			// 1 = hand follows the weapon handAnim, 0 = hand follows this RTM
			leftHandIKBeg=1;
			leftHandIKEnd=1;
			leftHandIKCurve[]={0,1, 0.02,1, 0.06,0, 0.94,0, 0.98,1, 1,1};
			rightHandIKBeg=1;
			rightHandIKEnd=1;
			rightHandIKCurve[]={1};
		};
		class GestureReloadAugA7Context: GestureReloadAugA7
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_SB: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SB_ReloadAnim.rtm";
		};
		class GestureReloadAugA7_SB_Context: GestureReloadAugA7_SB
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_SMG: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SMG_ReloadAnim.rtm";
		};
		class GestureReloadAugA7_SMG_Context: GestureReloadAugA7_SMG
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_VG: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_VG_ReloadAnim.rtm";
		};
		class GestureReloadAugA7_VG_Context: GestureReloadAugA7_VG
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_UB: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_UB_ReloadAnim.rtm";
		};
		class GestureReloadAugA7_UB_Context: GestureReloadAugA7_UB
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_M301: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_M301_ReloadAnim.rtm";
		};
		class GestureReloadAugA7_M301_Context: GestureReloadAugA7_M301
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_SCQS: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SCQS_ReloadAnim.rtm";
		};
		class GestureReloadAugA7_SCQS_Context: GestureReloadAugA7_SCQS
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_M301_UGL: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_M301_UGL_ReloadAnim.rtm";
			speed=0.34483; // 2.9 s, timed to M301_Reload.ogg
			leftHandIKCurve[]={0,1, 0.03,1, 0.06,0, 0.84,0, 0.90,1, 1,1};
		};
		class GestureReloadAugA7_M301_UGL_Context: GestureReloadAugA7_M301_UGL
		{
			mask="handsWeapon_context";
		};
		class GestureReloadAugA7_SCQS_UGL: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SCQS_UGL_ReloadAnim.rtm";
			speed=0.30303; // 3.3 s, timed to M731_Reload_01.ogg
			leftHandIKCurve[]={0,1, 0.018,1, 0.055,0, 0.90,0, 0.95,1, 1,1};
		};
		class GestureReloadAugA7_SCQS_UGL_Context: GestureReloadAugA7_SCQS_UGL
		{
			mask="handsWeapon_context";
		};
		// Prone: same timing as standing, so magazine, bolt, drum, breech and sound line up
		class GestureReloadAugA7Prone: GestureReloadAugA7
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_SB_Prone: GestureReloadAugA7_SB
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SB_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_SMG_Prone: GestureReloadAugA7_SMG
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SMG_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_VG_Prone: GestureReloadAugA7_VG
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_VG_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_UB_Prone: GestureReloadAugA7_UB
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_UB_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_M301_Prone: GestureReloadAugA7_M301
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_M301_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_SCQS_Prone: GestureReloadAugA7_SCQS
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SCQS_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_M301_UGL_Prone: GestureReloadAugA7_M301_UGL
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_M301_UGL_ProneReloadAnim.rtm";
		};
		class GestureReloadAugA7_SCQS_UGL_Prone: GestureReloadAugA7_SCQS_UGL
		{
			file="z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SCQS_UGL_ProneReloadAnim.rtm";
		};
		// HVAP-1
		class GestureReloadSTB73_HVAP1: GestureReloadBase
		{
			file="\z\73STB\addons\weapons\data\AR\HVAP1\anim\hvap1reload.rtm";
			looped=0;
			speed=0.41667; // 2.4 s
			mask="handsWeapon";
			weaponIK=1;
			headBobStrength=0.1;
			headBobMode=2;
			// 1 = hand stays where handAnim puts it on the gun, 0 = hand follows this animation
			leftHandIKBeg=1;
			leftHandIKEnd=1;
			leftHandIKCurve[]={0,1, 0.02,1, 0.06,0, 0.96,0, 1,1};
			rightHandIKBeg=1;
			rightHandIKEnd=1;
			rightHandIKCurve[]={1};
		};
		class GestureReloadSTB73_HVAP1_Context: GestureReloadSTB73_HVAP1
		{
			mask="handsWeapon_context";
		};
		class GestureReloadSTB73_HVAP1_Prone: GestureReloadSTB73_HVAP1
		{
			file="\z\73STB\addons\weapons\data\AR\HVAP1\anim\hvap1reload_prone.rtm";
		};
	};
};
