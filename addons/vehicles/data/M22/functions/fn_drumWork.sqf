/*
 * ACE's own loading or unloading of the mortar, with the soldier's move and the drum in their hand while the bar runs.
 *
 * Arguments:
 * 0: What ACE gives its own action: mortar, unit, details <ARRAY>
 * 1: Loading, false for unloading <BOOL>
 */
params ["_args", "_loading"];
_args params ["_mortar", "_unit"];

if (_loading) then { _args call STB73_aceLoad; } else { _args call STB73_aceUnload; };

[{ !isNull (uiNamespace getVariable ["ace_common_dlgProgress", displayNull]) }, {
    params ["_mortar", "_unit", "_loading"];
    private _bar = uiNamespace getVariable ["ace_common_dlgProgress", displayNull];
    private _length = [3, 4] select _loading;
    private _time = getNumber (configOf _mortar >> "ace_csw" >> (["ammoUnloadTime", "ammoLoadTime"] select _loading)) * (missionNamespace getVariable ["ace_csw_progressBarTimeCoefficent", 1]);
    private _speed = 1 max (_length / (_time max 0.1));
    private _kind = ["unload", "load"] select _loading;
    // Our own move only fits from behind the mortar
    private _near = [_unit, _mortar] call STB73_fnc_stepIn;
    private _inHands = [_unit, true, _time, false, ["", _kind] select _near, _speed] call STB73_fnc_soldierWork;
    if (_inHands) then { ["STB73_m22_drum", [_unit, _kind, _speed, _mortar]] call CBA_fnc_globalEvent; };

    // The drum clunks 0.13 s into the sound: on as it seats, off as it comes out
    [{
        params ["_mortar", "_unit", "_bar"];
        if (!isNull _bar && {alive _mortar}) then { ["STB73_m22_sound", [_unit, "m22_load_round.ogg", getPosASL _mortar, 1.5]] call CBA_fnc_globalEvent; };
    }, [_mortar, _unit, _bar], ([1.5, 2] select _loading) / _speed - 0.13] call CBA_fnc_waitAndExecute;
    // Coming out, the mortar's own drum goes as the one in the hand shows
    if (!_loading) then {
        [{
            params ["_mortar", "_bar"];
            if (isNull _bar || {!alive _mortar}) exitWith {};
            _mortar setVariable ["STB73_packing", true, true];
            _mortar animateSource ["drum_off", 1, true];
        }, [_mortar, _bar], 1.5 / _speed] call CBA_fnc_waitAndExecute;
    };

    [{ isNull (_this select 1) }, {
        params ["_mortar", "", "_unit", "_start", "_time", "_loading", "_inHands"];
        private _finished = alive _unit && {CBA_missionTime - _start >= _time - 0.25};
        ["STB73_m22_drumEnd", [_unit, [0, 0.4] select _finished]] call CBA_fnc_globalEvent;
        if (!_finished) then { ["STB73_m22_soundStop", [_unit]] call CBA_fnc_globalEvent; };
        // From here the drum shows whenever one is fitted, see STB73_fnc_initMortar
        if (!_loading) then {
            [{ if (alive _this) then { _this setVariable ["STB73_packing", false, true]; }; }, _mortar, [0, 0.5] select _finished] call CBA_fnc_waitAndExecute;
        };
        [_unit, false, _finished] call STB73_fnc_soldierWork;
        if (_finished && _inHands) then { [_unit, _mortar] call STB73_fnc_stepBack; };
    }, [_mortar, _bar, _unit, CBA_missionTime, _time, _loading, _inHands]] call CBA_fnc_waitUntilAndExecute;
}, [_mortar, _unit, _loading], 1] call CBA_fnc_waitUntilAndExecute;
