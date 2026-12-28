/*
    Flies one pod down. Runs on every machine, because the pod belongs to the machine of the player inside it:
    the machine that owns the pod moves it, the server puts the air brake on and takes it off, and every player sees smoke and hears it.

    0: OBJECT - the pod
    1: ARRAY  - where it lands, ASL
*/
params ["_pod", "_ground"];
if (isNull _pod) exitWith {};

#define BRAKE_OPEN 420
#define BRAKE_GONE 55
#define SMOKE_START 4.6     // above the pod's foot, inside the flames
#define PUFFS 0.35          // meters from one puff of smoke to the next
#define PUFFS_AFAR 0.7

private _effects = [];
private _smokeFrom = [];    // where the last puff was, empty without a screen
// The flames are a part of the pod's model, so they keep up with it
if (isServer) then {_pod animateSource ["jets_hide", 0, true]};
if (hasInterface) then {
    _smokeFrom = _pod modelToWorldVisualWorld [0, -0.633, SMOKE_START];
    _effects pushBack (_pod say3D ["STB73_DropPod_fall", 900]);
};

[{
    params ["_state", "_handle"];
    _state params ["_pod", "_ground", "_effects", "_phase", "_timeOut", "_checked", "_last", "_smokeFrom", "_flamesNow"];

    private _over = !alive _pod || {!(_pod getVariable ["STB73_DropPod_falling", false])};
    if (_over || {time > _timeOut}) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        {deleteVehicle _x} forEach _effects;
        if (isServer) then {
            _pod animateSource ["brake_hide", 1, true];
            _pod animateSource ["jets_hide", 1, true];
        };
        if (!_over && {isServer}) then {[_pod] call STB73_DropPod_fnc_land};
    };

    private _height = ((getPosASLVisual _pod) select 2) - (_ground select 2);

    // Flames bright enough to stand out from the sky by day, and not a solid shape at night. Seen on this machine only, so
    // everyone sets it. Looked at all the way down: right after a change of time the game still tells the old light.
    if (hasInterface && {_phase == 0}) then {
        private _light = getLighting select 1;
        private _flames = switch (true) do {
            case (_light > 20000): {"_noon"};
            case (_light > 3000): {"_day"};
            case (_light > 30): {"_dusk"};
            default {""};
        };
        if (_flames != _flamesNow) then {
            _pod setObjectMaterial [4, format ["\z\73STB\addons\droppod\data\droppod_flame%1.rvmat", _flames]];
            _state set [8, _flames];
        };
    };

    // Smoke from the end of the flames, puff by puff along the way since the last picture. A particle source on a pod
    // this fast leaves separate balls: it makes all the puffs of one picture in the same place.
    if (_smokeFrom isNotEqualTo []) then {
        private _to = _pod modelToWorldVisualWorld [0, -0.633, SMOKE_START];
        private _path = _to vectorDiff _smokeFrom;
        private _length = vectorMagnitude _path;
        private _step = [PUFFS, PUFFS_AFAR] select (_pod distance positionCameraToWorld [0, 0, 0] > 500);
        if (_length > 100) exitWith {_state set [7, _to]};  // moved, not flown
        private _count = floor (_length / _step);
        if (_count < 1) exitWith {};
        private _thick = [0.5, 1] select (getLighting select 1 > 30);   // black against the sky at night
        private _along = _path vectorMultiply (_step / _length);
        for "_i" from 1 to _count do {
            _smokeFrom = _smokeFrom vectorAdd _along;
            private _grey = random 0.08;
            drop [
                // The soft wisps of the game's own missile trails
                ["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 0], "", "Billboard", 1, 3 + random 2,
                ASLToAGL (_smokeFrom vectorAdd (_pod vectorModelToWorldVisual [random 1 - 0.5, random 0.4 - 0.2, 0])),
                [random 1 - 0.5, random 1 - 0.5, 2 + random 1], random 1, 1.28, 1, 0.02, [2.4, 4, 6, 8.5],
                ([[0.7, 0.32], [0.75, 0.22], [0.8, 0.1], [0.85, 0]] apply {
                    private _shade = (_x select 0) + _grey;
                    [_shade, _shade, _shade, (_x select 1) * _thick]
                }),
                [1], 0.1, 0.2, "", "", "", random 360
            ];
        };
        _state set [7, _smokeFrom];
    };

    // Fast until the air brake is out, then slower and slower, and a hard landing at the end
    if (local _pod) then {
        private _speed = if (_height > BRAKE_GONE) then {
            linearConversion [BRAKE_OPEN - 40, BRAKE_GONE, _height, 160, 30, true]
        } else {
            linearConversion [BRAKE_GONE, 8, _height, 30, 14, true]
        };
        if (_height < _speed * diag_deltaTime * 1.5 + 0.2 || {_height < 6 && {isTouchingGround _pod}}) then {
            _pod setVelocity [0, 0, 0];
            _pod setPosASL _ground;
            if !(_pod getVariable ["STB73_DropPod_reported", false]) then {
                _pod setVariable ["STB73_DropPod_reported", true];
                [_pod] remoteExecCall ["STB73_DropPod_fnc_land", 2];
            };
        } else {
            // Stay over the landing spot
            private _position = getPosASL _pod;
            _pod setVelocity [
                ((_ground select 0) - (_position select 0)) * 2,
                ((_ground select 1) - (_position select 1)) * 2,
                -_speed
            ];
            // Only when it tips over: done every frame it stops the pod in the air
            if ((vectorUp _pod) select 2 < 0.97) then {
                _pod setVectorUp [0, 0, 1];
            };
            // And if it stops anyway, move it on
            if (time > _checked + 0.5) then {
                if (_last - _height < _speed * 0.1) then {
                    _pod setPosASL (_position vectorAdd [0, 0, -_speed * (time - _checked)]);
                };
                _state set [5, time];
                _state set [6, _height];
            };
        };
    };

    if (_phase == 0 && {_height < BRAKE_OPEN}) then {
        _state set [3, 1];
        if (isServer) then {
            // The rockets stop here, or their flames cut through the open brake
            _pod animateSource ["jets_hide", 1, true];
            _pod animateSource ["brake_hide", 0, true];
            _pod animateSource ["brake_deploy", 1];
        };
        if (hasInterface) then {
            _pod say3D ["STB73_DropPod_brake", 700];
            if (player in _pod) then {addCamShake [6, 2.5, 18]};
        };
    };

    if (_phase == 1 && {_height < BRAKE_GONE}) then {
        _state set [3, 2];
        if (isServer) then {
            // Torn off and thrown up and to the side: a loose one takes the place of the one on the pod.
            // That one needs a moment to vanish, otherwise both show at once.
            _pod animateSource ["brake_hide", 1, true];
            [{
                params ["_pod"];
                private _brake = createVehicle ["STB73_DropPod_Brake", [0, 0, 500], [], 0, "CAN_COLLIDE"];
                _brake disableCollisionWith _pod;
                _brake animateSource ["brake_deploy", 1, true];
                _brake setVectorDirAndUp [vectorDir _pod, vectorUp _pod];
                _brake setPosWorld (_pod modelToWorldVisualWorld [0, -0.633, 4.17]);
                _brake setVelocity [random 8 - 4, random 8 - 4, 14];
                _brake addTorque [random 200 - 100, random 200 - 100, 0];
                [_brake] spawn {
                    params ["_brake"];
                    sleep 8;
                    deleteVehicle _brake;
                };
            }, [_pod], 0.05] call CBA_fnc_waitAndExecute;
        };
    };
}, 0, [_pod, _ground, _effects, 0, time + 120, time + 1, 1e6, _smokeFrom, "none"]] call CBA_fnc_addPerFrameHandler;
