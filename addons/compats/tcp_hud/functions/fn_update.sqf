/*
 * Runs the compat while the VISR is on.
 *
 * Arguments: None
 * Return: None
 */
disableSerialization;

private _display = call STB73_tcpHud_fnc_getVisrDisplay;
if (isNull _display) exitWith {
    STB73_tcpHud_shownHealth = -1; // the bar fills again when the VISR comes back on
    [false] call STB73_tcpHud_fnc_setDuiHidden;
};

[_display] call STB73_tcpHud_fnc_updateTracker;
[_display] call STB73_tcpHud_fnc_updateSquadList;
if (STB73_tcpHud_syncHealth) then {call STB73_tcpHud_fnc_updateHealthbar};

// DUI's names also show on the map, so only hide them there if the VISR shows there too
private _listShown = STB73_tcpHud_enabled && STB73_tcpHud_visible && {!visibleMap || TCP_VISR_SHOWINMAP};
[STB73_tcpHud_hideDui && _listShown] call STB73_tcpHud_fnc_setDuiHidden;
