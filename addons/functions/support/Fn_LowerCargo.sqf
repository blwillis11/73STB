/*
	STB73_fnc_LowerCargo

	Description: Releases a vehicle or crate from the Pelican it is attached to and brings it to the ground the right way up.
	A vehicle falls and lands on its suspension, a crate is lowered.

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
private _isVehicle = _cargo isKindOf "LandVehicle";

// A vehicle keeps drifting along with the Pelican, but slowly enough to stay on its wheels when it lands
private _drift = [0, 0, 0];
private _fallSpeed = 0;
if (_isVehicle && {!isNull _carrier}) then {
	_drift = velocity _carrier;
	_fallSpeed = 0 max -(_drift select 2);
	_drift set [2, 0];
	if (vectorMagnitude _drift > 3) then {
		_drift = (vectorNormalized _drift) vectorMultiply 3;
	};
};
private _tilt = vectorUp _cargo;

detach _cargo;
_cargo setDir _direction;
if (_isVehicle) then {
	_cargo setVectorUp _tilt;
};

// Height above whatever is below it, other than the Pelican
private _getHeight = {
	private _pos = getPosASL _cargo;
	private _hits = lineIntersectsSurfaces [_pos vectorAdd [0, 0, 0.5], _pos vectorAdd [0, 0, -100], _cargo, _carrier, true, 1];
	private _ground = if (_hits isEqualTo []) then {getTerrainHeightASL _pos} else {((_hits select 0) select 0) select 2};
	(_pos select 2) - (_ground max 0)
};

private _timeout = time + 20;
private _lowest = 1e6;
private _lastDrop = time;
private _lastTime = time;

waitUntil {
	private _elapsed = time - _lastTime;
	_lastTime = time;
	private _height = call _getHeight;
	if (_height < _lowest - 0.05) then {
		_lowest = _height;
		_lastDrop = time;
	};

	if (_isVehicle) then {
		// Same as falling freely, but nothing it brushes on the way can catch it. The limit is for drops from high up
		_fallSpeed = (_fallSpeed + 9.81 * _elapsed) min 8;
		_drift set [2, -_fallSpeed];

		// level out over about half a second, to the slope of the ground when it gets close
		private _level = if (_height < 3) then {surfaceNormal (getPosWorld _cargo)} else {[0, 0, 1]};
		if ((vectorUp _cargo) vectorDotProduct _level < 0.9999) then {
			private _step = (_elapsed * 6) min 1;
			_cargo setVectorUp ((vectorUp _cargo) vectorAdd ((_level vectorDiff (vectorUp _cargo)) vectorMultiply _step));
		};
		_cargo setVelocity _drift; // last, because turning an object can stop it
	} else {
		_cargo setVectorUp [0, 0, 1];
		_cargo setVelocity [0, 0, [-4, -1.5] select (_height < 3)];
	};

	// In the air the Pelican tends to sink onto the cargo, so have it climb slowly. In Air Assault it is held down instead
	if (
		alive _carrier
		&& {!(_carrier getVariable ["STB73_CS_HoldDown", false])}
		&& {_height > 0.2}
		&& {_carrier distance _cargo < 30}
	) then {
		private _velocity = velocity _carrier;
		if (_velocity select 2 < 1) then {
			_velocity set [2, ((_velocity select 2) + 20 * _elapsed) min 1];
			_carrier setVelocity _velocity;
		};
	};

	sleep ([0.05, 0.01] select _isVehicle);
	// touching something or hanging still higher up means the Pelican is in the way, not that it has landed
	isNull _cargo
	|| {_height < 0.2}
	|| {_height < 1 && {isTouchingGround _cargo || {time - _lastDrop > 1}}}
	|| {time > _timeout}
};

if (isNull _cargo) exitWith {};

// a driver who sets off now could run into the squads, or shake back and forth once it is held
private _driver = driver _cargo;
if (!isNull _driver && {!isPlayer _driver}) then {
	_driver disableAI "MOVE";
};

if (_isVehicle) then {
	// let it bounce on its suspension and come to rest
	private _settled = time + 2;
	waitUntil {
		sleep 0.1;
		isNull _cargo || {time > _settled}
	};
} else {
	// Lie flat on the slope, and stop, before gravity takes over
	_cargo setVectorUp (surfaceNormal (getPosWorld _cargo));
	_cargo setVelocity [0, 0, 0];
};

// The Pelican above it can tip it over when it takes off, so hold it in place until the Pelican is gone
if (isNull _cargo || {isNull _carrier} || {call _getHeight > 1}) exitWith {
	if (!isNull _driver) then {
		_driver enableAI "MOVE";
	};
};

// a vehicle needs some room to move on its suspension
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

if (!isNull _driver) then {
	_driver enableAI "MOVE";
};
