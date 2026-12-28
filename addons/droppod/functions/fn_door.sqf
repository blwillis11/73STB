/*
    Works the doors of a pod.

    0: OBJECT - the pod
    1: STRING - "open": all three swing open, "close": they swing shut,
                "blow": the bolts go, and 1.5 seconds later the front one flies off, the side ones open and whoever sits in the pod gets out

    Server only.
*/
#define THROW 5     // meters from the pod to where the blown door comes down
#define BRAKE 4.5   // from here on it is slowed down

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
        // Past whoever gets out, and down about 5 m from the pod: straight ahead, or more to the side if someone or something is there
        private _start = getPosASL _pod;
        private _aim = getDir _pod;
        private _free = [0, 30, -30, 55, -55] findIf {
            private _spot = _start vectorAdd [THROW * sin (_aim + _x), THROW * cos (_aim + _x), 0];
            nearestObjects [ASLToAGL _spot, ["CAManBase", "LandVehicle"], 3] - [_pod] isEqualTo []
        };
        _aim = _aim + ([0, 30, -30, 55, -55] select (_free max 0));
        // In the air for just under a second, in which it tips over by about a right angle: it comes down flat and doesn't roll
        _door setVelocity [5.5 * sin _aim, 5.5 * cos _aim, 2.5];
        private _tips = 1.6 + random 0.4;
        _door setAngularVelocity [_tips * cos _aim, -_tips * sin _aim, random 0.6 - 0.3];
        [{
            params ["_args", "_handle"];
            _args params ["_door", "_start", "_blown"];
            if (isNull _door) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
            private _flown = time - _blown;
            if (_door distance2D _start < BRAKE && {_flown < 1.2}) exitWith {};
            // Down. Speed and spin both have to go, as either one keeps it rolling
            (velocity _door) params ["_east", "_north", "_up"];
            private _spin = angularVelocity _door;
            if (_flown > 4 || {_flown > 1.5 && {vectorMagnitude [_east, _north, _up] < 0.2} && {vectorMagnitude _spin < 0.2}}) exitWith {
                _door setVelocity [0, 0, 0];
                _door setAngularVelocity [0, 0, 0];
                _door awake false;      // lies still until something bumps into it
                [_handle] call CBA_fnc_removePerFrameHandler;
            };
            private _keep = exp (-10 * diag_deltaTime);
            _door setVelocity [_east * _keep, _north * _keep, _up];
            _door setAngularVelocity (_spin vectorMultiply exp (-5 * diag_deltaTime));
        }, 0, [_door, _start, time]] call CBA_fnc_addPerFrameHandler;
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
