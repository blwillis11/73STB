/*
	VT-37X: fires one seat with its occupant, then hands them over to a parachute. Runs where the occupant is local.

	_this: [aircraft, occupant, seat number (1 front, 2 back), delay in seconds]
*/
params ["_vic", "_unit", "_n", "_wait"];
if (!canSuspend) exitWith {_this spawn STB73_fnc_VT37XEjectSeat};
sleep _wait;
if (!alive _unit || {objectParent _unit != _vic}) exitWith {};
private _go = false;
isNil {if !(_unit getVariable ["STB73_Ejecting", false]) then {_unit setVariable ["STB73_Ejecting", true]; _go = true}};
if (!_go) exitWith {};

private _canBeHurt = isDamageAllowed _unit;
_unit allowDamage false;
private _seat = createVehicle ["STB73_VT37X_EjectionSeat", [0, 0, 1100 + 20 * _n], [], 0, "CAN_COLLIDE"];
_seat allowDamage false;
_seat disableCollisionWith _vic;
if (!local _vic) then {[_seat, _vic] remoteExecCall ["disableCollisionWith", _vic]};
_seat attachTo [_vic, [0, 0, 0], format ["Seat_%1_pos", _n]];
moveOut _unit;
private _end = time + 2;
waitUntil {objectParent _unit != _vic || {time > _end}};
_end = time + 2;
waitUntil {
	if (objectParent _unit != _seat) then {_unit moveInCargo _seat};
	objectParent _unit == _seat || {time > _end} || {!alive _unit}
};
// boosters would go on pushing the empty aircraft
if (_n == 1 && {hasInterface} && {_unit == player} && {!isNil "STB73_ThrustersEH"}) then {
	removeMissionEventHandler ["EachFrame", STB73_ThrustersEH];
	STB73_ThrustersEH = nil;
	{_vic setVariable [_x, false, true]} forEach ["STB73_Thrusters_Engaged", "STB73_Afterburners_Engaged", "STB73_Airbrakes_Active"];
};
_vic animateSource [format ["Seat_%1_gone_source", _n], 1, true];
[_vic, _seat] remoteExec ["BIS_fnc_planeEjectionFX", 0];

// up the rails, still held by the aircraft, then free
private _rail = format ["Seat_%1_rail_source", _n];
_vic animateSource [_rail, 1];
_end = time + 1;
waitUntil {(_vic animationSourcePhase _rail) > 0.92 || {time > _end} || {isNull _vic}};
private _velocity = velocity _vic;
private _up = vectorUp _vic;
private _dir = vectorDir _vic;
detach _seat;
_seat setVectorDirAndUp [_dir, _up];
_seat setVelocity ((_velocity vectorMultiply 0.75) vectorAdd (_up vectorMultiply 24) vectorAdd [0, 0, 4]);
_seat lock 2;

// ride the seat until it is falling and low enough, or the occupant lets go
private _start = time;
private _stop = time + 120;
waitUntil {
	sleep 0.05;
	private _v = velocity _seat;
	if (time - _start < 4) then {_seat setVelocity [(_v # 0) * 0.985, (_v # 1) * 0.985, _v # 2]};		// drogue: bleeds off the aircraft's speed
	!alive _unit || {objectParent _unit != _seat} || {time > _stop} || {_seat getVariable ["STB73_Release", false]}
	|| {time - _start > 1.8 && {(_v # 2) < 0} && {(getPos _seat # 2) < 350}}
};
_unit allowDamage _canBeHurt;
if (!alive _unit) exitWith {_unit setVariable ["STB73_Ejecting", nil]; sleep 30; moveOut _unit; deleteVehicle _seat};

private _pos = _seat modelToWorldVisualWorld [0, 0, 2.5];
private _slow = (velocity _seat) vectorMultiply 0.4;
_seat lock 0;
moveOut _unit;
_end = time + 2;
waitUntil {isNull objectParent _unit || {time > _end}};
private _chute = createVehicle ["Steerable_Parachute_F", [0, 0, 1200 + 20 * _n], [], 0, "CAN_COLLIDE"];
_chute disableCollisionWith _seat;
_chute setDir (getDir _seat);
_chute setPosWorld _pos;
_end = time + 2;
waitUntil {
	if (objectParent _unit != _chute) then {_unit moveInDriver _chute};
	objectParent _unit == _chute || {time > _end} || {!alive _unit}
};
_unit setVariable ["STB73_Ejecting", nil];
if (!isPlayer _unit) then {unassignVehicle _unit; [_unit] allowGetIn false};		// AI would walk back to the wreck
_chute setVelocity _slow;
sleep 45;
deleteVehicle _seat;
