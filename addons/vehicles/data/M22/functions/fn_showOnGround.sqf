/*
 * Draws the packed Hooligan where one lies on the ground near the player. The launcher's own model only shows in the hands,
 * see model.cfg. Runs twice a second on every machine with a screen. Nothing goes over the network.
 */
private _launchers = ["STB73_M22_Hooligan_Carry", "STB73_M22_Hooligan_Shoulder"];
private _near = (nearestObjects [positionCameraToWorld [0, 0, 0], ["WeaponHolder", "WeaponHolderSimulated"], 150]) select {
    (weaponCargo _x) findIf { _x in _launchers } >= 0
};

STB73_onGround = STB73_onGround select {
    _x params ["_holder", "_shown"];
    private _keep = !isNull _holder && {_holder in _near};
    if (!_keep) then { deleteVehicle _shown; };
    _keep
};
private _known = STB73_onGround apply { _x select 0 };
{
    private _shown = createSimpleObject ["\z\73STB\addons\vehicles\data\M22\stb73_mortar60_worn.p3d", getPosASL _x, true];
    STB73_onGround pushBack [_x, _shown];
} forEach (_near - _known);

{
    _x params ["_holder", "_shown"];
    // Flat on its frame, legs up. The frame is 0.04 m from the model's origin, along its direction
    private _pos = getPosASL _holder;
    private _hit = lineIntersectsSurfaces [_pos vectorAdd [0, 0, 0.5], _pos vectorAdd [0, 0, -1.5], _holder, _shown, true, 1, "ROADWAY", "FIRE"];
    private _up = [0, 0, 1];
    if (_hit isNotEqualTo []) then { _pos = _hit select 0 select 0; _up = _hit select 0 select 1; };
    _shown setVectorDirAndUp [_up, vectorNormalized ((vectorDir _holder) vectorDiff (_up vectorMultiply ((vectorDir _holder) vectorDotProduct _up)))];
    _shown setPosWorld ((getPosWorld _shown) vectorAdd ((_pos vectorAdd (_up vectorMultiply -0.03)) vectorDiff (_shown modelToWorldWorld [0, 0, 0])));
} forEach STB73_onGround;
