/*
 * Runs the compat while the VISR is on.
 *
 * Arguments: None
 * Return: None
 */
disableSerialization;

private _display = call STB73_tcpHud_fnc_getVisrDisplay;
if (isNull _display) exitWith {
    [false] call STB73_tcpHud_fnc_setDuiHidden;
};

[_display] call STB73_tcpHud_fnc_updateTracker;
[_display] call STB73_tcpHud_fnc_updateSquadList;
if (STB73_tcpHud_syncHealth) then {call STB73_tcpHud_fnc_updateHealthbar};
[STB73_tcpHud_hideDui && STB73_tcpHud_enabled && STB73_tcpHud_visible] call STB73_tcpHud_fnc_setDuiHidden;
