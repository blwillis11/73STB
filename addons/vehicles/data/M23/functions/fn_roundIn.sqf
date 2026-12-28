/*
 * Drops the round down the barrel, with its sound, once ACE has loaded it.
 *
 * Arguments:
 * 0: Mortar <OBJECT>
 * 1: Turret <ARRAY>
 */
params ["_mortar", "_turret"];
if !(_mortar isKindOf "STB73_M23_Gurrier" && {_mortar turretLocal _turret}) exitWith {};

_mortar animateSource ["round_drop", 0, true];
[{ if (alive _this) then { _this animateSource ["round_drop", 1]; }; }, _mortar] call CBA_fnc_execNextFrame;
["STB73_M23_sound", ["m23_load.ogg", _mortar modelToWorldWorld (_mortar selectionPosition "muzzle_point"), 1.5, 30]] call CBA_fnc_globalEvent;
