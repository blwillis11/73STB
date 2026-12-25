#include "script_component.hpp"

class CfgPatches
{
	class ADDON
	{
		addonRootClass = QUOTE(MAIN_ADDON);

		name = QUOTE(COMPONENT_NAME);
		units[] = {};
		requiredVersion = REQUIRED_VERSION;
		// Used for forcing load order
		requiredAddons[] = {QUOTE(MAIN_ADDON)};
        skipWhenMissingDependencies = 1;
	};
};