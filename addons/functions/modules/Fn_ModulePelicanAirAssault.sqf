/*
	OPTRE_fnc_
	
	Author: Big_Wilk
	
	Description: 
	
	Command: spawn
	Return: true 
	Syntax: 
	
	Parameters: 
	
	Demo Mission: none 
	Media: none
	
	Example 1:
	
	Example 2:
	
	MP: Server Only
	
*/

if !isServer exitWith {};

_logic = _this select 0;

waitUntil {
	!isNil {
		_logic getVariable "Pelican_Unarmed_Colour"
	} || isNull _logic
}; // pelican colour set or module deleted 
if (isNull _logic) exitWith {}; // exit if module is deleted
sleep 0.5; // from Zeus the settings arrive one by one, and the Pelican style isn't the last

_colour = _logic getVariable "Pelican_Unarmed_Colour";

_pos = getPos _logic;
_dir = _logic getVariable "spawnDir";
_exitDir = _logic getVariable "exitDir";
_distance = _logic getVariable "distance";
_flyInHeight = _logic getVariable "flyInHeight";

_side = switch (_logic getVariable "side") do {
	case "WEST": {
		west
	};
	case "EAST": {
		east
	};
	case "INDEPENDENT": {
		independent
	};
	case "CIVILIAN": {
		civilian
	};
};

_box1 = _logic getVariable "box1";
_box2 = _logic getVariable "box2";
_posMarkerArrays = (_logic getVariable ["box3", ""]) call OPTRE_fnc_StringToArrayOfString;

_code = _logic getVariable "code";
_veh = _logic getVariable "vehicle";

[
	_pos,
	[_veh, _box1, _posMarkerArrays, _box2],
	_dir,
	_distance,
	_colour,
	_flyInHeight,
	_side,
	_exitDir,
	_code,
	(_logic getVariable ["finalWaypoint", ""]),
	(_logic getVariable ["moveOffDir", -1])
] call STB73_fnc_CS_PelicanAirAssault;

if (!isNull _logic) then {
	deleteVehicle _logic
};
