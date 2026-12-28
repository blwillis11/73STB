/*
    Moves a soldier from the pod they sit in into another one. Runs on the soldier's own machine.

    0: OBJECT - the soldier
    1: OBJECT - the new pod
    2: STRING - its network id, to find it when it reaches this machine later than this call
*/
params ["_soldier", "_pod", ["_id", ""]];
if (!canSuspend) exitWith {_this spawn STB73_DropPod_fnc_changePod};

// A new pod can take a moment to reach this machine, longer with many of them
private _until = time + 6;
waitUntil {
    if (isNull _pod && {_id != ""}) then {_pod = objectFromNetId _id};
    !isNull _pod || time > _until
};
if (isNull _pod || {!alive _soldier}) exitWith {};

// The computer's soldiers don't get out of a locked pod, only players do
private _old = vehicle _soldier;
if (_old != _soldier) then {
    [_old, 0] remoteExecCall ["lock", _old];
    private _unlocked = time + 1;
    waitUntil {locked _old < 2 || {time > _unlocked}};
    unassignVehicle _soldier;
    [_soldier] orderGetIn false;    // or a group led by a player stays seated
    moveOut _soldier;
};
sleep 0.5;  // the screens of the old pod switch off first, see fn_leaderCamera.sqf
private _tries = 0;
while {_tries < 10 && {alive _soldier} && {!isNull _pod} && {vehicle _soldier != _pod}} do {
    if (vehicle _soldier == _soldier) then {
        _soldier assignAsGunner _pod;
        [_soldier] orderGetIn true;
        _soldier moveInGunner _pod;
    } else {
        moveOut _soldier;
    };
    _tries = _tries + 1;
    sleep 0.3;
};
if (alive _soldier && {vehicle _soldier != _pod}) then {
    diag_log text format ["[73rd STB Drop Pod] %1 is stuck: in %2, locked %3", _soldier, vehicle _soldier, locked vehicle _soldier];
};
