/*
	Author: Fireteam Zulu (Vespade) modified by 105th | S-4 Logistics (Luke) further adapted for 73rd STB S-4 mod Team
	
	Description:
	Enable forward thrusters on selected vehicle
	
	Parameter(s):
	_this select 0: OBJECT - vehicle to enable afterburners for
	
	Returns:
	NONE
*/

params ["_vehicle", ["_silent", false]];

if (!(_vehicle getVariable "STB73_Thrusters_Usable")) exitWith {};

if (!(_silent)) then {
	hint "ENGAGING FORWARD THRUSTERS";
};

private _hullDamage = _vehicle getHitPointDamage "hithull";
if (_hullDamage > 0.75) exitWith {
	if (!(_silent)) then {
		hint "CANNOT ENGAGE AFTERBURNERS, TOO DAMAGED";
	};
};

_vehicle setVariable ["STB73_Airbrakes_Active", false];
_vehicle setVariable ["STB73_Thrusters_Engaged", true];

if (_vehicle getVariable ["STB73_AnimateThrusters", false]) then {
	_vehicle spawn STB73_fnc_ThrusterAnimate;
};

if (!(isNil "STB73_ThrustersEH")) then {
	removeMissionEventHandler ["EachFrame", STB73_ThrustersEH];
	STB73_ThrustersEH = nil;
};

STB73_ThrustersEH = addMissionEventHandler ["EachFrame", {
	if (diag_frameNo % 2 == 0) exitWith {}; // Every other Frame
	private _vehicle = (_thisArgs#0);
	// Stop when the pilot has left the seat
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	if (_unit != driver _vehicle) exitWith {
		removeMissionEventHandler ["EachFrame", _thisEventHandler];
		STB73_ThrustersEH = nil;
		_vehicle setVariable ["STB73_Thrusters_Engaged", false];
		_vehicle setVariable ["STB73_Afterburners_Engaged", false];
	};
	private _hullDamage = _vehicle getHitPointDamage "hithull";
	if (_hullDamage > 0.75) exitWith {
		removeMissionEventHandler ["EachFrame", STB73_ThrustersEH];
		_vehicle setVariable ["STB73_Thrusters_Engaged", false];
		hint "DISENGAGING FORWARD THRUSTERS, DUE TO DAMAGE";
	};
	private _speed = (STB73_ThrusterMultiplier / diag_fps);
	private _speedBefore = speed _vehicle;
	if (_speed == 0) exitWith {};
	if (_speedBefore <= 350) then {
		[_vehicle, _speed] call STB73_fnc_ChangeSpeed;
	};
}, [_vehicle]];
