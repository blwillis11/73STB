// Checks the primary weapon after a loadout was applied. That does not trigger SlotItemChanged, so a saved loadout with
// the base weapon and a launcher in the slot would keep the class without the launcher muzzle.

if !(hasInterface) exitWith {};

["loadout", {
	params ["_unit"];
	if (isNull _unit || {!local _unit}) exitWith {};

	// --- The event also comes for every shot, only look when the weapon or its attachments are different
	private _weapon = primaryWeapon _unit;
	private _state = [_weapon, primaryWeaponItems _unit];
	if (_state isEqualTo (_unit getVariable ["STB73_weaponTypeState", []])) exitWith {};
	_unit setVariable ["STB73_weaponTypeState", _state];

	[_unit, "", -1, true, _weapon] call TCP_fnc_weaponTypeChange;
}, true] call CBA_fnc_addPlayerEventHandler;
