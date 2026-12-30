#include "script_component.hpp"

// Puts our own protection level function into Chemical Warfare PLUS. That mod is optional: without it the game skips this
// config.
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
			"CBRN_gear"
		};
		skipWhenMissingDependencies = 1;
	};
};

class CfgFunctions
{
	class CBRN
	{
		class gear
		{
			// The file goes on this one function. On the group, it would send that mod's other 20 functions to our folder too
			class getProtectionLevel
			{
				file = "z\73STB\addons\compats\cwp\fn_getProtectionLevel.sqf";
				description = "CBRN - get protection level";
			};
		};
	};
};
