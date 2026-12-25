if (!hasInterface) exitWith {};

STB73_tcpHud_visible = true;

// Unbound by default
["73rd Aux Mod", "STB73_tcpHud_toggle", ["Toggle TCP HUD squad list", "Show or hide the squad list on the VISR."], {
    STB73_tcpHud_visible = !STB73_tcpHud_visible;
    true
}, {}] call CBA_fnc_addKeybind;

// Everything runs on the player's own machine from values ACE already shares: no network traffic
["CBA_settingsInitialized", {
    [{call STB73_tcpHud_fnc_update}, 0.25] call CBA_fnc_addPerFrameHandler;
}] call CBA_fnc_addEventHandler;
