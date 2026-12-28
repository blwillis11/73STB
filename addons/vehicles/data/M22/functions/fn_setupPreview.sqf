/*
 * Draws the mortar coming off the soldier's back and unfolding while ACE's setup bar runs.
 * The real one replaces it when the bar finishes.
 * Seconds from the start: 1.4 base plate lands, 1.7 legs swing out, 2.75 feet land, 2.9 to 3.4 barrel out, 3.05 to 3.5 screen opens.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Position ASL <ARRAY>
 * 2: Direction and up <ARRAY>
 * 3: Speed, more than 1 when the bar is short <NUMBER>
 * 4: The soldier plays our own setup move, so the mortar follows their hands <BOOL>
 */
if (!hasInterface) exitWith {};
params ["_unit", "_pos", "_dirUp", "_speed", ["_inHands", false]];
_unit setVariable ["STB73_setupOver", false];
// The backpack shows again once the mortar has swung clear of the back
_unit setVariable ["STB73_bagUntil", CBA_missionTime + ([1.4, 0.65] select _inHands) / _speed];
[true] call STB73_fnc_wearMortar;

[{
    params ["_unit", "_pos", "_dirUp", "_speed", "_inHands"];
    if (isNull _unit || {_unit getVariable ["STB73_setupOver", true]}) exitWith {};

    private _shown = createSimpleObject ["STB73_M22_Hooligan", _pos, true];
    _unit disableCollisionWith _shown;
    STB73_drawnMortars = [_shown];
    private _ground = [_pos, _dirUp select 0, _dirUp select 1];
    private _path = ["setup"] call STB73_fnc_carryPath;
    // [animation, starts, ends, value set up, value folded]
    private _parts = [
        ["fold_legs_up", 1.7, 2.45, 0.2045, 0.682], ["fold_foot_l", 1.7, 2.45, 0.2045, 0.682], ["fold_foot_r", 1.7, 2.45, 0.2045, 0.682],
        ["fold_legs_low_l", 2.2, 2.75, 0, 0.341], ["fold_legs_low_r", 2.2, 2.75, 0, 0.341],
        ["fold_tube", 2.9, 3.4, 0.7727, 1],
        ["fold_display", 3.05, 3.5, 0, 1]
    ];
    { _shown animate [_x select 0, 1, true]; } forEach _parts;
    { _shown animate [_x, 1, true]; } forEach ((animationNames _shown) select { (toLower _x) find "off_" == 0 });      // no drum yet
    [_shown, _unit, _path, 0, _ground, [1, 0] select _inHands] call STB73_fnc_showCarried;
    // The screen latches 0.19 s into its click
    [{
        params ["_unit", "_shown"];
        if (isNull _shown || {_unit getVariable ["STB73_setupOver", true]}) exitWith {};
        playSound3D ["z\73STB\addons\vehicles\data\M22\sounds\m22_display_click.ogg", objNull, false, getPosASL _shown, 1, 1, 20, 0, true];
    }, [_unit, _shown], ([3.3, 1.9] select !_inHands) / _speed] call CBA_fnc_waitAndExecute;

    [{
        params ["_args", "_handle"];
        _args params ["_unit", "_shown", "_parts", "_speed", "_start", "_overAt", "_path", "_ground", "_inHands"];
        private _time = CBA_missionTime - _start;
        if (_overAt < 0 && {isNull _unit || {!alive _unit} || {_unit getVariable ["STB73_setupOver", true]} || {_time > 60}}) then {
            _overAt = _time;
            _args set [5, _overAt];
        };
        // stays a moment longer so there is no gap before the real mortar shows
        if (_overAt >= 0 && {_time > _overAt + 0.1}) exitWith {
            deleteVehicle _shown;
            _handle call CBA_fnc_removePerFrameHandler;
        };
        private _now = _time * _speed;
        if (_inHands && {_now < 1.5} && {_overAt < 0}) then {
            [_shown, _unit, _path, _now / 1.4, _ground, linearConversion [0.95, 1.4, _now, 0, 1, true]] call STB73_fnc_showCarried;
        };
        {
            _x params ["_name", "_from", "_to", "_open", "_folded"];
            private _part = (_now - _from) / (_to - _from) max 0 min 1;
            _shown animate [_name, _folded + (_open - _folded) * _part * _part * (3 - 2 * _part), true];
        } forEach _parts;
    }, 0, [_unit, _shown, _parts, _speed, CBA_missionTime - ([1.4 / _speed, 0] select _inHands), -1, _path, _ground, _inHands]] call CBA_fnc_addPerFrameHandler;
}, [_unit, _pos, _dirUp, _speed, _inHands], [1.4 / _speed, 0] select _inHands] call CBA_fnc_waitAndExecute;
