/*
 * ACE's own pick up, with the mortar folding while the bar runs.
 * Seconds from the start: 0.1 screen folds, 0.3 drum off, 0.5 legs shorten, 2.0 legs latch, 2.2 to 2.7 barrel back, 2.8 lifted, 4.0 on the soldier's back.
 *
 * Arguments:
 * 0: Mortar <OBJECT>
 * 1: Unit <OBJECT>
 */
params ["_mortar", "_unit"];

[_mortar, _unit] call ace_csw_fnc_assemble_pickupWeapon;

[{ !isNull (uiNamespace getVariable ["ace_common_dlgProgress", displayNull]) }, {
    params ["_mortar", "_unit"];
    private _bar = uiNamespace getVariable ["ace_common_dlgProgress", displayNull];
    private _time = getNumber (configFile >> "CfgWeapons" >> "STB73_M22_Hooligan_Carry" >> "ace_csw" >> "pickupTime") * (missionNamespace getVariable ["ace_csw_progressBarTimeCoefficent", 1]);
    private _speed = 1 max (4 / (_time max 0.1));
    // Our own move only fits from behind the mortar
    private _near = [_unit, _mortar] call STB73_fnc_stepIn;
    private _inHands = [_unit, true, _time, false, ["", "pack"] select _near, _speed] call STB73_fnc_soldierWork;
    _mortar setVariable ["STB73_packing", true, true];

    [{
        params ["_mortar", "_bar", "_speed"];
        if (!isNull _bar && {alive _mortar}) then { _mortar animateSource ["screen", 1, _speed]; };
    }, [_mortar, _bar, _speed], 0.1 / _speed] call CBA_fnc_waitAndExecute;
    [{
        params ["_mortar", "_bar"];
        if (!isNull _bar && {alive _mortar}) then { playSound3D ["z\73STB\addons\vehicles\data\M22\sounds\m22_display_click.ogg", objNull, false, getPosASL _mortar, 1, 1, 20]; };
    }, [_mortar, _bar], 0.36 / _speed] call CBA_fnc_waitAndExecute;
    [{
        params ["_mortar", "_bar"];
        if (!isNull _bar && {alive _mortar}) then { _mortar animateSource ["drum_off", 1, true]; };
    }, [_mortar, _bar], 0.3 / _speed] call CBA_fnc_waitAndExecute;
    if (_inHands) then {
        [{
            params ["_mortar", "_bar", "_speed", "_unit"];
            if (!isNull _bar && {alive _mortar}) then { ["STB73_m22_packLift", [_unit, _mortar, _speed]] call CBA_fnc_globalEvent; };
        }, [_mortar, _bar, _speed, _unit], 2.8 / _speed] call CBA_fnc_waitAndExecute;
    };

    [{
        params ["_mortar", "_bar", "_speed", "_unit"];
        if (isNull _bar || {!alive _mortar}) exitWith {};
        _mortar animateSource ["fold", 1, _speed];
        // Runs on a little after the bar, as the mortar settles on the soldier's back
        ["STB73_m22_sound", [_unit, "m22_pack_up.ogg", getPosASL _mortar, 2.1]] call CBA_fnc_globalEvent;
    }, [_mortar, _bar, _speed, _unit], 0.5 / _speed] call CBA_fnc_waitAndExecute;

    [{ isNull (_this select 1) }, {
        params ["_mortar", "", "_unit", "_start", "_time"];
        ["STB73_m22_packEnd", [_unit]] call CBA_fnc_globalEvent;
        // The drum shows again once the barrel is back out
        [{ if (alive _this) then { _this setVariable ["STB73_packing", false, true]; }; }, _mortar, 1.6] call CBA_fnc_waitAndExecute;
        // Judged by the bar: the mortar itself can take a moment to go when another machine owns it
        private _finished = alive _unit && {CBA_missionTime - _start >= _time - 0.25};
        if (!_finished) then {
            if (alive _mortar) then { _mortar animateSource ["fold", 0, 1.5]; _mortar animateSource ["screen", 0, 1]; };
            ["STB73_m22_soundStop", [_unit]] call CBA_fnc_globalEvent;
        } else {
            // Just in case it was not picked up after all
            [{ if (alive _this) then { _this animateSource ["fold", 0, 1.5]; _this animateSource ["screen", 0, 1]; }; }, _mortar, 5] call CBA_fnc_waitAndExecute;
        };
        [_unit, false, _finished] call STB73_fnc_soldierWork;
    }, [_mortar, _bar, _unit, CBA_missionTime, _time]] call CBA_fnc_waitUntilAndExecute;
}, [_mortar, _unit], 1] call CBA_fnc_waitUntilAndExecute;
