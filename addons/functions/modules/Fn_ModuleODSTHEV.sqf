/*
	STB73_fnc_
	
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
_units = [];

waitUntil {
	!isNil {
		_logic getVariable "ODST_Man_8"
	} || isNull _logic
}; // pelican colour set or module deleted 
if (isNull _logic) exitWith {}; // exit if module is deleted

{
	_unit = _logic getVariable [_x, "none"];
	if (_unit != "" AND _unit != "none") then {
		if (_unit == "random") then {
			_units pushBack (selectRandom [
				"STB73_ODST_U_Soldier_GL",
				"STB73_ODST_U_Soldier",
				"STB73_ODST_U_Soldier_AT",
				"STB73_ODST_U_Soldier_AR",
				"STB73_ODST_U_Soldier_Sniper",
				"STB73_ODST_U_Soldier_M",
				"STB73_ODST_U_Soldier_Spotter",
				"STB73_ODST_U_Soldier_Exp",
				"STB73_ODST_U_Soldier_Medic",
				"STB73_ODST_U_Soldier_TL",
				"STB73_ODST_U_Soldier_SL"
			]);
		} else {
			// Missions saved before the units were renamed still send the old names, such as "73_STB_ODST_Marksman"
			if !(isClass (configFile >> "CfgVehicles" >> _unit)) then {
				private _role = (_unit splitString "_") select [3, 9];
				_unit = switch (toLower (_role joinString "_")) do {
					case "at": {"STB73_ODST_U_Soldier_AT"};
					case "autorifleman": {"STB73_ODST_U_Soldier_AR"};
					case "marksman": {"STB73_ODST_U_Soldier_M"};
					case "grenadier": {"STB73_ODST_U_Soldier_GL"};
					case "sniper": {"STB73_ODST_U_Soldier_Sniper"};
					case "demo": {"STB73_ODST_U_Soldier_Exp"};
					case "scout": {"STB73_ODST_U_Soldier_Spotter"};
					case "team_lead": {"STB73_ODST_U_Soldier_TL"};
					case "medic": {"STB73_ODST_U_Soldier_Medic"};
					case "squad_lead": {"STB73_ODST_U_Soldier_SL"};
					default {"STB73_ODST_U_Soldier"};
				};
			};

			_units pushBack _unit;
		};
	};
} forEach ["ODST_Man_1", "ODST_Man_2", "ODST_Man_3", "ODST_Man_4", "ODST_Man_5", "ODST_Man_6", "ODST_Man_7", "ODST_Man_8"];

[
	_units,
	(getPos _logic),
	((_logic getVariable ["waypoints", ""]) call OPTRE_fnc_StringToArrayOfString),
	(_logic getVariable ["finalWaypoint", ""]),
	west
] call STB73_fnc_CS_ODSTHEV;

if (!isNull _logic) then {
	deleteVehicle _logic
};