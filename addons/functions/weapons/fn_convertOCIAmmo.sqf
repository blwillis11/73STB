/*
	    File: fn_convertOCIAmmo.sqf
	
	    Converts any magazine beginning with OCI_
	    into its STB73_ equivalent while preserving ammo count.
	
	    Example:
	        OCI_200rnd_762x51_Mag
	        ->
	        STB73_200rnd_762x51_Mag
*/

params ["_unit"];
// Only convert ammo for player-controlled units
if !isPlayer _unit exitWith {};

// Exclude Zeus/Curator controllers
if not isNull (getAssignedCuratorLogic _unit) exitWith {};

private _mags = magazinesAmmoFull _unit;

private _converted = [];

{
	_x params ["_magClass", "_ammo"];

	if (_magClass find "OCI_" == 0) then {
		private _replacement =
		"STB73_" + (_magClass select [4]);

		if (isClass (configFile >> "CfgMagazines" >> _replacement)) then {
			_converted pushBack [_magClass, _replacement, _ammo];
		};
	};
}
forEach _mags;

{
	_x params ["_oldMag"];

	_unit removeMagazines _oldMag;
}
forEach (_converted arrayIntersect _converted apply {
	_x select 0
});

// A magazine that is still there is loaded in a weapon, so it must not be replaced as well
private _left = (magazinesAmmoFull _unit) apply {
	[_x select 0, _x select 1]
};

{
	_x params ["_oldMag", "_newMag", "_ammo"];

	private _index = _left find [_oldMag, _ammo];
	if (_index >= 0) then {
		_left deleteAt _index;
	} else {
		_unit addMagazine [_newMag, _ammo];
	};
}
forEach _converted;
