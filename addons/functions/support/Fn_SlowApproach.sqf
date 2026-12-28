/*
	STB73_fnc_SlowApproach

	Description: Slows a Pelican down bit by bit on its way in. Without this it arrives at full speed and pulls the nose up
	to brake about 1 km out, which throws it up to 400 to 500 m, and it then takes a minute to come down.
	Stops when STB73_CS_IsLeaving is set on the Pelican, so that it can fly out at full speed.

	Command: spawn, where the Pelican is local
	Syntax: [_pelican, _pos] spawn STB73_fnc_SlowApproach;

	Parameters:
	0: Object: the Pelican
	1: Array: where it will land or drop its cargo

	Return: nothing
*/

params [["_pelican", objNull, [objNull]], ["_pos", [0, 0, 0], [[]]]];

private _braking = 1.5; // m/s per second, gentle enough to stay level

waitUntil {
	// the speed from which it can still slow to a crawl 100 m before the spot
	private _left = ((_pelican distance2D _pos) - 100) max 0;
	private _speed = sqrt (2 * _braking * _left) + 8;
	_pelican limitSpeed (_speed * 3.6);

	sleep 0.5;
	!alive _pelican || {_pelican getVariable ["STB73_CS_IsLeaving", false]}
};

// There is no way to lift the limit, and a negative one makes a helicopter fly backwards
if (alive _pelican) then {
	_pelican limitSpeed 2000;
};
