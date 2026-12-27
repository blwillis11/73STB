/*
	    Destroy Equipment
	
	    This handles the "Break Sensitive Equipment" ace interaction for downed/dead players
*/

params["_unit", "_state"];
if (!(isPlayer _unit)) exitWith {};

[_unit, 0, ["ACE_MainActions", "Break Sensitive Equipment"]] call ace_interact_menu_fnc_removeActionFromObject;

if (!(_state)) exitWith {
	[_unit, 0, ["ACE_MainActions", "Break Sensitive Equipment"]] call ace_interact_menu_fnc_removeActionFromObject;
};

_action = ["Break Sensitive Equipment", "Break Sensitive Equipment", "", {
	// These commands have to run where the target is local, which is the other player's computer
	private _break = {
		[_target, _this] remoteExecCall ["unassignItem", _target];
		[_target, _this] remoteExecCall ["removeItem", _target];
	};
	"ItemCTab" call _break;
	"ItemAndroid" call _break;
	{
		if (!(_x isKindOf ["ItemRadio", configFile >> "CfgWeapons"])) then {
			continue;
		};
		_x call _break;
	} forEach assignedItems _target;
	[_target, 0, ["ACE_MainActions", "Break Sensitive Equipment"]] remoteExec ["ace_interact_menu_fnc_removeActionFromObject"];
}, {
	true
}] call ace_interact_menu_fnc_createAction;
[_unit, 0, ["ACE_MainActions"], _action] call ace_interact_menu_fnc_addActionToObject;
