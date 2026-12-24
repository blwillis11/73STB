// Swaps a weapon for the class that matches the attachments fitted to it (hand position, extra muzzle, ...).
// Overrides TCP_fnc_weaponTypeChange and reads the same config:
//
//   class TCP_weaponTypes { class <slot> { class <suffix> { class compatibleItems { <item> = 1; }; }; }; };
//
// The new class is <baseWeapon>_<suffix>, with one suffix per slot in the order the slots are listed in TCP_weaponTypes.
// Example: M301 on the AUG A7 Top Handle gives STB73_arifle_AUGA7_TH_M301.
// All slots are checked on every change, so attachments in different slots combine and removing the last one goes back to the base weapon.

params ["_unit", "_name", "_slot", "_assigned", "_weapon"];

// --- slotItemChanged is a global eventHandler, only update where the unit is local
if !(local _unit) exitWith {};

// --- A weapon will always be considered in this EH if the slotItem is a weapon accessory
if (_weapon isEqualTo "") exitWith {};

// --- Swapping the weapon below triggers this EH again
if (_unit getVariable ["STB73_weaponTypeChanging", false]) exitWith {};

// --- [class, muzzle, pointer, optic, [magazine, ammo], [second muzzle magazine, ammo], underbarrel]
// --- Not weaponsItems: that one moves the launcher round to the first place when the rifle has no magazine
private _items = (getUnitLoadout _unit) select [0, 3];
private _index = _items findIf {(_x param [0, ""]) == _weapon};
if (_index < 0) exitWith {};
(_items # _index) params ["", "_muzzleItem", "_pointerItem", "_opticItem", "_magazine", "_magazine2", "_underItem"];

private _cfgWeapons = configFile >> "CfgWeapons";
private _slotConfigs = "true" configClasses (_cfgWeapons >> _weapon >> "TCP_weaponTypes");
if (_slotConfigs isEqualTo []) exitWith {};

// --- Slots that are not listed in the config can't change the weapon. -1 checks the weapon as it is (loadout applied)
private _slotName = switch (_slot) do {
	case 101: {"MuzzleSlot"};
	case 201: {"CowsSlot"};
	case 301: {"PointerSlot"};
	case 302: {"UnderBarrelSlot"};
	default {""};
};
if (_slot != -1 && {(_slotConfigs findIf {configName _x == _slotName}) < 0}) exitWith {};

// --- Suffix for each slot. An item matches by class name, or by inheriting from a listed class
private _newWeapon = getText (_cfgWeapons >> _weapon >> "baseWeapon");
{
	private _item = switch (toLower configName _x) do {
		case "muzzleslot": {_muzzleItem};
		case "cowsslot": {_opticItem};
		case "pointerslot": {_pointerItem};
		case "underbarrelslot": {_underItem};
		default {""};
	};

	if (_item isNotEqualTo "") then {
		private _types = "true" configClasses _x;
		private _names = _types apply {(configProperties [_x >> "compatibleItems", "true", true]) apply {configName _x}};
		private _type = _names findIf {(_x findIf {_x == _item}) > -1};
		if (_type < 0) then {
			_type = _names findIf {(_x findIf {_item isKindOf [_x, _cfgWeapons]}) > -1};
		};
		if (_type > -1) then {
			_newWeapon = _newWeapon + "_" + configName (_types # _type);
		};
	};
} forEach _slotConfigs;

if (_newWeapon == _weapon) exitWith {};
if !(isClass (_cfgWeapons >> _newWeapon)) exitWith {
	diag_log text format ["[73STB] weaponTypeChange: %1 has no class %2", _weapon, _newWeapon];
};

_unit setVariable ["STB73_weaponTypeChanging", true];

// --- Second muzzle of the new class (launcher), "" if it has none
private _muzzle2 = (getArray (_cfgWeapons >> _newWeapon >> "muzzles")) param [1, ""];

private _selected = currentWeapon _unit == _weapon;

_unit removeWeapon _weapon;
_unit addWeapon _newWeapon;

// --- addWeapon loads magazines from the inventory by itself, put those back
private _loaded = (getUnitLoadout _unit) select [0, 3];
_loaded = _loaded # (_loaded findIf {(_x param [0, ""]) == _newWeapon});
{
	_x params ["_muzzle", "_loadedMagazine"];
	if (_loadedMagazine isNotEqualTo []) then {
		_unit removeWeaponItem [_muzzle, _loadedMagazine # 0];
		_unit addMagazine _loadedMagazine;
	};
} forEach [[_newWeapon, _loaded # 4], [_muzzle2, _loaded # 5]];

// --- Same attachments and magazines as before
{
	if (_x isNotEqualTo "") then {
		_unit addWeaponItem [_newWeapon, _x, true];
	};
} forEach [_muzzleItem, _pointerItem, _opticItem, _underItem];

if (_magazine isNotEqualTo []) then {
	_unit addWeaponItem [_newWeapon, _magazine, true];
};

if (_magazine2 isNotEqualTo []) then {
	if (_muzzle2 isNotEqualTo "" && {(_magazine2 # 0) in compatibleMagazines [_newWeapon, _muzzle2]}) then {
		_unit addWeaponItem [_newWeapon, _magazine2 + [_muzzle2], true];
	} else {
		// --- Launcher was taken off, keep its rounds. On the ground if there is no room for them
		_magazine2 params ["_class", "_rounds"];
		if (_unit canAdd _class) then {
			_unit addMagazine _magazine2;
		} else {
			private _holder = createVehicle ["GroundWeaponHolder", getPosATL _unit, [], 0, "CAN_COLLIDE"];
			_holder setPosATL getPosATL _unit;
			_holder addMagazineAmmoCargo [_class, 1, _rounds];
		};
	};
};

if (_selected) then {
	_unit selectWeapon _newWeapon;
};

_unit setVariable ["STB73_weaponTypeChanging", nil];
