// Returns [trait, text] for the player. The trait is "" when no single choice gives what the player has
private _level = {
	params ["_value"];
	if (_value isEqualType true) then {_value = parseNumber _value};
	_value
};

// Same fallbacks as ACE, so units placed as medics or engineers show up too
private _medic = [player getVariable ["ace_medical_medicClass", player getUnitTrait "medic"]] call _level;
private _engineer = ([player getVariable ["ACE_isEngineer", player getUnitTrait "engineer"]] call _level) > 0;
private _eod = ([player getVariable ["ACE_isEOD", player getUnitTrait "explosiveSpecialist"]] call _level) > 0;

private _names = [];
if (_medic == 1) then {_names pushBack "CLS"};
if (_medic > 1) then {_names pushBack "Doctor"};
if (_engineer) then {_names pushBack "Engineer"};
if (_eod) then {_names pushBack "Explosives"};

private _trait = switch (true) do
{
	case (_names isEqualTo []): {"None"};
	case (_names in [["CLS"], ["Doctor"]]): {_names select 0};
	case (_names isEqualTo ["Engineer", "Explosives"]): {"Engineer"};
	case (_names isEqualTo ["CLS", "Engineer", "Explosives"]): {"ODST Engineer"};
	default {""};
};

[_trait, ["None", _names joinString " + "] select (_names isNotEqualTo [])]
