/*
	Hold Pressure can start when the part has an open wound and nobody is holding it yet.

	Parameter(s):
	_this select 0: OBJECT - medic
	_this select 1: OBJECT - patient
	_this select 2: STRING - body part
*/
params ["_medic", "_patient", "_bodyPart"];

private _partIndex = ["head", "body", "leftarm", "rightarm", "leftleg", "rightleg"] find toLower _bodyPart;
private _holder = (_patient getVariable ["STB73_pressureHolders", []]) param [_partIndex, objNull];

// A holder who left the game or died no longer counts
(isNull _holder || {!alive _holder}) && {[_medic, _patient, _bodyPart, "FieldDressing"] call ace_medical_treatment_fnc_canBandage}
