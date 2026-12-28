/*
 * Draws the packed Hooligan and its straps on the backs of soldiers who carry it, and hides their backpack meanwhile.
 * Runs on every machine with a screen, for every soldier. Nothing goes over the network: each machine looks at what the
 * soldiers carry, so it also works for players who join later. Only the look of the backpack changes. It stays on, with its contents.
 *
 * Our set-up, packing and swapping moves draw the mortar themselves. They set on the soldier, on each machine:
 * STB73_moveDraws: that move draws the mortar until this time
 * STB73_bagUntil: keep the backpack hidden and the straps on until this time, even without the mortar in the launcher slot
 *
 * Arguments:
 * 0: Look for new carriers too <BOOL>
 */
params ["_search"];
private _launchers = ["STB73_M22_Hooligan_Carry", "STB73_M22_Hooligan_Shoulder"];
private _now = CBA_missionTime;

if (_search) then {
    private _known = STB73_carriers apply { _x select 0 };
    {
        if ((secondaryWeapon _x in _launchers || {_now < (_x getVariable ["STB73_bagUntil", -1])}) && {!(_x in _known)}) then {
            STB73_carriers pushBack [_x, objNull, objNull, objNull];      // soldier, hidden backpack, drawn mortar, drawn straps
        };
    } forEach (allUnits + allDeadMen);
};

// Both pieces share one origin. The place is from animwork\bagpose.py, set against the real ODST and Marine armour
private _put = {
    params ["_unit", "_file"];
    private _new = createSimpleObject ["\z\73STB\addons\vehicles\data\M22\" + _file, getPosASL _unit, true];
    _unit disableCollisionWith _new;
    _new attachTo [_unit, [-0.003, -0.21, -0.076], "spine3", true];
    _new setVectorDirAndUp [[0, -0.9962, -0.0872], [-1, 0, 0]];
    _new
};

STB73_carriers = STB73_carriers select {
    _x params ["_unit", "_bag", "_shown", "_straps"];
    private _carries = !isNull _unit && {secondaryWeapon _unit in _launchers};
    private _wears = _carries || {!isNull _unit && {_now < (_unit getVariable ["STB73_bagUntil", -1])}};

    // The backpack we hid comes back as soon as it is off this soldier, or the mortar is
    private _worn = [objNull, backpackContainer _unit] select _wears;
    if (_bag isNotEqualTo _worn) then {
        if (!isNull _bag) then { _bag hideObject false; };
        _x set [1, _worn];
    };
    if (!isNull _worn && {!isObjectHidden _worn}) then { _worn hideObject true; };

    private _seen = _wears && {isNull objectParent _unit} && {!isObjectHidden _unit};
    private _draw = _seen && _carries && {currentWeapon _unit != "STB73_M22_Hooligan_Shoulder"} && {_now >= (_unit getVariable ["STB73_moveDraws", -1])};
    if (_draw && {isNull _shown}) then { _x set [2, [_unit, "stb73_mortar60_worn.p3d"] call _put]; };
    if (!_draw && {!isNull _shown}) then { deleteVehicle _shown; };

    // Straps run right past the eyes, so the wearer does not see them in first person
    private _strapped = _seen && STB73_hasStraps && {!(_unit isEqualTo focusOn && {cameraView in ["INTERNAL", "GUNNER"]} && {(positionCameraToWorld [0, 0, 0]) distance (ASLToAGL eyePos _unit) < 0.6})};      // the distance: other cameras still show the straps
    if (_strapped && {isNull _straps}) then { _x set [3, [_unit, "stb73_mortar60_straps.p3d"] call _put]; };
    if (!_strapped && {!isNull _straps}) then { deleteVehicle _straps; };

    _wears
};
