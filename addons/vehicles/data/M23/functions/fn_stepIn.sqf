/*
 * Moves the soldier the last bit to the gunner's side of the mortar, so their hands meet it. Takes 0.35 s.
 * Only for a soldier already behind the mortar with nothing in the way. Anyone else packs it from where they are.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Mortar <OBJECT>
 * 2: How far behind the mortar our move kneels <NUMBER>
 *
 * Return Value:
 * Will be in place <BOOL>
 */
params ["_unit", "_mortar", "_distance"];

private _to = _mortar modelToWorldWorld [0, -_distance, 0];
private _from = getPosASL _unit;
private _dirTo = getDir _mortar;
private _side = (_mortar getRelDir _unit) - 180;
if (abs _side > 75 || {_from distance2D _to > 2.2} || {!(stance _unit in ["STAND", "CROUCH"])}) exitWith { false };

private _hit = lineIntersectsSurfaces [_to vectorAdd [0, 0, 1], _to vectorAdd [0, 0, -1], _unit, _mortar, true, 1, "ROADWAY", "FIRE"];
if (_hit isEqualTo []) exitWith { false };
_to = _hit select 0 select 0;
if (abs ((_to select 2) - (_from select 2)) > 0.4) exitWith { false };
if (lineIntersects [_from vectorAdd [0, 0, 0.9], _to vectorAdd [0, 0, 0.9], _unit, _mortar]) exitWith { false };

// On a steep slope the soldier ends up partly inside the mortar, and Arma would throw them clear of it
_unit disableCollisionWith _mortar;

private _dirFrom = getDir _unit;
private _turn = ((_dirTo - _dirFrom + 540) mod 360) - 180;
[{
    params ["_args", "_handle"];
    _args params ["_unit", "_from", "_to", "_dirFrom", "_turn", "_start"];
    private _part = ((CBA_missionTime - _start) / 0.35) min 1;
    if (!alive _unit || {!isNull objectParent _unit}) exitWith { _handle call CBA_fnc_removePerFrameHandler; };
    private _eased = _part * _part * (3 - 2 * _part);
    _unit setDir (_dirFrom + _turn * _eased);
    _unit setPosASL (vectorLinearConversion [0, 1, _eased, _from, _to]);
    if (_part >= 1) then { _handle call CBA_fnc_removePerFrameHandler; };
}, 0, [_unit, _from, _to, _dirFrom, _turn, CBA_missionTime]] call CBA_fnc_addPerFrameHandler;

// Solid again only once they have walked clear, or it would throw them as the work ends
[{
    [{
        params ["_unit", "_mortar"];
        isNull _unit || {isNull _mortar} || {isNull objectParent _unit && {_unit distance _mortar > 1.5}}
    }, {
        params ["_unit", "_mortar"];
        if (!isNull _unit && {!isNull _mortar}) then { _unit enableCollisionWith _mortar; };
    }, _this] call CBA_fnc_waitUntilAndExecute;
}, [_unit, _mortar], 0.5] call CBA_fnc_waitAndExecute;
true
