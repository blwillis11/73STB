/*
	Lets ACE work out the patient's bleeding with every held part left out.
	ACE leaves out parts with a tourniquet, so the held parts get one on this machine only, for the length of the call.

	Parameter(s):
	_this select 0: OBJECT - medic
	_this select 1: OBJECT - patient
*/
params ["_medic", "_patient"];

private _tourniquets = _patient getVariable ["ace_medical_tourniquets", [0, 0, 0, 0, 0, 0]];
private _withPressure = +_tourniquets;
{
	if (!isNull _x && {alive _x}) then {
		_withPressure set [_forEachIndex, 1];
	};
} forEach (_patient getVariable ["STB73_pressureHolders", []]);

_patient setVariable ["ace_medical_tourniquets", _withPressure];
[_patient] call ace_medical_status_fnc_updateWoundBloodLoss;
_patient setVariable ["ace_medical_tourniquets", _tourniquets];

_medic setVariable ["STB73_pressureBleeding", _patient getVariable ["ace_medical_woundBleeding", 0]];
