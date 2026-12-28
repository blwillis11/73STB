/*
	Air brakes of the VT-37X: slow it from any speed to a standstill in hover, and set the throttle so it stays at that height.
	In forward flight it swaps to hover on the way down, and does not go below flying speed until the engines have tilted far enough to carry it.
	The engines swing round to blow forward while it slows, and come down to hover as it stops.
	Swapping back to forward flight or engaging the thrusters lets the brakes go. So does the throttle, once it has stopped.

	_this select 0: OBJECT - aircraft, flown by the local player
*/
params ["_vic"];
if (!alive _vic || {!local _vic} || {_vic getVariable ["STB73_Airbrakes_Active", false]}) exitWith {};

hint "ACTIVATING AIR BRAKES";
_vic setVariable ["STB73_Airbrakes_Active", true];
_vic setVariable ["STB73_BrakeSwapped", false];
_vic setVariable ["STB73_BrakeStopped", -1];
_vic setVariable ["STB73_BrakeSteady", nil];
_vic setVariable ["STB73_BrakeThrottle", -1];
_vic setVariable ["STB73_BrakeAim", [0, 0]];
_vic setVariable ["STB73_Afterburners_Engaged", false];
_vic setVariable ["STB73_Thrusters_Engaged", false];
if (!isNil "STB73_ThrustersEH") then {removeMissionEventHandler ["EachFrame", STB73_ThrustersEH]};

STB73_ThrustersEH = addMissionEventHandler ["EachFrame", {
	_thisArgs params ["_vic", "_pilot", "_end"];
	private _swapped = _vic getVariable ["STB73_BrakeSwapped", false];
	private _release = {
		removeMissionEventHandler ["EachFrame", _thisEventHandler];
		STB73_ThrustersEH = nil;
		_vic setVariable ["STB73_Airbrakes_Active", false];
		_vic animateSource ["Brake_tilt_source", 0];
	};
	if (!alive _vic || {!local _vic} || {currentPilot _vic != _pilot} || {time > _end}) exitWith _release;
	if (_swapped && {!(_vic getVariable ["STB73_VtolHover", true])}) exitWith _release;		// the pilot chose forward flight again

	private _ground = isTouchingGround _vic;
	private _tilt = _vic animationSourcePhase "thrustVector";
	velocity _vic params ["_vx", "_vy", "_vz"];
	private _flat = sqrt (_vx * _vx + _vy * _vy);		// m/s over the ground

	if (!_swapped && {!_ground} && {_flat < 90} && {_tilt < 0.95}) then {
		_vic setVariable ["STB73_BrakeSwapped", true];
		[_vic, true] call STB73_fnc_VtolModeSwap;
	};
	// nozzles 145 degrees round from straight back, so they blow forward and a little down
	// hover already turns them 90 of those, and the last bit of speed brings them back to straight down
	private _aim = (1 - 0.62 * linearConversion [0.05, 0.95, _tilt, 0, 1, true]) * linearConversion [4, 16, _flat, 0, 1, true];
	(_vic getVariable ["STB73_BrakeAim", [0, 0]]) params ["_sent", "_next"];
	if (time > _next && {abs (_aim - _sent) > 0.03 || {_aim == 0 && _sent > 0}}) then {		// a few steps instead of every frame: each one goes over the network
		_vic animateSource ["Brake_tilt_source", _aim];
		_vic setVariable ["STB73_BrakeAim", [_aim, time + 0.25]];
	};
	if (_flat > 16 && {_tilt < 0.7} && {airplaneThrottle _vic < 0.8}) then {_vic setAirplaneThrottle 0.8};		// the engines do the braking, so they have to burn

	// engines down and slow: level it and find the throttle that neither climbs nor sinks
	// the level is kept here: small steps read back from the aircraft get lost
	private _steady = _vic getVariable ["STB73_BrakeThrottle", -1];
	if (!_ground && {_tilt > 0.7} && {_flat < 60}) then {
		if (_steady < 0) then {_steady = airplaneThrottle _vic};
		_steady = ((_steady - _vz * 0.13 * diag_deltaTime) max 0.05) min 1;
		_vic setVariable ["STB73_BrakeThrottle", _steady];
		_vic setAirplaneThrottle (((_steady - _vz * 0.12) max 0.05) min 1);
		_vz = _vz * exp (-2 * diag_deltaTime);
		// bring wings and nose level, or the lift pushes it sideways and it never stops
		private _lean = [0, 0, 1] vectorCrossProduct (vectorUp _vic);		// Arma turns the other way round than the usual cross product: tested, swapping these rolls it on its back
		_vic setAngularVelocity [(_lean select 0) * 1.5, (_lean select 1) * 1.5, ((angularVelocity _vic) select 2) * exp (-3 * diag_deltaTime)];
	};
	if (_flat < 0.7 && {_ground || {_tilt > 0.9}}) exitWith {
		_vic setVelocity [0, 0, _vz];
		private _since = _vic getVariable ["STB73_BrakeStopped", -1];
		if (_since < 0) then {
			_since = time;
			_vic setVariable ["STB73_BrakeStopped", time];
			hint "STOPPED, HOVER MODE";
		};
		private _hands = 0;
		{_hands = _hands + inputAction _x} forEach ["HeliUp", "HeliDown", "HeliCollectiveRaise", "HeliCollectiveLower"];
		if (abs _vz > 0.15) then {_vic setVariable ["STB73_BrakeSteady", time]};
		if (_ground || {_hands > 0.03} || {time - _since > 12} || {time - (_vic getVariable ["STB73_BrakeSteady", _since]) > 1.5 && {time - _since > 1.5}}) then _release;
	};

	// slowest safe speed: 58 m/s on the wings, down to nothing as the engines take over the weight
	private _floor = [linearConversion [0.4, 0.85, _tilt, 58, 0, true], 0] select _ground;
	private _new = _floor max (_flat - ((_flat * 1.2 + 0.5) min 22) * diag_deltaTime);
	if (_new < _flat) then {
		private _k = _new / _flat;
		if (!_ground && {_vz < 0} && {_flat < 75}) then {_vz = _vz * exp (-4 * diag_deltaTime)};		// no sinking while the lift changes over
		_vic setVelocity [_vx * _k, _vy * _k, _vz];
	};
}, [_vic, currentPilot _vic, time + 45]];
