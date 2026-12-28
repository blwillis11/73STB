/*
 * ACE's own pick up, with the soldier and the mortar working while its bar runs. It opens again if the player stops.
 * Seconds from the start: 0.5 barrel and sight in, 1 to 2.1 legs in, 2.7 lifted, 3.9 on the soldier's back.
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
    private _time = 0.1 max (getNumber (configFile >> "CfgWeapons" >> "STB73_M23_Gurrier_Carry" >> "ace_csw" >> "pickupTime") * (missionNamespace getVariable ["ace_csw_progressBarTimeCoefficent", 1]));
    private _speed = 1 max (4 / _time);
    // Our own move only fits from behind the mortar
    private _near = [_unit, _mortar, 0.8] call STB73_M23_fnc_stepIn;
    private _inHands = [_unit, true, _time, false, ["", "pack"] select _near, _speed] call STB73_M23_fnc_soldierWork;

    [{
        params ["_mortar", "_bar", "_speed", "_unit"];
        if (isNull _bar || {!alive _mortar}) exitWith {};
        _mortar animateSource ["fold", 1, _speed];
        // The legs follow the barrel, so take its elevation out of them as they shorten, before they swing in. Rest is 75 degrees, the scale is fold_aim's in model.cfg
        private _line = (_mortar selectionPosition "usti hlavne") vectorDiff (_mortar selectionPosition "konec hlavne");
        private _elevation = (_line select 2) atan2 (vectorMagnitude [_line select 0, _line select 1, 0]);
        [{
            params ["_mortar", "_bar", "_aim", "_speed"];
            if (!isNull _bar && {alive _mortar}) then { _mortar animateSource ["fold_aim", _aim, _speed]; };
        }, [_mortar, _bar, 0 max ((_elevation - 45) / 43) min 1, _speed], 0.39 / _speed] call CBA_fnc_waitAndExecute;
        ["STB73_M23_workSound", [_unit, "m23_pack.ogg", getPosASL _mortar]] call CBA_fnc_globalEvent;
    }, [_mortar, _bar, _speed, _unit], 0.5 / _speed] call CBA_fnc_waitAndExecute;

    // In the hands from here, or closing its base plate where it stands
    [{
        params ["_mortar", "_bar", "_speed", "_unit", "_inHands"];
        if (isNull _bar || {!alive _mortar}) exitWith {};
        if (_inHands) then {
            ["STB73_M23_packLift", [_unit, _mortar, _speed]] call CBA_fnc_globalEvent;
        } else {
            _mortar animateSource ["petals", 1, _speed];
        };
    }, [_mortar, _bar, _speed, _unit, _inHands], 2.7 / _speed] call CBA_fnc_waitAndExecute;
    if (_inHands) then { ["STB73_M23_packStart", [_unit, 4 / _speed]] call CBA_fnc_globalEvent; };

    [{ isNull (_this select 1) }, {
        params ["_mortar", "", "_unit", "_start", "_time"];
        ["STB73_M23_packEnd", [_unit]] call CBA_fnc_globalEvent;
        private _open = {
            if (!alive _this) exitWith {};
            _this animateSource ["petals", 0];
            _this animateSource ["fold", 0];
            _this animateSource ["fold_aim", 30 / 43];
        };
        // Judged by the bar: the mortar itself can take a moment to go when another machine owns it
        private _finished = alive _unit && {CBA_missionTime - _start >= _time - 0.25};
        if (_finished) then {
            [_open, _mortar, 5] call CBA_fnc_waitAndExecute;        // just in case it was not picked up after all
        } else {
            _mortar call _open;
            ["STB73_M23_workSoundStop", [_unit]] call CBA_fnc_globalEvent;
        };
        [_unit, false, _finished] call STB73_M23_fnc_soldierWork;
    }, [_mortar, _bar, _unit, CBA_missionTime, _time]] call CBA_fnc_waitUntilAndExecute;
}, [_mortar, _unit], 1] call CBA_fnc_waitUntilAndExecute;
