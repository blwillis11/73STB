/*
 * Swaps the Hooligan between packed and shoulder mode.
 * The packed mortar cannot hold a drum, so packing puts the drum back in the soldier's kit with its rounds,
 * and shouldering loads a drum: HE before smoke before illumination, and the one with the fewest rounds left.
 * Seconds from the start, to the shoulder: 1.42 drum out of the pouch, 2.05 drum in and the bar ends, 3 aiming.
 * To packed: 0.85 drum out, 0.9 folds, 1.32 drum in the pouch, 3 on the back.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Swap to shoulder mode, false to pack it <BOOL>
 */
params ["_unit", "_toShoulder"];

// HE, smoke, illumination: the order the weapon lists them in
STB73_fnc_nextDrum = {
    params ["_unit"];
    private _order = getArray (configFile >> "CfgWeapons" >> "STB73_M22_Hooligan_Shoulder" >> "magazines");
    private _drums = (magazinesAmmo _unit) select { (_x select 0) in _order && {(_x select 1) > 0} };
    if (_drums isEqualTo []) exitWith { [] };
    _drums = _drums apply { [_order find (_x select 0), _x select 1, _x select 0] };
    _drums sort true;
    _drums select 0
};
// Takes the launcher out of the soldier's hands, and lets our move know what they hold now
STB73_fnc_lowerLauncher = {
    params ["_unit"];
    private _next = [primaryWeapon _unit, handgunWeapon _unit] select { _x != "" };
    if (_next isNotEqualTo []) then { _unit selectWeapon (_next select 0); };
    private _work = _unit getVariable ["STB73_work", []];
    if (_work isNotEqualTo []) then {
        private _hands = if (_next isEqualTo []) then { "Wnon" } else { ["Wpst", "Wrfl"] select ((_next select 0) == primaryWeapon _unit) };
        _unit setVariable ["STB73_work", [_hands, _work select 1]];
    };
};
STB73_fnc_drumToKit = {
    params ["_unit"];
    private _drum = ((getUnitLoadout _unit) param [1, []]) param [4, []];
    if (_drum isEqualTo []) exitWith {};
    _unit removeSecondaryWeaponItem (_drum select 0);
    // Same ACE function that packing uses: into the kit, or on the ground if it does not fit
    if (_drum param [1, 0] > 0) then { [_unit, _drum select 0, _drum select 1] call ace_csw_fnc_reload_handleReturnAmmo; };
};

private _inHands = [_unit, true, 3, false, ["packed", "shoulder"] select _toShoulder, 1] call STB73_fnc_soldierWork;
private _job = (_unit getVariable ["STB73_swapJob", 0]) + 1;
_unit setVariable ["STB73_swapJob", _job];

private _hasDrum = if (_toShoulder) then { ([_unit] call STB73_fnc_nextDrum) isNotEqualTo [] } else { secondaryWeaponMagazine _unit isNotEqualTo [] };
if (_inHands) then { ["STB73_m22_swap", [_unit, ["packed", "shoulder"] select _toShoulder]] call CBA_fnc_globalEvent; };
if (_inHands && _hasDrum) then { ["STB73_m22_drum", [_unit, ["packed", "shoulder"] select _toShoulder, 1]] call CBA_fnc_globalEvent; };
if (_hasDrum) then {
    [{
        params ["_unit", "_job"];
        if ((_unit getVariable ["STB73_swapJob", 0]) != _job) exitWith {};
        ["STB73_m22_sound", [_unit, "m22_load_round.ogg", getPosASL _unit vectorAdd [0, 0, 1], 1.5]] call CBA_fnc_globalEvent;
    }, [_unit, _job], [0.72, [0.8, 1.92] select _inHands] select _toShoulder] call CBA_fnc_waitAndExecute;
};

