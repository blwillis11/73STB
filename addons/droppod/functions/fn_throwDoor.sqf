/*
    Throws the front door of a pod that blows it: it flies a short way, comes down flat about 5 m in front and stays there.
    The way is worked out here and every machine shows it by itself, see fn_flyDoor.sqf. Left to the game's physics the door
    starts inside the hull, which shoots it off at more than 100 m/s.

    0: OBJECT - the pod. Its own door has to be hidden right after this

    Returns the seconds until it is down. Server only.
*/
#define THROW 5         // meters from the pod to where the door lies in the end
#define SLIDE 0.4       // of those, how far it slides over the ground
#define UP 2.3          // m/s at the start
#define SHORTEST 0.85   // seconds in the air on level ground
#define HALF 0.34       // from the middle of the door to its outside, which it lies on
#define GRAVITY 9.81

params ["_pod"];
if (!isServer || {isNull _pod}) exitWith {0};

// Straight ahead, or more to the side if someone or something is there
private _foot = getPosASL _pod;
private _ahead = getDir _pod;
private _ways = [0, 30, -30, 55, -55];
private _free = _ways findIf {
    private _spot = _foot vectorAdd [THROW * sin (_ahead + _x), THROW * cos (_ahead + _x), 0];
    nearestObjects [ASLToAGL _spot, ["CAManBase", "LandVehicle"], 3] - [_pod] isEqualTo []
};
private _aim = _ahead + (_ways select (_free max 0));
private _heading = [sin _aim, cos _aim, 0];

// The ground there, or a deck or roof. Nothing that can drive or walk away from under it
private _spot = _foot vectorAdd (_heading vectorMultiply THROW);
private _ground = [_spot select 0, _spot select 1, getTerrainHeightASL _spot];
private _normal = surfaceNormal _spot;
private _hits = lineIntersectsSurfaces [_spot vectorAdd [0, 0, 3], _spot vectorAdd [0, 0, -50], _pod, objNull, true, 5, "GEOM", "FIRE"];
private _hit = _hits findIf {isNull (_x select 2) || {!((_x select 2) isKindOf "AllVehicles")}};
if (_hit >= 0) then {
    (_hits select _hit) params ["_place", "_slope"];
    _ground = _place;
    if (_slope select 2 > 0.7) then {_normal = _slope};
};

// The numbers are the middle of the door in the pod
private _from = _pod modelToWorldVisualWorld [0, 0.24, 1.912];
private _rest = _ground vectorAdd (_normal vectorMultiply HALF);
private _along = vectorNormalized (_heading vectorDiff (_normal vectorMultiply (_heading vectorDotProduct _normal)));
private _touch = _rest vectorDiff (_along vectorMultiply SLIDE);

// Longer in the air if it goes down, thrown higher if it goes up
private _rise = (_touch select 2) - (_from select 2);
private _time = SHORTEST max ((UP + sqrt ((UP * UP - 2 * GRAVITY * _rise) max 0)) / GRAVITY);
private _up = _rise / _time + GRAVITY * _time / 2;

[_from, _touch, _rest, _ahead, _aim, _normal, _along, _time, _up] remoteExecCall ["STB73_DropPod_fnc_flyDoor", 0];

// The one that stays, for everyone, also those who join later
[{
    params ["_rest", "_normal", "_along"];
    private _door = createSimpleObject ["STB73_DropPod_Door", _rest];
    _door setPosWorld _rest;
    _door setVectorDirAndUp [_normal vectorMultiply -1, _along];
    [{deleteVehicle _this}, _door, 300] call CBA_fnc_waitAndExecute;
}, [_rest, _normal, _along], _time + 0.5] call CBA_fnc_waitAndExecute;

_time
