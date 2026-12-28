/*
	Runs every frame while pressure is held. ACE works the bleeding out again after every new wound or bandage,
	so the held part has to be taken out again whenever the value has changed.

	Parameter(s):
	_this select 0: ARRAY - the treatment's [medic, patient, body part, ...]

	Returns:
	BOOL - true, the treatment goes on
*/
params ["_args"];
_args params ["_medic", "_patient"];

if ((_patient getVariable ["ace_medical_woundBleeding", 0]) != (_medic getVariable ["STB73_pressureBleeding", -1])) then {
	[_medic, _patient] call STB73_fnc_updatePressure;
};

true
