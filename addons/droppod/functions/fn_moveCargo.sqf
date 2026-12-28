/*
    Puts everything stored in one container into another, with attachments, loaded magazines, rounds left, and what is inside of
    backpacks, vests and uniforms. The first one is empty afterwards. All in one go, so nothing can be taken out in between and
    nothing ends up in both.

    0: OBJECT - from
    1: OBJECT - to
*/
params ["_from", "_to"];
if (isNull _from || {isNull _to}) exitWith {};

private _fnc_empty = {
    params ["_container"];
    clearWeaponCargoGlobal _container;
    clearMagazineCargoGlobal _container;
    clearItemCargoGlobal _container;
    clearBackpackCargoGlobal _container;
};
private _fnc_copy = {
    params ["_from", "_to"];
    {_to addWeaponWithAttachmentsCargoGlobal [_x, 1]} forEach weaponsItemsCargo _from;
    {_to addMagazineAmmoCargo [_x select 0, 1, _x select 1]} forEach magazinesAmmoCargo _from;
    {_to addItemCargoGlobal [_x, 1]} forEach itemCargo _from;
    {_to addBackpackCargoGlobal [_x, 1]} forEach backpackCargo _from;

    // Backpacks can come with things in them, so each is emptied before it is filled
    private _new = everyContainer _to;
    {
        _x params ["_class", "_inside"];
        private _index = _new findIf {(_x select 0) == _class};
        if (_index >= 0) then {
            private _target = (_new deleteAt _index) select 1;
            [_target] call _fnc_empty;
            [_inside, _target] call _fnc_copy;
        };
    } forEach everyContainer _from;
};
isNil {
    [_from, _to] call _fnc_copy;
    [_from] call _fnc_empty;
};
