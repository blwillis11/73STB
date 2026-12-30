// TCP swaps the Recon Cloak to the shape for the worn vest and helmet when something is put on. It does not see
// saved loadouts, units that start with a cloak, or a vest or helmet that is taken off. This passes those on.
STB73_cloak_update = {
	params ["_unit"];
	private _cloak = goggles _unit;
	if (!local _unit || {!(_cloak isKindOf ["STB73_ReconCloak", configFile >> "CfgGlasses"])}) exitWith {};
	// same arguments as SlotItemChanged, 603 is the facewear slot
	[_unit, _cloak, 603, true] call TCP_fnc_equipmentTypeChange;
};

// Swaps between hood up and hood down, in the shape for the worn vest and helmet
STB73_cloak_hood = {
	params ["_unit"];
	private _other = getText (configFile >> "CfgGlasses" >> goggles _unit >> "STB73_hoodToggle");
	if (_other == "") exitWith {};
	_unit linkItem _other;
	[_unit] call STB73_cloak_update;
};

["CAManBase", "initPost", {
	[{_this call STB73_cloak_update}, [_this select 0]] call CBA_fnc_execNextFrame;
}, true, [], true] call CBA_fnc_addClassEventHandler;

["CAManBase", "SlotItemChanged", {
	params ["_unit", "", "_slot", "_assigned"];
	if (_assigned || {!(_slot in [605, 701])}) exitWith {};
	[{_this call STB73_cloak_update}, [_unit]] call CBA_fnc_execNextFrame;
}] call CBA_fnc_addClassEventHandler;

if !(hasInterface) exitWith {};

["loadout", {
	[_this select 0] call STB73_cloak_update;
}, true] call CBA_fnc_addPlayerEventHandler;

// ACE self interaction, under Equipment
if (isNil "ace_interact_menu_fnc_createAction") exitWith {};
{
	_x params ["_id", "_name", "_down"];
	private _action = [_id, _name, "", {[_this select 1] call STB73_cloak_hood}, {
		params ["", "_player", "_down"];
		private _cloak = goggles _player;
		_cloak isKindOf ["STB73_ReconCloak", configFile >> "CfgGlasses"] && {("_down" in toLowerANSI _cloak) isEqualTo _down}
	}, {}, _down] call ace_interact_menu_fnc_createAction;
	["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _action, true] call ace_interact_menu_fnc_addActionToClass;
} forEach [["STB73_cloak_lowerHood", "Lower Hood", false], ["STB73_cloak_raiseHood", "Raise Hood", true]];
