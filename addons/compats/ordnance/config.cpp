#include "script_component.hpp"

// Repairs the M41 SSR of OPTRE Ordnance Expansion. That mod is optional: without it the game skips this config.
class CfgPatches
{
	class SUBADDON
	{
		addonRootClass = QUOTE(ADDON);

		name = QUOTE(SUBCOMPONENT_NAME);
		units[] = {};
		weapons[] = {};
		requiredVersion = REQUIRED_VERSION;
		requiredAddons[] = {
			QUOTE(ADDON),
			"SAG6_SPNKR"
		};
		skipWhenMissingDependencies = 1;
	};
};

class CfgWeapons
{
	class OPTRE_UnguidedLauncher_Base;
	class OPTRE_M41_SSR: OPTRE_UnguidedLauncher_Base
	{
		// SAG6_SPNKR has the sound arrays of its TopDown mode as text ("Size: 'sounds/' not an array"). The game can't make an
		// array of a text that is there already, so this mode takes its place: same values, with the sounds of Single
		modes[] = {"Single", "STB73_TopDown"};
		class Single;
		class STB73_TopDown: Single
		{
			displayName = "Top-down Attack";
			textureType = "topDown";
			ace_missileGuidance_attackProfile = "JAV_TOP";
			recoil = "recoil_single_titan";
			recoilProne = "recoil_single_primary_prone_3outof10";
			reloadTime = 0.1;
			dispersion = 0.0002;
			aiDispersionCoefX = 1.4;
			aiDispersionCoefY = 1.7;
			aiRateOfFire = 7;
			aiRateOfFireDispersion = 1;
			aiRateOfFireDistance = 1500;
			minRange = 150;
			minRangeProbab = 0.8;
			midRange = 500;
			midRangeProbab = 0.95;
			maxRange = 2000;
			maxRangeProbab = 0.95;
		};
	};
};
