/*
 * Shows the drum in the soldier's hand and plays its sound when they reload the Hooligan on their shoulder.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Gesture <STRING>
 */
params ["_unit", "_gesture"];
if (!hasInterface || {currentWeapon _unit != "STB73_M22_Hooligan_Shoulder"}) exitWith {};

_gesture = toLowerANSI _gesture;
private _kind = switch (true) do {
    case (_gesture == "stb73_gesturereloadm22kneel"): { "reload_knl" };
    case (_gesture == "stb73_gesturereloadm22"): { "reload_erc" };
    case ("gesturereloadrpg7" in _gesture): { "" };       // prone keeps the base game's move
    default { "none" };
};
if (_kind == "none") exitWith {};
if (_kind != "") then { [_unit, _kind, 1] call STB73_fnc_drumInHand; };
// Seats at 1.95 s, and clunks 0.13 s into the sound
[{
    params ["_unit"];
    if (alive _unit && {currentWeapon _unit == "STB73_M22_Hooligan_Shoulder"}) then {
        playSound3D ["z\73STB\addons\vehicles\data\M22\sounds\m22_load_round.ogg", objNull, false, getPosASL _unit vectorAdd [0, 0, 1], 1.5, 1, 30, 0, true];
    };
}, [_unit], 1.82] call CBA_fnc_waitAndExecute;
