/*
 * Draws the folded Gurrier where one lies on the ground near the player. The launcher's own model only shows in the hands,
 * see model.cfg. Runs twice a second on every machine with a screen. Nothing goes over the network.
 */
private _near = (nearestObjects [positionCameraToWorld [0, 0, 0], ["WeaponHolder", "WeaponHolderSimulated"], 150]) select {
    "STB73_M23_Gurrier_Carry" in weaponCargo _x
};

STB73_M23_onGround = STB73_M23_onGround select {
    _x params ["_holder", "_shown"];
    private _keep = !isNull _holder && {_holder in _near};
    if (!_keep) then { deleteVehicle _shown; };
    _keep
};
private _known = STB73_M23_onGround apply { _x select 0 };
{
    STB73_M23_onGround pushBack [_x, createSimpleObject ["\z\73STB\addons\vehicles\data\M23\stb73_m23_worn.p3d", getPosASL _x, true]];
} forEach (_near - _known);

{
    _x params ["_holder", "_shown"];
    // Flat on its back, sight up, along the slope
    private _pos = getPosASL _holder;
    private _hit = lineIntersectsSurfaces [_pos vectorAdd [0, 0, 0.5], _pos vectorAdd [0, 0, -1.5], _holder, _shown, true, 1, "ROADWAY", "FIRE"];
    private _up = [0, 0, 1];
    if (_hit isNotEqualTo []) then { _pos = _hit select 0 select 0; _up = _hit select 0 select 1; };
    private _side = vectorDir _holder;
    _shown setVectorDirAndUp [_up, vectorNormalized (_side vectorDiff (_up vectorMultiply (_side vectorDotProduct _up)))];
    // The side it lies on is 0.04 m from the origin
    _shown setPosWorld ((getPosWorld _shown) vectorAdd ((_pos vectorAdd (_up vectorMultiply -0.03)) vectorDiff (_shown modelToWorldWorld [0, 0, 0])));
} forEach STB73_M23_onGround;
