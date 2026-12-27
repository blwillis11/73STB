#include "script_component.hpp"

class CfgPatches
{
	class STB73_TraitSelector
	{
		name = Q(COMPONENT_NAME);
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {                // Addon dependencies
            "STB73_Main",
            "A3_Ui_F",
            "cba_events"
        };
        authors[] = {                       // Authors
            "Salmon"
        };
        author = AUTHOR;                   // MACRO
        VERSION_CONFIG;
	};
};
class CfgFunctions
{
	class STB73
	{
		class traitSelector
		{
			file="\z\73STB\addons\traitSelector\functions";
			class Init
			{
				postInit=1;
                description = "Trait Selector - Initialization";
                file = "\z\73STB\addons\traitSelector\functions\fn_Init.sqf";
			};
			class CreateConsole
			{
                description = "Trait Selector - Create Console";
                file = "\z\73STB\addons\traitSelector\functions\fn_CreateConsole.sqf";
			};
			class AddTraitsLog
			{
                description = "Trait Selector - Add Traits Log";
                file = "\z\73STB\addons\traitSelector\functions\fn_addTraitsLog.sqf";
			};
			class UpdateLog
			{
                description = "Trait Selector - Update Log";
                file = "\z\73STB\addons\traitSelector\functions\fn_updateLog.sqf";
			};
			class GetTrait
			{
                description = "Trait Selector - Get Trait";
                file = "\z\73STB\addons\traitSelector\functions\fn_getTrait.sqf";
			};
			class LoadScreen
			{
                description = "Trait Selector - Load Screen";
                file = "\z\73STB\addons\traitSelector\functions\fn_loadScreen.sqf";
			};
			class GiveTraits
			{
                description = "Trait Selector - Give Traits";
                file = "\z\73STB\addons\traitSelector\functions\fn_giveTraits.sqf";
			};
			class SwitchScreen
			{
                description = "Trait Selector - Switch Screen";
                file = "\z\73STB\addons\traitSelector\functions\fn_switchScreen.sqf";
			};
			class UpdateScreen
			{
                description = "Trait Selector - Update Screen";
                file = "\z\73STB\addons\traitSelector\functions\fn_updateScreen.sqf";
			};
		};
	};
};
#include "UI\TraitSelectorUI.hpp"
