/*
    A pod that was placed in Eden or by Zeus, or came back by respawn, stands with its doors open, ready to climb in.
    One that is locked keeps them shut. So does one that drops. Server only.

    0: OBJECT - the pod
*/
params ["_pod"];
if (!isServer) exitWith {};

private _fnc_open = {
    params ["_pod"];
    if (!alive _pod
        || {locked _pod > 1}
        || {_pod getVariable ["STB73_DropPod_falling", false]}
        || {_pod getVariable ["STB73_DropPod_sealed", false]}
        || {_pod getVariable ["STB73_DropPod_landed", false]}
    ) exitWith {};
    // Open at once, they don't swing
    {_pod animateSource [_x, 1, true]} forEach ["left_door_rotation", "right_door_rotation", "main_door_rotation"];
};

// Before the players see it, or for a pod made during the mission: once it is known whether it was made for a drop
if (time > 0) then {[_fnc_open, [_pod], 2] call CBA_fnc_waitAndExecute} else {[_pod] call _fnc_open};
