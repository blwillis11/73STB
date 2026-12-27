/*
	STB73_fnc_LowerCargo

	Description: Releases a vehicle or crate from the Pelican it is attached to and lowers it to the ground the right way up.

	Command: spawn, where the cargo is local
	Syntax: [_cargo] spawn STB73_fnc_LowerCargo;

	Parameters:
	0: Object: the attached vehicle or crate

	Return: nothing
*/

params [["_cargo", objNull, [objNull]]];

if (isNull _cargo) exitWith {};

private _carrier = attachedTo _cargo;
if (!isNull _carrier) then {
	_cargo disableCollisionWith _carrier;
};
private _direction = getDir _cargo;

detach _cargo;
_cargo setDir _direction;

private _timeout = time + 20;
private _lowest = 1e6;
private _lastDrop = time;

waitUntil {
	private _height = (getPos _cargo) select 2;
	if (_height < _lowest - 0.05) then {
		_lowest = _height;
		_lastDrop = time;
	};

	_cargo setVectorUp [0, 0, 1];
	_cargo setVelocity [0, 0, [-4, -1.5] select (_height < 3)];

	sleep 0.05;
	isNull _cargo || {_height < 0.2} || {isTouchingGround _cargo} || {time - _lastDrop > 1} || {time > _timeout}
};

if (isNull _cargo) exitWith {};

// Lie flat on the slope, and stop, before gravity takes over
_cargo setVectorUp (surfaceNormal (getPosWorld _cargo));
_cargo setVelocity [0, 0, 0];

// The Pelican above it can tip it over when it takes off, so hold it in place until the Pelican is gone
if (isNull _carrier) exitWith {};

// a vehicle needs some room to move on its suspension
private _isVehicle = _cargo isKindOf "LandVehicle";
private _maxShift = [0.03, 0.1] select _isVehicle;
private _minUpright = [0.9995, 0.996] select _isVehicle; // cosine of about 2 and 5 degrees

private _up = surfaceNormal (getPosWorld _cargo);
private _front = vectorDir _cargo;
private _rest = getPosASL _cargo;
_timeout = time + 120;

waitUntil {
	private _now = getPosASL _cargo;
	private _moved = _now distance2D _rest > 2; // more than a brush: Zeus or a player put it elsewhere
	private _upright = (vectorUp _cargo) vectorDotProduct _up > _minUpright;
	// it may sink the last bit to the ground, but not rise again
	if (_upright) then {
		_rest set [2, (_rest select 2) min (_now select 2)];
	};

	if (!_moved && {!_upright || {_now vectorDistance _rest > _maxShift}}) then {
		_cargo setPosASL _rest;
		_cargo setVectorDirAndUp [_front, _up];
		_cargo setVelocity [0, 0, 0];
	};

	sleep 0.02;
	isNull _cargo
	|| {_moved}
	|| {!isNull attachedTo _cargo} // picked up by someone
	|| {isPlayer driver _cargo}
	|| {!local _cargo}
	|| {!alive _carrier}
	|| {_carrier distance _cargo > 15}
	|| {time > _timeout}
};
