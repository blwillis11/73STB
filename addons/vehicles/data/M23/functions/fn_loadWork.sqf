/*
 * ACE's own loading or unloading, with the soldier's move and the round in their hand while the bar runs.
 *
 * Arguments:
 * 0: What ACE gives its own action: mortar, unit, details <ARRAY>
 * 1: Loading, false for unloading <BOOL>
 */
params ["_args", "_loading"];
_args params ["_mortar", "_unit"];
if (_loading) then { _args call STB73_M23_aceLoad; } else { _args call STB73_M23_aceUnload; };

[{ !isNull (uiNamespace getVariable ["ace_common_dlgProgress", displayNull]) }, {
    params ["_mortar", "_unit", "_loading"];
    private _bar = uiNamespace getVariable ["ace_common_dlgProgress", displayNull];
    private _time = getNumber (configOf _mortar >> "ace_csw" >> (["ammoUnloadTime", "ammoLoadTime"] select _loading)) * (missionNamespace getVariable ["ace_csw_progressBarTimeCoefficent", 1]);
    private _speed = 1 max (3 / (_time max 0.1));
    private _kind = ["unload", "load"] select _loading;
    // Our own move only fits from behind the mortar
    private _near = [_unit, _mortar, 0.72] call STB73_M23_fnc_stepIn;
    private _inHands = [_unit, true, _time, false, ["", _kind] select _near, _speed] call STB73_M23_fnc_soldierWork;
    private _id = (_unit getVariable ["STB73_M23_workId", 0]) + 1;
    _unit setVariable ["STB73_M23_workId", _id];
    if (_inHands) then { ["STB73_M23_round", [_unit, _kind, _speed, _mortar]] call CBA_fnc_globalEvent; };

    [{ isNull (_this select 1) }, {
        params ["_mortar", "", "_unit", "_start", "_time", "_loading", "_inHands", "_speed", "_id"];
        private _finished = alive _unit && {CBA_missionTime - _start >= _time - 0.25};
        ["STB73_M23_roundEnd", [_unit, [0, 0.05] select _finished]] call CBA_fnc_globalEvent;
        // After dropping a round the soldier still ducks away from the barrel
        [{
            params ["_unit", "_finished", "_id", "_mortar", "_inHands"];
            if ((_unit getVariable ["STB73_M23_workId", 0]) != _id) exitWith {};
            [_unit, false, _finished] call STB73_M23_fnc_soldierWork;
            if (_finished && _inHands) then { [_unit, _mortar] call STB73_fnc_stepBack; };
        }, [_unit, _finished, _id, _mortar, _inHands], [0, 1.1 / _speed] select (_finished && _loading && _inHands)] call CBA_fnc_waitAndExecute;
    }, [_mortar, _bar, _unit, CBA_missionTime, _time, _loading, _inHands, _speed, _id]] call CBA_fnc_waitUntilAndExecute;
}, [_mortar, _unit, _loading], 1] call CBA_fnc_waitUntilAndExecute;
