/*
    Sends soldiers down in drop pods, one each. The first lands on the spot, the others in rings around it.
    AI blow the door and get out by themselves. Players do it from the action menu once they are down.

    0: ARRAY  - where to land
    1: ARRAY  - the soldiers, AI or players, already on the map
    2: NUMBER - start height in meters over the ground (Default: 3000)
    3: NUMBER - how far apart the pods land, in meters (Default: 18)
    4: NUMBER - minutes until the used pods are removed, when empty and with no player within 50 m. 0: never (Default: 10)

    Returns the pods. Server only.

    Example: [getMarkerPos "drop", units _group] call STB73_DropPod_fnc_drop
*/
params ["_center", "_soldiers", ["_height", 3000], ["_spread", 18], ["_cleanUp", 10]];

if (!isServer) exitWith {[]};

remoteExecCall ["STB73_DropPod_fnc_preload", 0];
private _pods = [];
{
    private _soldier = _x;
    private _wanted = [_center, _forEachIndex, count _soldiers, _spread] call STB73_DropPod_fnc_spotFor;
    private _place = [_wanted] call STB73_DropPod_fnc_placeFor;

    // Staggered, so they come down one after another
    private _start = +_place;
    _start set [2, (_place select 2) + _height + 60 * _forEachIndex + random 40];

    private _pod = createVehicle ["STB73_DropPod", [0, 0, 1000 + 20 * _forEachIndex], [], 0, "CAN_COLLIDE"];
    _pod setDir (if (_forEachIndex > 0) then {_center getDir _place} else {random 360});
    [_soldier, _pod] remoteExecCall ["moveInGunner", _soldier];
    [_pod, _soldier, _place, _start] call STB73_DropPod_fnc_start;
    _pods pushBack _pod;
} forEach _soldiers;

{
    _x addCuratorEditableObjects [_pods, true];
} forEach allCurators;

[+_pods, _cleanUp] call STB73_DropPod_fnc_cleanUp;

_pods
