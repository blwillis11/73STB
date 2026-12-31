#include "script_component.hpp"

class CfgPatches
{
    class SUBADDON
	{
		addonRootClass = QUOTE(ADDON);

		name = QUOTE(SUBCOMPONENT_NAME);
        units[] = {};
        requiredVersion = REQUIRED_VERSION;
		// Used for forcing load order
		requiredAddons[] = {
            QUOTE(ADDON),
            "TCP_UI",
            "TCP_Ui_VISR",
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
#include "RscControls.hpp"
#include "RscMotionTracker.hpp"
