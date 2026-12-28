/*
 * Draws the folded mortar going from the ground onto the soldier's back at the end of packing.
 * The real one is hidden on this machine until ACE takes it away, and comes back if packing is cancelled.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Mortar <OBJECT>
 * 2: Speed <NUMBER>
 */
if (!hasInterface) exitWith {};
params ["_unit", "_mortar", "_speed"];
if (isNull _mortar || {isNull _unit}) exitWith {};
_unit setVariable ["STB73_M23_packOver", false];

private _pos = _mortar modelToWorldVisualWorld [0, 0, 0];
private _ground = [_pos, vectorDirVisual _mortar, vectorUpVisual _mortar];
private _shown = [_pos] call STB73_M23_fnc_drawMortar;
// A mortar packed at another aim straightens up as it lifts. These parts follow the aim, and the undo_ ones the legs' setting, see model.cfg
private _aims = [["mainturret"], ["maingun", "legs_turn"], ["undo_"]] apply {
    private _starts = _x;
    (animationNames _shown) select { private _name = toLower _x; _starts findIf { _name find _x == 0 } >= 0 }
};
_aims = [
    [_aims select 0, _mortar animationPhase "MainTurret", 0],
    [_aims select 1, _mortar animationPhase "MainGun", 0],
    [_aims select 2, _mortar animationSourcePhase "fold_aim", 30 / 43]
] select { abs ((_x select 1) - (_x select 2)) > 0.01 };
{ _x params ["_names", "_was"]; { _shown animate [_x, _was, true]; } forEach _names; } forEach _aims;
// The base plate is still open when it lifts
{ _shown animate [_x, 0, true]; } forEach ["fold_petal_1", "fold_petal_2", "fold_petal_3", "fold_petal_4"];
_unit disableCollisionWith _shown;      // or it pushes the soldier along
_mortar disableCollisionWith _shown;
(["pack"] call STB73_M23_fnc_heldPath) params ["_from", "_to", "_path"];
private _length = _to - _from;
[_shown, _unit, _path, 0, _ground, 1] call STB73_M23_fnc_showHeld;
_mortar hideObject true;

[{
    params ["_args", "_handle"];
    _args params ["_unit", "_mortar", "_speed", "_shown", "_path", "_ground", "_start", "_length", "_aims", "_from"];
    private _time = CBA_missionTime - _start;
    if (isNull _unit || {!alive _unit} || {_unit getVariable ["STB73_M23_packOver", true]} || {_time > 10}) exitWith {
        deleteVehicle _shown;
        if (!isNull _mortar) then { _mortar hideObject false; };
        // Packed: the mortar is in the launcher slot now, or arrives there in a moment. Cancelled: the backpack comes back
        if (!isNull _unit) then { _unit setVariable ["STB73_M23_frameUntil", CBA_missionTime + 0.3]; };
        _handle call CBA_fnc_removePerFrameHandler;
    };
    private _now = 0 max (([_unit, _from + _time * _speed] call STB73_M23_fnc_moveClock) - _from);
    private _part = (_now - 0.15) / 0.42 max 0 min 1;
    { _shown animate [_x, _part * _part * (3 - 2 * _part), true]; } forEach ["fold_petal_1", "fold_petal_2", "fold_petal_3", "fold_petal_4"];
    if (_aims isNotEqualTo []) then {
        private _straight = _now / 0.4 min 1;
        { _x params ["_names", "_was", "_rest"]; private _value = _was + (_rest - _was) * _straight; { _shown animate [_x, _value, true]; } forEach _names; } forEach _aims;
        if (_straight == 1) then { _args set [8, []]; };
    };
    [_shown, _unit, _path, _now / _length, _ground, linearConversion [0, 0.4, _now, 1, 0, true]] call STB73_M23_fnc_showHeld;
}, 0, [_unit, _mortar, _speed, _shown, _path, _ground, CBA_missionTime, _length, _aims, _from]] call CBA_fnc_addPerFrameHandler;
