/*
 * Draws the packed mortar between the soldier's back and hands while they swap it to or from the shoulder.
 * The launcher itself only shows while it is in the hands. Runs on every machine.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Move, "shoulder" or "packed", or "" to stop <STRING>
 */
if (!hasInterface) exitWith {};
params ["_unit", "_kind"];
if (isNull _unit) exitWith {};

// A newer move, or a cancelled one, takes over from an older one
private _id = (_unit getVariable ["STB73_carryId", 0]) + 1;
_unit setVariable ["STB73_carryId", _id];
if (_kind == "") exitWith {
    _unit setVariable ["STB73_moveDraws", -1];
    [true] call STB73_fnc_wearMortar;
};

// To the shoulder: off the back until the launcher shows in the hands. To packed: from where the folded launcher disappears
([[1.3, 3], [0, 2.2]] select (_kind == "shoulder")) params ["_from", "_to"];
_unit setVariable ["STB73_moveDraws", CBA_missionTime + _to + 0.2];

[{
    params ["_args", "_handle"];
    _args params ["_unit", "_id", "_from", "_to", "_path", "_start", "_shown"];
    private _now = CBA_missionTime - _start;
    private _newer = !isNull _unit && {(_unit getVariable ["STB73_carryId", 0]) != _id};
    if (isNull _unit || {!alive _unit} || {_newer} || {_now > _to + 0.05}) exitWith {
        _handle call CBA_fnc_removePerFrameHandler;
        if (!isNull _unit && {!_newer}) then {
            // On the back again, or in the hands
            _unit setVariable ["STB73_moveDraws", -1];
            [true] call STB73_fnc_wearMortar;
        };
        deleteVehicle _shown;
    };
    if (_now < _from) exitWith {};
    if (isNull _shown) then {
        _shown = createSimpleObject ["\z\73STB\addons\vehicles\data\M22\stb73_mortar60_worn.p3d", getPosASL _unit, true];
        _unit disableCollisionWith _shown;
        _args set [6, _shown];
    };
    [_shown, _unit, _path, (_now - _from) / (_to - _from), [getPosASL _unit, [0, 1, 0], [0, 0, 1]], 0] call STB73_fnc_showCarried;
}, 0, [_unit, _id, _from, _to, [_kind] call STB73_fnc_carryPath, CBA_missionTime, objNull]] call CBA_fnc_addPerFrameHandler;
[false] call STB73_fnc_wearMortar;
