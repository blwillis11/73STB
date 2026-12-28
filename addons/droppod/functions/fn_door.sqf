/*
    Works the doors of a pod.

    0: OBJECT - the pod
    1: STRING - "open": all three swing open, "close": they swing shut, "blow": the front one is thrown off and the side ones open

    Server only.
*/
params ["_pod", ["_what", "open"]];
if (!isServer || {isNull _pod}) exitWith {};

private _open = parseNumber (_what != "close");
_pod animateSource ["left_door_rotation", _open];
_pod animateSource ["right_door_rotation", _open];

if (_what == "blow" && {_pod animationSourcePhase "main_door_hide" < 0.5}) then {
    // Swap the door for a loose one in the same place. The numbers are the middle of the door in the pod.
    private _door = createVehicle ["STB73_DropPod_Door", [0, 0, 500], [], 0, "CAN_COLLIDE"];
    _door disableCollisionWith _pod;
    _door setVectorDirAndUp [vectorDir _pod, vectorUp _pod];
    _door setPosWorld (_pod modelToWorldVisualWorld [0, 0.24, 1.912]);
    _pod animateSource ["main_door_hide", 1, true];
    _door setVelocityModelSpace [random 2 - 1, 11, 4];
    _door addTorque (_pod vectorModelToWorld [-150 - random 150, 0, random 60 - 30]);
    [_pod, ["STB73_DropPod_door", 400]] remoteExecCall ["say3D", 0];
    [_door] spawn {
        params ["_door"];
        sleep 300;
        deleteVehicle _door;
    };
} else {
    _pod animateSource ["main_door_rotation", _open];
};
_pod lock 0;
