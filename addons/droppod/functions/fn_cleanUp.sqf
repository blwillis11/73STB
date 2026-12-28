/*
    Removes used pods when nobody needs them any more: empty, and no player within 50 m. Server only.

    0: ARRAY  - the pods
    1: NUMBER - minutes from now until the first look, 0: never
*/
params ["_pods", "_minutes"];
if (!isServer || {_minutes <= 0}) exitWith {};

[_pods, _minutes] spawn {
    params ["_pods", "_minutes"];
    sleep (60 * _minutes);
    while {_pods = _pods select {!isNull _x}; _pods isNotEqualTo []} do {
        {
            private _pod = _x;
            if (isNull gunner _pod && {allPlayers findIf {_x distance _pod < 50} < 0}) then {deleteVehicle _pod};
        } forEach _pods;
        sleep 30;
    };
};
