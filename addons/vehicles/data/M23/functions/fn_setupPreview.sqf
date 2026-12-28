/*
 * Draws the mortar coming off the soldier's back and unfolding while ACE's bar runs. The real one replaces it when the bar finishes.
 * Seconds from the start: 0.4 unclipped, 1.0 to 1.4 base plate opens, 1.5 down, 1.8 legs swing out, 2.8 feet land,
 * 3.05 to 3.65 barrel up, 3.7 to 4.1 sight opens by itself.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Position ASL <ARRAY>
 * 2: Direction and up <ARRAY>
 * 3: Speed, more than 1 when the bar is short <NUMBER>
 * 4: The soldier plays our own move, so the mortar follows their hands <BOOL>
 */
if (!hasInterface) exitWith {};
params ["_unit", "_pos", "_dirUp", "_speed", "_inHands"];
_unit setVariable ["STB73_M23_setupOver", false];
// The back frame stays on, and the backpack hidden, until the work is done
_unit setVariable ["STB73_M23_frameUntil", CBA_missionTime + 5 / _speed];

private _shown = [_pos] call STB73_M23_fnc_drawMortar;
_unit disableCollisionWith _shown;
STB73_M23_drawn = [_shown];
[true] call STB73_M23_fnc_wear;
private _ground = [_pos, _dirUp select 0, _dirUp select 1];
(["setup"] call STB73_M23_fnc_heldPath) params ["", "_down", "_path"];
// [animations, starts, ends, value set up, value folded]. The values are the ranges on "fold" in model.cfg
private _parts = [
    [["fold_petal_1", "fold_petal_2", "fold_petal_3", "fold_petal_4"], 0.98, 1.36, 0, 1],
    [["fold_legs_up", "fold_splay_l", "fold_splay_r", "fold_ankle_l", "fold_ankle_r", "fold_foot_l", "fold_foot_r"], 1.8, 2.45, 0.42, 0.76],
    [["fold_slide_l", "fold_slide_r"], 2.25, 2.8, 0.22, 0.48],
    [["fold_tube"], 3.05, 3.65, 0, 0.3],
    [["fold_sight"], 3.72, 4.1, 0.12, 0.4]
];
// A soldier who lies down does not play our move: the mortar then unfolds where it stands
[_shown, _unit, _path, 0, _ground, [1, 0] select _inHands] call STB73_M23_fnc_showHeld;

[{
    params ["_args", "_handle"];
    _args params ["_unit", "_shown", "_parts", "_speed", "_start", "_overAt", "_path", "_down", "_ground", "_inHands"];
    private _time = CBA_missionTime - _start;
    if (_overAt < 0 && {isNull _unit || {!alive _unit} || {_unit getVariable ["STB73_M23_setupOver", true]} || {_time > 60}}) then {
        _overAt = _time;
        _args set [5, _overAt];
        if (!isNull _unit) then { _unit setVariable ["STB73_M23_frameUntil", CBA_missionTime]; };
    };
    // stays a moment longer so there is no gap before the real mortar shows
    if (isNull _shown || {_overAt >= 0 && {_time > _overAt + 0.1}}) exitWith {
        deleteVehicle _shown;
        _handle call CBA_fnc_removePerFrameHandler;
    };
    private _now = [_unit, _time * _speed] call STB73_M23_fnc_moveClock;
    if (_inHands && {_now < _down + 0.1} && {_overAt < 0}) then {
        [_shown, _unit, _path, _now / _down, _ground, linearConversion [1, _down, _now, 0, 1, true]] call STB73_M23_fnc_showHeld;
    };
    {
        _x params ["_names", "_from", "_to", "_open", "_folded"];
        private _part = (_now - _from) / (_to - _from) max 0 min 1;
        private _value = _folded + (_open - _folded) * _part * _part * (3 - 2 * _part);
        { _shown animate [_x, _value, true]; } forEach _names;
    } forEach _parts;
}, 0, [_unit, _shown, _parts, _speed, CBA_missionTime, -1, _path, _down, _ground, _inHands]] call CBA_fnc_addPerFrameHandler;
