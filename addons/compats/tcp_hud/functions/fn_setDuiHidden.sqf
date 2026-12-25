/*
 * Hides DUI Squad Radar, or restores it if this compat hid it.
 *
 * Arguments: 0: Hide <BOOL>
 * Return: None
 */
params ["_hide"];

if (_hide isEqualTo STB73_tcpHud_duiHidden || {isNil "diwako_dui_main_toggled_off"}) exitWith {};

// Leave DUI alone if the player already switched it off
if (_hide && {diwako_dui_main_toggled_off}) exitWith {};

STB73_tcpHud_duiHidden = _hide;
diwako_dui_main_toggled_off = _hide;
["diwako_dui_main_hudToggled", [_hide]] call CBA_fnc_localEvent;
