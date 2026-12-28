#include "script_component.hpp"

class CfgPatches {
    class STB73_Functions {
        name = Q(COMPONENT_NAME);
		units[] = 
        {
			"STB73_Module_HEV",
			"STB73_Module_ODSTDrop",
			"STB73_Module_PelicanAirAssault",
			"STB73_ODSTDrop",
			"STB73_PelicanAirAssault",
			"STB73_Modules_MakeAceArsenal",
			"STB73_Modules_RescaleObjects",
			"STB73_Modules_MakeTrippleRArea",
			"Module_STB73_PelicanSupplyDrop",
			"STB73_PelicanSupplyDrop"
        }; 
        weapons[] = {
        };
        requiredVersion = 2.10;
        requiredAddons[] = {
			"STB73_Main",
			"OPTRE_UNSC_Units_Army",
            "OPTRE_FunctionsLibrary",
            "OPTRE_modules"
        };
        authors[] = {"Salmon"}; // sub array of authors, considered for the specific addon, can be removed or left empty {}
        author = AUTHOR; // primary author name, either yours or your team's, considered for the whole mod
        VERSION_CONFIG;
    };
};

// configs go here
#include "CfgEventHandlers.hpp"
#include "CfgVehicles.hpp"
#include "CfgFunctions.hpp"

#include "ui\zeusModules.hpp"

class OPTRE_UNSCMENU_RscButton;
class OPTRE_HEVPanel
{
	class controls
	{
		class OPTRE_UNSCMENU_RscButton_1602: OPTRE_UNSCMENU_RscButton
		{
			idc=1602;
			text="Launch Now";
			x="0.711406 * safezoneW + safezoneX";
			y="0.72 * safezoneH + safezoneY";
			w="0.134062 * safezoneW";
			h="0.055 * safezoneH";
			onButtonClick="if (getMarkerColor 'OPTRE_Local_HEVConsolePosMarker' != '') then {disableSerialization; _dialog = findDisplay 5600;_10 = (_dialog displayCtrl 10);_11 = (_dialog displayCtrl 11);_12 = (_dialog displayCtrl 12);_13 = (_dialog displayCtrl 13);_14 = (_dialog displayCtrl 14); _15 = (_dialog displayCtrl 15);_16 = (_dialog displayCtrl 16);0 = [[(getMarkerPos 'OPTRE_Local_HEVConsolePosMarker'),[],(_16 lbValue (lbCurSel _16)),30,2,-1,(_10 lbValue (lbCurSel _10)),(_11 lbValue (lbCurSel _11)),(_12 lbValue (lbCurSel _12)),(_13 lbValue (lbCurSel _13)),(_14 lbValue (lbCurSel _14)),true,(_15 lbValue (lbCurSel _15)),600],OPTRE_CurrentConsole] remoteExec [""OPTRE_Fnc_HEVRoomDynamicSetupGrabUnits"", 2, false];} else {playSound 'FD_CP_Not_Clear_F';};";
		};
	};
};
class RscTitles
{
	#include "ui\jumpPackUI.hpp"
};
