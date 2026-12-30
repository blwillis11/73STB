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
		requiredAddons[] = {"STB73_Main"}; // MAIN_ADDON is this addon itself here
        skipWhenMissingDependencies = 1;
	};
};