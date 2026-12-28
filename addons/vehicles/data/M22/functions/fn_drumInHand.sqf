/*
 * Draws the loose drum in the soldier's left hand during our loading and swapping moves. Runs on every machine.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Move, see STB73_fnc_drumPath <STRING>
 * 2: Speed <NUMBER>
 * 3: Mortar being loaded <OBJECT> (default: objNull)
 */
if (!hasInterface) exitWith {};
params ["_unit", "_kind", "_speed", ["_mortar", objNull]];
([_kind] call STB73_fnc_drumPath) params ["_from", "_to", "_path"];
if (isNull _unit || {_path isEqualTo []}) exitWith {};

// A newer move takes over from an older one
private _id = (_unit getVariable ["STB73_drumId", 0]) + 1;
_unit setVariable ["STB73_drumId", _id];
_unit setVariable ["STB73_drumOver", -1];
private _onLauncher = _kind find "reload_" == 0;
// Once seated it is drawn until the real one shows
private _until = switch (true) do {
    case (_kind == "load"): { 60 };
    case (_onLauncher): { 4 };
    default { _to };
};

[{
    params ["_args", "_handle"];
    _args params ["_unit", "_id", "_onLauncher", "_speed", "_mortar", "_from", "_to", "_until", "_path", "_start", "_drum"];
    private _now = (CBA_missionTime - _start) * _speed;
    private _over = _unit getVariable ["STB73_drumOver", -1];
    if (
        isNull _unit || {!alive _unit} || {_now > _until}
        || {(_unit getVariable ["STB73_drumId", 0]) != _id}
        || {_over >= 0 && {CBA_missionTime > _over}}
        || {_onLauncher && {currentWeapon _unit != "STB73_M22_Hooligan_Shoulder"}}
    ) exitWith {
        deleteVehicle _drum;
        _handle call CBA_fnc_removePerFrameHandler;
    };
    if (_now < _from) exitWith {};
    if (isNull _drum) then {
        _drum = createSimpleObject ["\z\73STB\addons\vehicles\data\M22\stb73_mortar60_drum.p3d", getPosASL _unit, true];
        _unit disableCollisionWith _drum;
        _args set [10, _drum];
    };

    private _part = (_now - _from) / (_to - _from);
    if (_onLauncher) exitWith { [_drum, _unit, _path, _part] call STB73_fnc_showOnLauncher; };
    // The seat on the mortar itself, for slopes and a soldier who is not standing exactly right
    private _seat = [];
    if (!isNull _mortar) then {
        _seat = [_mortar modelToWorldVisualWorld [0, -0.0255, 0.229], _mortar vectorModelToWorldVisual [0, -0.9659, 0.2588], _mortar vectorModelToWorldVisual [0, 0.2588, 0.9659]];
    };
    private _share = 0;
    if (_seat isEqualTo []) then {
        _seat = [getPosASL _unit, [0, 1, 0], [0, 0, 1]];
    } else {
        _share = [linearConversion [0.6, 1, _part, 0, 1, true], linearConversion [0, 0.4, _part, 1, 0, true]] select (_until < 60);
    };
    [_drum, _unit, _path, _part, _seat, _share] call STB73_fnc_showCarried;
}, 0, [_unit, _id, _onLauncher, _speed, _mortar, _from, _to, _until, _path, CBA_missionTime, objNull]] call CBA_fnc_addPerFrameHandler;
