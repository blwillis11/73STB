/*
    Works the doors of a pod.

    0: OBJECT - the pod
    1: STRING - "open": all three swing open, "close": they swing shut,
                "blow": the bolts go, and 1.5 seconds later the front one flies off, the side ones open and whoever sits in the pod gets out

    Server only.
*/
params ["_pod", ["_what", "open"]];
if (!isServer || {isNull _pod}) exitWith {};

if (_what == "blow" && {_pod animationSourcePhase "main_door_hide" < 0.5}) exitWith {
    if (_pod getVariable ["STB73_DropPod_blowing", false]) exitWith {};
    _pod setVariable ["STB73_DropPod_blowing", true];
    [_pod, 3.4] call STB73_DropPod_fnc_loosen;      // before the doors move, or they start with a jerk
    // The sounds of OPTRE's HEV door
    private _place = getPosASL _pod;
    playSound3D ["OPTRE_FunctionsLibrary\sound\OPTRE_HEV_DoorBolts.ogg", _pod, false, _place, 1.5, 1, 350];
    playSound3D [
        selectRandom ["OPTRE_FunctionsLibrary\sound\OPTRE_HEV_SteamVent_01.ogg", "OPTRE_FunctionsLibrary\sound\OPTRE_HEV_SteamVent_02.ogg"],
        _pod, false, _place, 1, 1, 250
    ];
    [{
        params ["_pod"];
        if (isNull _pod) exitWith {};
        // Swap the door for a loose one in the same place. The numbers are the middle of the door in the pod.
        private _door = createVehicle ["STB73_DropPod_Door", [0, 0, 500], [], 0, "CAN_COLLIDE"];
        _door disableCollisionWith _pod;
        _door setVectorDirAndUp [vectorDir _pod, vectorUp _pod];
        _door setPosWorld (_pod modelToWorldVisualWorld [0, 0.24, 1.912]);
        _pod animateSource ["main_door_hide", 1, true];
        _pod animateSource ["left_door_rotation", 1];
        _pod animateSource ["right_door_rotation", 1];
        _door setVelocityModelSpace [random 2 - 1, 11, 4];
        _door addTorque (_pod vectorModelToWorld [-150 - random 150, 0, random 60 - 30]);
        playSound3D ["OPTRE_core\data\sounds\OPTRE_Sounds_HEV_Pop.ogg", _pod, false, getPosASL _pod, 5, 1, 250];
        [_pod, 0] remoteExecCall ["lock", _pod];
        // Out behind it
        [{
            params ["_pod"];
            private _soldier = gunner _pod;
            if (!alive _soldier) exitWith {};
            private _out = _pod modelToWorld [0, 2.6, 0];
            _out set [2, 0];
            [[_soldier, _out, getDir _pod], {
                params ["_soldier", "_out", "_direction"];
                // The hull and the loose door can bump into whoever steps out, so nothing hurts for the first two seconds
                private _canBeHurt = isDamageAllowed _soldier;
                _soldier allowDamage false;
                if (_canBeHurt) then {
                    [{_this allowDamage true}, _soldier, 2] call CBA_fnc_waitAndExecute;
                };
                moveOut _soldier;
                _soldier setPosATL _out;
                _soldier setDir _direction;
            }] remoteExec ["call", _soldier];
        }, [_pod], 0.8] call CBA_fnc_waitAndExecute;
        [{deleteVehicle _this}, _door, 300] call CBA_fnc_waitAndExecute;
    }, [_pod], 1.5] call CBA_fnc_waitAndExecute;
};

private _open = parseNumber (_what != "close");
[_pod, 1.9] call STB73_DropPod_fnc_loosen;
_pod animateSource ["left_door_rotation", _open];
_pod animateSource ["right_door_rotation", _open];
_pod animateSource ["main_door_rotation", _open];
[_pod, 0] remoteExecCall ["lock", _pod];
