/*
    Finds ground for one pod: dry, not too steep, clear of buildings, walls and the other pods.

    0: ARRAY - where it should land
    1: ARRAY - places already taken, ASL

    Returns the place, ASL. If nothing near is free, the wanted spot itself.
*/
params ["_wanted", ["_taken", []]];

private _found = [];
for "_try" from 0 to 40 do {
    private _spot = _wanted getPos [_try * 0.8, _try * 137.5];
    private _asl = [_spot select 0, _spot select 1, getTerrainHeightASL _spot];
    if (
        !surfaceIsWater _spot
        && {(surfaceNormal _spot) select 2 > 0.85}
        && {_taken findIf {_x distance2D _spot < 5} < 0}
        && {nearestObjects [_spot, ["House", "Wall", "LandVehicle"], 6] isEqualTo []}
        && {nearestTerrainObjects [_spot, ["TREE", "ROCK", "ROCKS", "WALL", "FENCE", "BUILDING", "HOUSE"], 4, false, true] isEqualTo []}
    ) exitWith {
        _found = _asl;
    };
};
if (_found isEqualTo []) then {
    _found = [_wanted select 0, _wanted select 1, (getTerrainHeightASL _wanted) max 0];
};
_found
