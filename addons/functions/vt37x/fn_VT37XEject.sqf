/*
	VT-37X ejection: the canopy blows off, then every living crew member leaves on their own seat, back seat first.
	Called by whoever pulls the handle; each seat is then handled on the machine of the person sitting in it.

	_this select 0: OBJECT - aircraft
*/
params [["_vic", objNull]];
if (isNull _vic) exitWith {};
if (!local _vic) exitWith {[_vic] remoteExecCall ["STB73_fnc_VT37XEject", _vic]};		// the owner decides, so two pulls count once
if (!alive _vic || {_vic getVariable ["STB73_Ejected", false]}) exitWith {};
_vic setVariable ["STB73_Ejected", true, true];

private _cfg = configOf _vic >> "EjectionSystem";
_vic animateSource ["Canopy_gone_source", 1, true];
private _canopy = createVehicle [getText (_cfg >> "CanopyClass"), [0, 0, 1000 + random 50], [], 0, "CAN_COLLIDE"];
_canopy allowDamage false;
_canopy disableCollisionWith _vic;
_canopy setVectorDirAndUp [vectorDir _vic, vectorUp _vic];
_canopy setPosWorld (_vic modelToWorldVisualWorld ((_vic selectionPosition ["Canopy_pos", "Memory"]) vectorAdd [0, 0, 0.4]));
_canopy setVelocity ((velocity _vic vectorMultiply 0.8) vectorAdd (_vic vectorModelToWorld [1.5, -4, 13]));
_canopy addTorque (_canopy vectorModelToWorld [-900, 60, 0]);

// back seat first, so nobody rides through the other's rocket
private _crew = [];
{
	_x params ["_unit", "_role", "", "_turret"];
	if (alive _unit) then {
		if (_role == "driver") then {_crew pushBack [_unit, 1]} else {if (_turret isEqualTo [0]) then {_crew pushBack [_unit, 2]}};
	};
} forEach fullCrew _vic;
private _two = getNumber (_cfg >> "EjectionSeats") > 1;
{
	_x params ["_unit", "_seat"];
	[_vic, _unit, _seat, [0.35, 0.95] select (_two && _seat == 1)] remoteExec ["STB73_fnc_VT37XEjectSeat", _unit];
} forEach _crew;

[_vic, _canopy] spawn {
	params ["_vic", "_canopy"];
	sleep 3;
	[_vic, 0] remoteExec ["setFuel", _vic];
	[_vic, 2] remoteExec ["lock", _vic];
	sleep 40;
	deleteVehicle _canopy;
};
