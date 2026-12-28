#include "script_component.hpp"

// Drop pod modeled by Yngvar. This folder needs only the game, CBA and Operation TREBUCHET (for the sounds of its HEV pods and the ships).
class CfgPatches {
    class STB73_DropPod {
        name = Q(COMPONENT_NAME);
        units[] = {"STB73_DropPod", "STB73_DropPod_Console"};
        weapons[] = {};
        requiredVersion = 2.18; // the scripts use commands newer than REQUIRED_VERSION
        requiredAddons[] = {
            "STB73_Main",
            "A3_Static_F",
            "A3_Anims_F_Config_Sdr",
            "cba_common",
            "ace_interaction",
            "OPTRE_Vehicles_HEV",
            "OPTRE_MJOLNIR_data_anims_Anims_F_Config_Sdr"
        };
        authors[] = {"Yngvar", "Salmon"};
        author = AUTHOR;
        VERSION_CONFIG;
    };
};

#include "CfgFunctions.hpp"
#include "CfgMoves.hpp"
#include "CfgSounds.hpp"
#include "CfgVehicles.hpp"
#include "Ships.hpp"
#include "Menu.hpp"
#include "Live.hpp"

// Getting out opens the doors
class Extended_GetOut_EventHandlers
{
	class STB73_DropPod
	{
		class STB73_DropPod
		{
			getOut = "if (isServer && {(_this select 0) animationSourcePhase 'main_door_hide' < 0.5} && {!((_this select 0) getVariable ['STB73_DropPod_sealed', false])} && {!((_this select 0) getVariable ['STB73_DropPod_falling', false])}) then {[_this select 0, 'open'] call STB73_DropPod_fnc_door}";
		};
	};
};

// Placed pods stand open
class Extended_InitPost_EventHandlers
{
	class STB73_DropPod
	{
		class STB73_DropPod
		{
			init = "_this call STB73_DropPod_fnc_placed";
		};
	};
};