if (!_toShoulder) then {
    [{
        params ["_unit", "_job"];
        if ((_unit getVariable ["STB73_swapJob", 0]) != _job) exitWith {};
        [_unit] call STB73_fnc_drumToKit;
        [_unit] call STB73_fnc_lowerLauncher;
        // The grips, sight and screen fold by themselves as the mortar leaves the soldier's hands
        playSound3D ["z\73STB\addons\vehicles\data\M22\sounds\m22_grip_fold.ogg", objNull, false, getPosASL _unit, 1.5, 1, 25];
    }, [_unit, _job], 0.87] call CBA_fnc_waitAndExecute;
};

private _onFinish = {
    (_this select 0) params ["_unit", "_toShoulder", "_inHands", "_job"];
    private _to = ["STB73_M22_Hooligan_Carry", "STB73_M22_Hooligan_Shoulder"] select _toShoulder;

    if (!_toShoulder) exitWith {
        _unit setVariable ["STB73_swapJob", _job + 1];
        [_unit] call STB73_fnc_drumToKit;       // nothing to do if it is out already
        _unit removeWeaponGlobal secondaryWeapon _unit;
        [_unit, _to] call CBA_fnc_addWeaponWithoutItems;
        // The engine may pick the packed mortar up as the current weapon; it is only carried
        if (currentWeapon _unit == _to) then { [_unit] call STB73_fnc_lowerLauncher; };
        [_unit, false, true] call STB73_fnc_soldierWork;
    };

    private _drum = [_unit] call STB73_fnc_nextDrum;
    _unit removeWeaponGlobal secondaryWeapon _unit;
    [_unit, _to] call CBA_fnc_addWeaponWithoutItems;
    if (_drum isNotEqualTo []) then {
        _drum params ["", "_rounds", "_class"];
        if ([_unit, _class, _rounds] call CBA_fnc_removeMagazine) then { _unit addWeaponItem [_to, [_class, _rounds], true]; };
    };

    // Raise it once the engine knows about the new weapon
    [{
        params ["_unit", "_to", "_inHands"];
        if (secondaryWeapon _unit != _to) exitWith {};
        _unit selectWeapon _to;
        private _work = _unit getVariable ["STB73_work", []];
        if (_work isNotEqualTo []) then { _unit setVariable ["STB73_work", ["Wlnr", _work select 1]]; };
        // The grips, sight and screen fold out by themselves as it comes up
        playSound3D ["z\73STB\addons\vehicles\data\M22\sounds\m22_grip_fold.ogg", objNull, false, getPosASL _unit, 1.5, 1, 25];
    }, [_unit, _to, _inHands], [0.3, 0.02] select _inHands] call CBA_fnc_waitAndExecute;
    // The move carries on for 0.95 s after the bar, bringing it up to the shoulder
    [{
        params ["_unit", "_job"];
        if ((_unit getVariable ["STB73_swapJob", 0]) != _job) exitWith {};
        _unit setVariable ["STB73_swapJob", _job + 1];
        [_unit, false, true] call STB73_fnc_soldierWork;
    }, [_unit, _job], 0.95] call CBA_fnc_waitAndExecute;
};

private _onFail = {
    (_this select 0) params ["_unit", "", "", "_job"];
    _unit setVariable ["STB73_swapJob", _job + 1];
    ["STB73_m22_drumEnd", [_unit, 0]] call CBA_fnc_globalEvent;
    ["STB73_m22_swap", [_unit, ""]] call CBA_fnc_globalEvent;
    ["STB73_m22_soundStop", [_unit]] call CBA_fnc_globalEvent;
    [_unit, false, false] call STB73_fnc_soldierWork;
};

private _condition = { [_this select 0 select 0, _this select 0 select 1] call STB73_fnc_canSwapShoulder };
private _title = ["Packing the Hooligan...", "Ignoring the warning label..."] select _toShoulder;
private _time = [[2, 1] select _toShoulder, [3, 2.05] select _toShoulder] select _inHands;
[_time, [_unit, _toShoulder, _inHands, _job], _onFinish, _onFail, _title, _condition] call ace_common_fnc_progressBar;
