/*
 * Moves the soldier back from the mortar once they stop loading or unloading it, for both the M22 and the M23. Takes 0.5 s.
 * Left where they worked, their hands are at the muzzle, and a shell fired after the barrel swings round could hit them.
 * Does nothing if they have already moved off, or if there is no clear, level enough ground behind them.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Mortar <OBJECT>
 */
params ["_unit", "_mortar"];

if (!alive _unit || {!alive _mortar} || {!isNull objectParent _unit} || {!(stance _unit in ["STAND", "CROUCH"])}) exitWith {};
private _from = getPosASL _unit;
private _center = getPosASL _mortar;
private _distance = _from distance2D _center;
if (_distance > 1.2 || {_distance < 0.1}) exitWith {};

// 1.6 m is clear of the muzzle, and far enough for the mortar to be solid to them again, see STB73_fnc_stepIn
private _away = (_from vectorDiff _center) vectorMultiply (1.6 / _distance);
private _to = [(_center select 0) + (_away select 0), (_center select 1) + (_away select 1), _from select 2];
private _hit = lineIntersectsSurfaces [_to vectorAdd [0, 0, 1], _to vectorAdd [0, 0, -1], _unit, _mortar, true, 1, "ROADWAY", "FIRE"];
if (_hit isEqualTo []) exitWith {};
_to = _hit select 0 select 0;
if (abs ((_to select 2) - (_from select 2)) > 0.4) exitWith {};
if (lineIntersects [_from vectorAdd [0, 0, 0.9], _to vectorAdd [0, 0, 0.9], _unit, _mortar]) exitWith {};

[{
    params ["_args", "_handle"];
    _args params ["_unit", "_from", "_to", "_start"];
    private _part = ((CBA_missionTime - _start) / 0.5) min 1;
    if (!alive _unit || {!isNull objectParent _unit}) exitWith { _handle call CBA_fnc_removePerFrameHandler; };
    _unit setPosASL (vectorLinearConversion [0, 1, _part * _part * (3 - 2 * _part), _from, _to]);
    if (_part >= 1) then { _handle call CBA_fnc_removePerFrameHandler; };
}, 0, [_unit, _from, _to, CBA_missionTime]] call CBA_fnc_addPerFrameHandler;
