#include "VT37X_base.hpp"
class STB73_VT37X: STB73_VT37X_Base
{
    displayName="[73] FV-37 Jackdaw";
    author=AUTHOR;
    faction="STB73_STB";
    editorCategory="STB73_STB";
    editorSubcategory="STB73_Planes_EdSubCat";
    scopeCurator=2;
    scope=2;
    side=1;
    crew="STB73_ODST_U_Pilot";
    typicalCargo[]={"STB73_ODST_U_Pilot"};
    class EventHandlers: EventHandlers
    {
        class STB73_RegisterThrusters_EH
        {
            init="[(_this select 0),true,true,false] call STB73_fnc_RegisterThrusters; (_this select 0) setVariable ['STB73_VtolSwap_Usable',true]; (_this select 0) setVariable ['STB73_Afterburner_Top',1150]; [_this select 0] call STB73_fnc_VT37XDisplays; [_this select 0] spawn STB73_fnc_LiftFan;";
        };
    };
    class UserActions
    {
        #include "cfg\UtilityActions.hpp"
        #include "cfg\ThrusterActions.hpp"
        class STB73_VT37X_ModeForward
        {
            displayName="<t color='#4FD0E8'>Forward flight mode"; displayNameDefault="<t color='#4FD0E8'>Forward flight mode"; position=""; radius=100000; onlyForPlayer=1; showWindow=0; priority=11; shortcut="";
            condition="alive this && {player == currentPilot this && {(this animationSourcePhase 'thrustVector') > 0.5}}";
            statement="[this] call STB73_fnc_VtolModeSwap";
        };
        class STB73_VT37X_ModeHover
        {
            displayName="<t color='#4FD0E8'>Hover mode"; displayNameDefault="<t color='#4FD0E8'>Hover mode"; position=""; radius=100000; onlyForPlayer=1; showWindow=0; priority=11; shortcut="";
            condition="alive this && {player == currentPilot this && {(this animationSourcePhase 'thrustVector') <= 0.5}}";
            statement="[this] call STB73_fnc_VtolModeSwap";
        };
        class STB73_VT37X_Eject
        {
            displayName="<t color='#E0503C'>Eject"; displayNameDefault="<t color='#E0503C'>Eject"; position=""; radius=100000; onlyForPlayer=1; showWindow=0; hideOnUse=1; priority=0.05; shortcut="";
            condition="alive this && {player in this && {(getPos this select 2) > 2 || {speed this > 15}}}";
            statement="[this] call STB73_fnc_VT37XEject";
        };
        class STB73_VT37X_CanopyOpen
        {
            displayName="Open canopy"; displayNameDefault="Open canopy"; position="TaskMarker_1_pos"; radius=9; onlyForPlayer=0; showWindow=0; priority=1.5; shortcut="";
            condition="alive this && {!isEngineOn this} && {(this animationSourcePhase 'Canopy_source') < 0.5}";
            statement="this animateSource ['Canopy_source',1]";
        };
        class STB73_VT37X_CanopyClose
        {
            displayName="Close canopy"; displayNameDefault="Close canopy"; position="TaskMarker_1_pos"; radius=9; onlyForPlayer=0; showWindow=0; priority=1.5; shortcut="";
            condition="alive this && {!isEngineOn this} && {(this animationSourcePhase 'Canopy_source') > 0.5}";
            statement="this animateSource ['Canopy_source',0]";
        };
    };
};
