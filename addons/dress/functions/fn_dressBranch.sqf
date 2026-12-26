/*
 * Finds the branch of a unit. Players use the branch from the TCP rank settings, AI their faction.
 *
 * Parameter(s):
 *  0: OBJECT - Unit
 *
 * Returns:
 *  ARRAY - [class name in CfgTCPRanks or "None", entry in BranchPins and BranchCaps]
 *
 * Example:
 * [player] call STB73_fnc_dressBranch;
 */

params [["_unit", objNull, [objNull]]];

private _ranksCfg = configFile >> "CfgTCPRanks";
private _affiliation = "None";
if (isPlayer _unit) then {
	_affiliation = missionNamespace getVariable ["TCP_RANKS_AFFILIATION", "None"];
} else {
	private _faction = faction _unit;
	{
		if (configName _x in _faction) exitWith {_affiliation = configName _x};
	} forEach ("true" configClasses _ranksCfg);
};

if (isText (configFile >> "CfgSTB73Dress" >> "BranchPins" >> _affiliation)) exitWith {[_affiliation, _affiliation]};

// Branches that are not listed are found by the name TCP shows for them
private _branch = toLower getText (_ranksCfg >> _affiliation >> "displayName");
private _key = switch (true) do {
	case ("intel" in _branch): {"UNSC_ONI"};
	case ("marine" in _branch): {"UNSC_MC"};
	case ("navy" in _branch): {"UNSC_NC"};
	case ("army" in _branch): {"Army"};
	case ("air force" in _branch): {"AirForce"};
	default {"Default"};
};
[_affiliation, _key]
