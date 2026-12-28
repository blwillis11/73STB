/*
	Swaps the player's backpack for another one and keeps what is in it, with the ammo left in each magazine
	and the attachments on each weapon.

	Parameter(s):
	_this select 0: STRING - class of the new backpack
*/
params ["_backpack"];

private _old = backpackContainer player;
private _items = getItemCargo _old;
private _magazines = magazinesAmmoCargo _old;
private _weapons = weaponsItemsCargo _old;

removeBackpack player;
player addBackpack _backpack;

private _new = backpackContainer player;
clearItemCargoGlobal _new;
clearMagazineCargoGlobal _new;
clearWeaponCargoGlobal _new;

_items params ["_classes", "_counts"];
{
	_new addItemCargoGlobal [_x, _counts select _forEachIndex];
} forEach _classes;
{
	_x params ["_class", "_ammo"];
	_new addMagazineAmmoCargo [_class, 1, _ammo];
} forEach _magazines;
{
	_new addWeaponWithAttachmentsCargoGlobal [_x, 1];
} forEach _weapons;
