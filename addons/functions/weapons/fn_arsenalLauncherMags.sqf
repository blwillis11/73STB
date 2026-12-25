// ACE Arsenal lists magazines for the base weapon only. A rifle class that got its launcher from weaponTypeChange
// (e.g. STB73_arifle_AUGA7_SCQS) is shown as STB73_arifle_AUGA7, which has no second muzzle, so no launcher ammo was offered.
// Fills the magazine tabs again with the class the unit really carries.

if !(hasInterface) exitWith {};

["ace_arsenal_rightPanelFilled", {
	params ["_display", "", "_tab"];

	// --- Primary magazine, secondary magazine, magazines for the current weapons
	if (!(_tab in [3002, 3004, 30]) || {!isNil "STB73_arsenalRefill"}) exitWith {};

	private _weapon = primaryWeapon ace_arsenal_center;
	private _shown = ace_arsenal_currentItems # 0;
	if (_weapon isEqualTo "" || {_weapon == _shown}) exitWith {};

	private _config = configFile >> "CfgWeapons" >> _weapon;
	if !(isClass (_config >> "TCP_weaponTypes")) exitWith {};
	if (getText (_config >> "baseWeapon") != _shown) exitWith {};

	// --- Only while filling: the weapon list on the left needs the base class
	STB73_arsenalRefill = true;
	ace_arsenal_currentItems set [0, _weapon];
	[_display, _display displayCtrl _tab, false] call ace_arsenal_fnc_fillRightPanel;
	ace_arsenal_currentItems set [0, _shown];
	STB73_arsenalRefill = nil;
}] call CBA_fnc_addEventHandler;
