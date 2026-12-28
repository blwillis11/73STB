/*
    Sends soldiers down in drop pods, one each. The first lands on the spot, the others in a ring around it.
    AI blow the door and get out by themselves. Players do it from the action menu once they are down.

    0: ARRAY  - where to land
    1: ARRAY  - the soldiers, AI or players, already on the map
    2: NUMBER - start height in meters over the ground (Default: 3000)
    3: NUMBER - how far apart the pods land, in meters (Default: 18)

    Returns the pods. Server only.

    Example: [getMarkerPos "drop", units _group] call STB73_DropPod_fnc_drop
*/
params ["_center", "_soldiers", ["_height", 3000], ["_spread", 18]];

if (!isServer) exitWith {[]};

private _pods = [];
private _others = (count _soldiers - 1) max 1;
{
    private _soldier = _x;
    private _wanted = _center;
    if (_forEachIndex > 0) then {
        _wanted = _center getPos [_spread * (0.8 + random 0.4), 360 / _others * _forEachIndex + random 15];
    };
    private _place = [_wanted, _pods apply {_x getVariable "STB73_DropPod_ground"}] call STB73_DropPod_fnc_placeFor;

    // Staggered, so they come down one after another
    private _start = +_place;
    _start set [2, (_place select 2) + _height + 60 * _forEachIndex + random 40];

    private _pod = createVehicle ["STB73_DropPod", [0, 0, 1000 + 20 * _forEachIndex], [], 0, "CAN_COLLIDE"];
    _pod allowDamage false;
    _pod setDir (if (_forEachIndex > 0) then {_center getDir _place} else {random 360});
    _pod setPosASL _start;
    _pod setVariable ["STB73_DropPod_ground", _place, true];
    _pod setVariable ["STB73_DropPod_falling", true, true];
    _pod setVariable ["STB73_DropPod_soldier", _soldier];

    [_soldier, false] remoteExecCall ["allowDamage", _soldier];
    [_soldier, _pod] remoteExecCall ["moveInGunner", _soldier];
    _pod lock 2;

    [_pod, _place] remoteExecCall ["STB73_DropPod_fnc_fall", 0];
    _pods pushBack _pod;
} forEach _soldiers;

{
    _x addCuratorEditableObjects [_pods, true];
} forEach allCurators;

_pods
