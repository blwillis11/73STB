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
