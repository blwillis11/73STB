/*
 * Keeps the drum readout on the mortar's artillery computer up to date.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 */
params ["_map"];

private _display = ctrlParent _map;
private _mortar = _display getVariable ["STB73_mortar", objNull];
if (isNull _mortar) exitWith {};

(weaponState [_mortar, [0]]) params ["", "", "", ["_magazine", ""], ["_ammo", 0]];
private _state = [_magazine, _ammo];
if (_state isEqualTo (_display getVariable ["STB73_drumState", []])) exitWith {};
_display setVariable ["STB73_drumState", _state];

{
    _x ctrlSetBackgroundColor ([[0.03, 0.12, 0.17, 0.9], [0.25, 0.72, 0.95, 1]] select (_forEachIndex < _ammo));
} forEach (_display getVariable ["STB73_lamps", []]);

private _text = if (_ammo > 0) then {
    format ["%1  %2 / 5", toUpper getText (configFile >> "CfgMagazines" >> _magazine >> "displayNameShort"), _ammo]
} else {
    "<t color='#ff9a1f'>DRUM EMPTY</t>"
};
(_display getVariable ["STB73_drumText", controlNull]) ctrlSetStructuredText parseText format ["<t shadow='0' size='0.9' color='#d1f5ff'>%1</t>", _text];
