// Checks the primary weapon after a loadout was applied. That does not trigger SlotItemChanged, so a saved loadout with
// the base weapon and a launcher in the slot would keep the class without the launcher muzzle.
// Runs on every machine: players check themselves, AI is checked where it is local (server, headless client or host).

STB73_fnc_weaponTypeCheck = {
	params ["_unit"];
	if (isNull _unit || {!local _unit}) exitWith {};

	// --- The loadout event also comes for every shot, only look when the weapon or its attachments are different
	private _weapon = primaryWeapon _unit;
	private _attachments = primaryWeaponItems _unit;
	private _state = [_weapon, _attachments];
	if (_state isEqualTo (_unit getVariable ["STB73_weaponTypeState", []])) exitWith {};
	_unit setVariable ["STB73_weaponTypeState", _state];

	// --- The last owner died or dropped the rifle while a sight was swinging aside, finish the swing
	private _rest = getText (configFile >> "CfgWeapons" >> (_attachments param [2, ""]) >> "STB73_restItem");
	if (_rest isNotEqualTo "" && {diag_tickTime > (_unit getVariable ["STB73_opticSwinging", 0])}) then {
		_unit addWeaponItem [_weapon, _rest, true];
	};

	[_unit, "", -1, true, _weapon] call TCP_fnc_weaponTypeChange;
};

// --- AI. One frame later, so loadouts from the mission are on the unit. Only our weapons, others may use fixed classes on purpose
["CAManBase", "initPost", {
	params ["_unit"];
	if (!local _unit) exitWith {};
	[{
		params ["_unit"];
		if (!isPlayer _unit && {((primaryWeapon _unit) select [0, 6]) == "STB73_"}) then {
			[_unit] call STB73_fnc_weaponTypeCheck;
		};
	}, [_unit]] call CBA_fnc_execNextFrame;
}, true, [], true] call CBA_fnc_addClassEventHandler;

if !(hasInterface) exitWith {};

["loadout", {
	params ["_unit"];
	[_unit] call STB73_fnc_weaponTypeCheck;
}, true] call CBA_fnc_addPlayerEventHandler;
