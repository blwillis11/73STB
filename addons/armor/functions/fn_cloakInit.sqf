// TCP swaps the Recon Cloak to the shape for the worn vest and helmet when something is put on. It does not see
// saved loadouts, units that start with a cloak, or a vest or helmet that is taken off. This passes those on.
STB73_cloak_update = {
	params ["_unit"];
	private _cloak = goggles _unit;
	if (!local _unit || {!(_cloak isKindOf ["STB73_ReconCloak", configFile >> "CfgGlasses"])}) exitWith {};
	// same arguments as SlotItemChanged, 603 is the facewear slot
	[_unit, _cloak, 603, true] call TCP_fnc_equipmentTypeChange;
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
