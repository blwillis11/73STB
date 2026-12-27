/*
	STB73_fnc_OffsetPos

	Description: Returns a position some way off in a compass direction, at the same height. Use this instead of
	OPTRE_fnc_MathsTriangulatePos, which has no private variables and overwrites the caller's _pos.

	Command: call
	Syntax: [_center, _distance, _bearing] call STB73_fnc_OffsetPos;

	Parameters:
	0: Array: position
	1: Number: distance in m
	2: Number: compass direction

	Return: position
*/

params ["_center", "_distance", "_bearing"];
_center params ["_x0", "_y0", ["_height", 0]];

[_x0 + _distance * sin _bearing, _y0 + _distance * cos _bearing, _height]
