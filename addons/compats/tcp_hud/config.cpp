#include "script_component.hpp"

class CfgPatches
{
    class SUBADDON
	{
		addonRootClass = QUOTE(ADDON);

		name = QUOTE(SUBCOMPONENT_NAME);
        units[] = {};
		// Used for forcing load order
		requiredAddons[] = {
            QUOTE(ADDON),
            "TCP_Data",
            "cba_settings",
            "cba_keybinding",
            "ace_common",
            "ace_medical_status",
            "ace_nametags"
        };
		skipWhenMissingDependencies = 1;
	};
};

#include "CfgFunctions.hpp"
#include "CfgEventHandlers.hpp"
#include "RscTitles.hpp"
