// Runs once while the game starts, before the main menu opens

// TCP reads this profile value when the menu opens and takes a missing one as "on". Turn it off once per profile,
// so TCP's menu doesn't show first. If the player turns it on in Addon Options, CBA sets it back to on.
if !(profileNamespace getVariable ["STB73_tcpMenuTurnedOff", false]) then {
    profileNamespace setVariable ["TCP_MAINMENU_ENABLED", false];
    profileNamespace setVariable ["STB73_tcpMenuTurnedOff", true];
};

uiNamespace setVariable ["STB73_fnc_menuPictures", compile preprocessFileLineNumbers "\z\73STB\addons\mainmenu\fn_menuPictures.sqf"];
