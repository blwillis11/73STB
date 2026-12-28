/*
    Finds ground for one pod: dry, not too steep, clear of buildings, walls and the other pods, also of those still on their way
    down, whoever sent them. Server only.

    0: ARRAY - where it should land

    Returns the place, ASL, and keeps other pods away from it. If nothing near is free, the nearest place without another pod.
*/
#define APART 5     // meters between two pods
#define KEPT 180    // seconds a place stays taken: longer than any drop. After that the pod itself stands there

params ["_wanted"];
if (isNil "STB73_DropPod_places") then {STB73_DropPod_places = []};     // [place, until when]
STB73_DropPod_places = STB73_DropPod_places select {(_x select 1) > time};

private _found = [];
private _second = [];
for "_try" from 0 to 60 do {
    private _spot = _wanted getPos [_try * 0.8, _try * 137.5];
    if (
        !surfaceIsWater _spot
        && {STB73_DropPod_places findIf {(_x select 0) distance2D _spot < APART} < 0}
        && {nearestObjects [_spot, ["STB73_DropPod"], APART] isEqualTo []}
    ) then {
        private _asl = [_spot select 0, _spot select 1, getTerrainHeightASL _spot];
        if (_second isEqualTo []) then {_second = _asl};
        if (
            (surfaceNormal _spot) select 2 > 0.85
            && {nearestObjects [_spot, ["House", "Wall", "LandVehicle"], 6] isEqualTo []}
            && {nearestTerrainObjects [_spot, ["TREE", "ROCK", "ROCKS", "WALL", "FENCE", "BUILDING", "HOUSE"], 4, false, true] isEqualTo []}
        ) then {
            _found = _asl;
        };
    };
    if (_found isNotEqualTo []) exitWith {};
};
if (_found isEqualTo []) then {_found = _second};
if (_found isEqualTo []) then {
    _found = [_wanted select 0, _wanted select 1, (getTerrainHeightASL _wanted) max 0];
};
STB73_DropPod_places pushBack [_found, time + KEPT];
_found
