/*
	Gunner: hold the sight and gun on the spot (or vehicle) in the middle of the sight. Press again to free it.

	_this select 0: OBJECT - aircraft
	_this select 1: ARRAY - turret path
*/
params ["_vic", ["_turret", [0]]];
private _locked = _vic lockedCameraTo _turret;
if (!isNil "_locked" && {!(_locked isEqualTo objNull)}) exitWith {
	_vic lockCameraTo [objNull, _turret];
	_vic setVariable ["STB73_SightLocked", false, true];
	playSound "ClickSoft";
};
private _start = AGLToASL positionCameraToWorld [0, 0, 0];
private _dir = _start vectorFromTo AGLToASL positionCameraToWorld [0, 0, 100];
private _hit = lineIntersectsSurfaces [_start vectorAdd (_dir vectorMultiply 3), _start vectorAdd (_dir vectorMultiply 6000), _vic, player, true, 1, "GEOM", "NONE"];
if (_hit isEqualTo []) exitWith {hint "NO GROUND IN SIGHT TO LOCK"};
(_hit select 0) params ["_pos", "", "_obj"];
private _target = [_pos, _obj] select (!isNull _obj && {_obj isKindOf "AllVehicles"});
_vic lockCameraTo [_target, _turret];
_vic setVariable ["STB73_SightLocked", true, true];
playSound "ClickSoft";
