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
_unit setVariable ["STB73_packOver", false];

private _pos = _mortar modelToWorldVisualWorld [0, 0, 0];
private _ground = [_pos, vectorDirVisual _mortar, vectorUpVisual _mortar];
private _shown = createSimpleObject ["STB73_M22_Hooligan", _pos, true];
_unit disableCollisionWith _shown;      // or it pushes the soldier along
_mortar disableCollisionWith _shown;
{ _shown animate [_x, 1, true]; } forEach ((animationNames _shown) select { private _name = toLower _x; _name find "fold_" == 0 || {_name find "off_" == 0} });
private _path = ["pack"] call STB73_fnc_carryPath;
[_shown, _unit, _path, 0, _ground, 1] call STB73_fnc_showCarried;
_mortar hideObject true;

[{
    params ["_args", "_handle"];
    _args params ["_unit", "_mortar", "_speed", "_shown", "_path", "_ground", "_start"];
    private _time = CBA_missionTime - _start;
    if (isNull _unit || {!alive _unit} || {_unit getVariable ["STB73_packOver", true]} || {_time > 10}) exitWith {
        deleteVehicle _shown;
        if (!isNull _mortar) then { _mortar hideObject false; };
        // Packed: the mortar is in the launcher slot now, or arrives there in a moment. Cancelled: the backpack comes back
        if (!isNull _unit) then { _unit setVariable ["STB73_bagUntil", CBA_missionTime + 0.3]; [true] call STB73_fnc_wearMortar; };
        _handle call CBA_fnc_removePerFrameHandler;
    };
    private _now = _time * _speed;
    // The mortar reaches the back: the backpack makes room
    if (_now > 0.85) then { _unit setVariable ["STB73_bagUntil", CBA_missionTime + 0.5]; };
    [_shown, _unit, _path, _now / 1.4, _ground, linearConversion [0, 0.4, _now, 1, 0, true]] call STB73_fnc_showCarried;
}, 0, [_unit, _mortar, _speed, _shown, _path, _ground, CBA_missionTime]] call CBA_fnc_addPerFrameHandler;
