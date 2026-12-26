// Keeps the dress uniform up to date. Runs on every machine, fn_dressUpdate only works on local units
// and sets its textures globally, so other players and players who join later see them too.

// --- One frame later, so loadouts from the mission are on the unit and TCP has done its own decals
["CAManBase", "initPost", {
	params ["_unit"];
	if (!local _unit) exitWith {};
	[{_this call STB73_fnc_dressUpdate}, [_unit]] call CBA_fnc_execNextFrame;
}, true, [], true] call CBA_fnc_addClassEventHandler;

["CAManBase", "SlotItemChanged", {
	params ["_unit", "", "_slot", "_assigned"];
	if !(_slot in [605, 801]) exitWith {};    // headgear and uniform
	if (!_assigned || {!local _unit}) exitWith {};
	[{_this call STB73_fnc_dressUpdate}, [_unit]] call CBA_fnc_execNextFrame;
}] call CBA_fnc_addClassEventHandler;

if !(hasInterface) exitWith {};

// --- Saved loadouts do not trigger SlotItemChanged
["loadout", {
	params ["_unit"];
	[_unit] call STB73_fnc_dressUpdate;
}, true] call CBA_fnc_addPlayerEventHandler;

// --- Name, branch, rank or font changed in the TCP addon settings
["CBA_SettingChanged", {
	params ["_setting"];
	if ((toUpper _setting) find "TCP_RANKS_" != 0) exitWith {};
	[{[player] call STB73_fnc_dressUpdate}] call CBA_fnc_execNextFrame;
}] call CBA_fnc_addEventHandler;
