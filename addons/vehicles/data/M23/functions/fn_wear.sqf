/*
 * Draws the folded Gurrier and its back frame on soldiers who carry it, and hides their backpack meanwhile.
 * Runs on every machine with a screen, for every soldier. Nothing goes over the network: each machine looks at what the
 * soldiers carry, so it also works for players who join later. Only the look of the backpack changes. It stays on, with its contents.
 *
 * Arguments:
 * 0: Look for new carriers too <BOOL>
 */
params ["_search"];
if (_search) then {
    private _known = STB73_M23_carriers apply { _x select 0 };
    {
        if ((secondaryWeapon _x == "STB73_M23_Gurrier_Carry" || {CBA_missionTime < (_x getVariable ["STB73_M23_frameUntil", -1])}) && {!(_x in _known)}) then {
            STB73_M23_carriers pushBack [_x, objNull, objNull, objNull];      // soldier, hidden backpack, drawn mortar, drawn frame
        };
    } forEach (allUnits + allDeadMen);
};

// Both models share one origin. The place comes from model\scripts\worn.py, set against the real ODST and Marine armour
private _put = {
    params ["_unit", "_file"];
    private _new = createSimpleObject ["\z\73STB\addons\vehicles\data\M23\" + _file, getPosASL _unit, true];
    _unit disableCollisionWith _new;
    _new attachTo [_unit, [-0.003, -0.21, -0.076], "spine3", true];
    _new setVectorDirAndUp [[0, -0.9962, -0.0872], [-1, 0, 0]];
    _new
};

STB73_M23_carriers = STB73_M23_carriers select {
    _x params ["_unit", "_bag", "_shown", "_frame"];
    private _carries = !isNull _unit && {secondaryWeapon _unit == "STB73_M23_Gurrier_Carry"};
    // During set-up and packing the frame stays on, and those moves draw the mortar themselves
    private _wears = _carries || {!isNull _unit && {CBA_missionTime < (_unit getVariable ["STB73_M23_frameUntil", -1])}};

    // The backpack we hid comes back as soon as it is off this soldier, or the mortar is.
    // A soldier who swapped to the M22 Hooligan keeps it hidden: that mod hides it too, and shows it again itself
    private _worn = [objNull, backpackContainer _unit] select _wears;
    if (_bag isNotEqualTo _worn) then {
        private _m22 = !isNull _unit && {_bag isEqualTo backpackContainer _unit} && {
            secondaryWeapon _unit in ["STB73_M22_Hooligan_Carry", "STB73_M22_Hooligan_Shoulder"]
            || {CBA_missionTime < (_unit getVariable ["STB73_bagUntil", -1])}
        };
        if (!isNull _bag && {!_m22}) then { _bag hideObject false; };
        _x set [1, _worn];
    };
    // Checked every time, because the M22 shows the backpack when a soldier swaps from it to this one
    if (!isNull _worn && {!isObjectHidden _worn}) then { _worn hideObject true; };

    private _seen = _wears && {isNull objectParent _unit} && {!isObjectHidden _unit};
    private _draw = _seen && _carries && {currentWeapon _unit != "STB73_M23_Gurrier_Carry"};      // in the hands Arma draws it
    if (_draw && {isNull _shown}) then { _x set [2, [_unit, "stb73_m23_worn.p3d"] call _put]; };
    if (!_draw && {!isNull _shown}) then { deleteVehicle _shown; };

    // The clips sit right beside the eyes, so the wearer does not see the frame in first person. Other cameras still do
    private _framed = _seen && STB73_M23_hasFrame && {!(
        _unit isEqualTo focusOn && {cameraView in ["INTERNAL", "GUNNER"]}
        && {(positionCameraToWorld [0, 0, 0]) distance (ASLToAGL eyePos _unit) < 0.6}
    )};
    if (_framed && {isNull _frame}) then { _x set [3, [_unit, "stb73_m23_frame.p3d"] call _put]; };
    if (!_framed && {!isNull _frame}) then { deleteVehicle _frame; };

    _wears
};
