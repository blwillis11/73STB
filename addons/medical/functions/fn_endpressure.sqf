/*
	Ends Hold Pressure, finished or cancelled. Wounds that are still open bleed again.

	Parameter(s):
	_this select 0: OBJECT - medic
	_this select 1: OBJECT - patient
	_this select 2: STRING - body part
*/
params ["_medic", "_patient", "_bodyPart"];

private _partIndex = ["head", "body", "leftarm", "rightarm", "leftleg", "rightleg"] find toLower _bodyPart;
private _holders = +(_patient getVariable ["STB73_pressureHolders", [objNull, objNull, objNull, objNull, objNull, objNull]]);
_holders set [_partIndex, objNull];
_patient setVariable ["STB73_pressureHolders", _holders, true];

[_medic, _patient] call STB73_fnc_updatePressure;
