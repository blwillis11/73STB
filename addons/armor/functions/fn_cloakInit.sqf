// TCP swaps the Recon Cloak to the shape for the worn vest and helmet when something is put on. It does not see
// saved loadouts, units that start with a cloak, or a vest or helmet that is taken off. This passes those on.
STB73_cloak_update = {
	params ["_unit"];
	private _cloak = goggles _unit;
	if (!local _unit || {!(_cloak isKindOf ["STB73_ReconCloak", configFile >> "CfgGlasses"])}) exitWith {};
	// same arguments as SlotItemChanged, 603 is the facewear slot
	[_unit, _cloak, 603, true] call TCP_fnc_equipmentTypeChange;
};

// Swaps between hood up and hood down. Goes straight to the shape for the worn vest and helmet, because TCP only
// corrects a cloak that is already on, which would show the one-size cloak for a moment.
STB73_cloak_hood = {
	params ["_unit"];
	private _cfg = configFile >> "CfgGlasses";
	private _cloak = configName (_cfg >> goggles _unit);
	private _other = getText (_cfg >> _cloak >> "STB73_hoodToggle");
	if (_other == "") exitWith {};

	// what comes after the color's name, such as _ODST_Army. Only the hood that is up has a shape for Army helmets
	private _shape = _cloak select [count getText (_cfg >> _other >> "STB73_hoodToggle")];
	if ("_Army" in _shape) then {
		_shape = _shape select [0, count _shape - 5];
	} else {
		private _army = configProperties [_cfg >> _other >> "TCP_equipmentTypes" >> "Headgear" >> "Army" >> "compatibleItems", "true", true];
		private _helmet = headgear _unit;
		if (_helmet != "" && {_army findIf {_helmet isKindOf [configName _x, configFile >> "CfgWeapons"]} != -1}) then {_shape = _shape + "_Army"};
	};
	if (!isClass (_cfg >> (_other + _shape))) then {_shape = ""};

	_unit linkItem (_other + _shape);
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
