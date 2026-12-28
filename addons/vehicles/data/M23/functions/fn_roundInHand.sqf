/*
 * Draws the round in the soldier's right hand while they load or unload. Runs on every machine.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Move, "load" or "unload" <STRING>
 * 2: Speed <NUMBER>
 * 3: Mortar <OBJECT>
 */
if (!hasInterface) exitWith {};
params ["_unit", "_kind", "_speed", "_mortar"];
([_kind] call STB73_M23_fnc_heldPath) params ["_from", "_to", "_path"];
if (isNull _unit || {isNull _mortar}) exitWith {};
_unit setVariable ["STB73_M23_roundOver", -1];
private _id = (_unit getVariable ["STB73_M23_roundId", 0]) + 1;
_unit setVariable ["STB73_M23_roundId", _id];

[{
    params ["_args", "_handle"];
    _args params ["_unit", "_id", "_loading", "_speed", "_mortar", "_from", "_to", "_path", "_start", "_round"];
    private _now = [_unit, (CBA_missionTime - _start) * _speed] call STB73_M23_fnc_moveClock;
    private _over = _unit getVariable ["STB73_M23_roundOver", -1];
    if (
        isNull _unit || {!alive _unit} || {isNull _mortar} || {_now > _to + 1}
        || {!_loading && {_now > _to}}
        || {(_unit getVariable ["STB73_M23_roundId", 0]) != _id}
        || {_over >= 0 && {CBA_missionTime > _over}}
    ) exitWith {
        deleteVehicle _round;
        _handle call CBA_fnc_removePerFrameHandler;
    };
    if (_now < _from) exitWith {};
    if (isNull _round) then {
        _round = createSimpleObject ["\z\73STB\addons\vehicles\data\M23\stb73_m23_round.p3d", getPosASL _unit, true];
        _unit disableCollisionWith _round;
        _args set [9, _round];
    };
    // Over the real muzzle, wherever the barrel points: STB73_M23_overMuzzle is where the hand lets go
    private _muzzle = _mortar selectionPosition ["usti hlavne", "Memory"];
    private _line = vectorNormalized (_muzzle vectorDiff (_mortar selectionPosition ["konec hlavne", "Memory"]));
    private _side = vectorNormalized (_line vectorCrossProduct [1, 0, 0]);
    private _part = (_now - _from) / (_to - _from);
    private _seat = [
        _mortar modelToWorldVisualWorld (_muzzle vectorAdd (_line vectorMultiply STB73_M23_overMuzzle)),
        _mortar vectorModelToWorldVisual _side, _mortar vectorModelToWorldVisual [-1, 0, 0]
    ];
    private _share = [linearConversion [0, 0.35, _part, 1, 0, true], linearConversion [0.55, 0.95, _part, 0, 1, true]] select _loading;
    [_round, _unit, _path, _part, _seat, _share] call STB73_M23_fnc_showHeld;
}, 0, [_unit, _id, _kind == "load", _speed, _mortar, _from, _to, _path, CBA_missionTime, objNull]] call CBA_fnc_addPerFrameHandler;
