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
// Smoke: [seen from up to this many meters, meters from one puff to the next, their sizes, how thick they are]. Few large puffs:
// thickness and size make up for the gaps, so change them together
#define SMOKE_NEAR [500, 1, [3, 5, 7.5, 10.6], [0.59, 0.43, 0.21, 0]]
#define SMOKE_AFAR [1500, 2.2, [4.4, 7, 10.5, 14], [0.49, 0.35, 0.17, 0]]
#define SMOKE_FARTHEST [4000, 4, [6, 9, 13, 17], [0.59, 0.43, 0.21, 0]]
// Many pods at once: more than FEW get the smoke and flames of far ones and no light of their own, and more than MANY get shorter
// trails. That keeps about 3000 puffs in the air for 28 pods, as many as four pods make
#define FEW 4
#define MANY 8
#define BURNS 5             // reentry flames in each picture
#define BURNS_MANY 2
#define HEARD 6             // pods with their own sound of falling

STB73_DropPod_falls = (missionNamespace getVariable ["STB73_DropPod_falls", 0]) + 1;   // how many come down right now, on this machine
private _effects = [];
private _smokeFrom = [];    // where the last puff was, empty without a screen
// The flames are a part of the pod's model, so they keep up with it
if (isServer) then {_pod animateSource ["jets_hide", 0, true]};
if (hasInterface) then {
    _smokeFrom = _pod modelToWorldVisualWorld [0, -0.633, SMOKE_START];
    if (STB73_DropPod_falls <= HEARD) then {_effects pushBack (_pod say3D ["STB73_DropPod_fall", 900])};
};

[{
    params ["_state", "_handle"];
    _state params ["_pod", "_ground", "_effects", "_phase", "_timeOut", "_checked", "_last", "_smokeFrom", "_flamesNow", "_fire", "_glow", "_shakeAt", "_started", "_heard", "_loopAt", "_seenAt", "_seen", "_seatedAt"];

    private _over = !alive _pod || {!(_pod getVariable ["STB73_DropPod_falling", false])};
    if (_over || {time > _timeOut}) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        STB73_DropPod_falls = STB73_DropPod_falls - 1;
        {deleteVehicle _x} forEach _effects;
        if (isServer) then {
            _pod animateSource ["brake_hide", 1, true];
            _pod animateSource ["jets_hide", 1, true];
        };
        if (!_over && {isServer}) then {[_pod] call STB73_DropPod_fnc_land};
    };

    private _height = ((getPosASLVisual _pod) select 2) - (_ground select 2);
    // Over the network the pod can still be where it was before the server moved it up. Not a landing yet
    if (time < _started + 5 && {_height < 0.5 * (_pod getVariable ["STB73_DropPod_from", 0])} && {vectorMagnitude velocity _pod < 5}) exitWith {};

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
        // From inside of a falling pod it is hardly seen, and all the other pods are close
        private _seated = (vehicle player) getVariable ["STB73_DropPod_falling", false];
        private _distance = _pod distance positionCameraToWorld [0, 0, 0];
        if (_distance > (viewDistance min (SMOKE_FARTHEST select 0))) exitWith {_state set [7, _to]};   // nobody sees it
        (switch (true) do {
            case (!_seated && {STB73_DropPod_falls <= FEW} && {_distance < (SMOKE_NEAR select 0)}): {SMOKE_NEAR};
            case (_distance < (SMOKE_AFAR select 0)): {SMOKE_AFAR};
            default {SMOKE_FARTHEST};
        }) params ["", "_step", "_sizes", "_alphas"];
        if (_length > 100) exitWith {_state set [7, _to]};  // moved, not flown
        private _count = floor (_length / _step);
        if (_count < 1) exitWith {};
        private _thick = [0.5, 1] select (getLighting select 1 > 30);   // black against the sky at night
        private _along = _path vectorMultiply (_step / _length);
        private _shorter = 0.4 max (MANY / STB73_DropPod_falls) min 1;
        for "_i" from 1 to _count do {
            _smokeFrom = _smokeFrom vectorAdd _along;
            private _shade = 0.65 + random 0.08;   // lighter as it spreads
            drop [
                // The soft wisps of the game's own missile trails
                ["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 8, 0], "", "Billboard", 1, (3 + random 2) * _shorter,
                ASLToAGL (_smokeFrom vectorAdd (_pod vectorModelToWorldVisual [random 1 - 0.5, random 0.4 - 0.2, 0])),
                [random 1 - 0.5, random 1 - 0.5, 2 + random 1], random 1, 1.28, 1, 0.02, _sizes,
                (_alphas apply {
                    _shade = _shade + 0.05;
                    [_shade, _shade, _shade, _x * _thick]
                }),
                [1], 0.1, 0.2, "", "", "", random 360
            ];
        };
        _state set [7, _smokeFrom];
    };

    // Inside: the sounds of OPTRE's HEV drop instead of the one from outside
    if (hasInterface && {player in _pod}) then {
        private _fnc_once = {
            params ["_sound", ["_which", ""]];
            if (_sound + _which in _heard) exitWith {};
            _heard pushBack (_sound + _which);
            _effects pushBack (playSound _sound);
        };
        if (_heard isEqualTo []) then {
            {deleteVehicle _x} forEach (_effects select {typeOf _x != "#lightpoint"});
        };
        ["OPTRE_Sounds_Engine"] call _fnc_once;
        ["OPTRE_Sounds_WindLoopNewLong"] call _fnc_once;
        if (time > _started + 21) then {["OPTRE_Sounds_WindLoopNewLong", "again"] call _fnc_once};   // it lasts 22 seconds
        if (_fire isNotEqualTo [] && {_height < _fire select 0}) then {["OPTRE_Sounds_ReEntryBuildUp"] call _fnc_once};
        if (_phase > 0) then {["OPTRE_Sounds_HEV_Chute"] call _fnc_once};
        if (_height < 250) then {["OPTRE_Sounds_HEV_GroundAlarm"] call _fnc_once};
        if (time > _loopAt && {_height > 40} && {_fire isEqualTo [] || {_height < _fire select 0}}) then {
            playSound "OPTRE_sounds_HEV_interiorDropLoop";
            _state set [14, time + 1.5];
        };
    };

    // Reentry: flames that start under the pod with its own speed and stream up around it. Anything attached would trail behind.
    if (hasInterface && {_phase == 0} && {_fire isNotEqualTo []}) then {
        private _burns = _height < (_fire select 0) && {_height > (_fire select 1)};
        if (_burns) then {
            private _alone = STB73_DropPod_falls <= FEW || {player in _pod};
            if (isNull _glow && {_alone}) then {
                _glow = "#lightpoint" createVehicleLocal [0, 0, 0];
                _glow setLightColor [1, 0.45, 0.15];
                _glow setLightAmbient [0.5, 0.2, 0.06];
                _glow setLightAttenuation [2, 4, 4, 0, 9, 60];
                _glow setLightDayLight true;
                _glow lightAttachObject [_pod, [0, 1.5, 1]];
                _effects pushBack _glow;
                _state set [10, _glow];
            };
            // Atmospheric reentry: a faint glow as the pod hits the air, the peak halfway, and it dies away before the air brake
            private _way = linearConversion [_fire select 0, _fire select 1, _height, 0, 1, true];
            private _strength = (linearConversion [0, 0.45, _way, 0.05, 1, true]) min (linearConversion [0.65, 1, _way, 1, 0, true]);
            if (!isNull _glow) then {_glow setLightBrightness ([0, _strength * (2.2 + random 0.8)] select _alone)};
            // As fast as it is really seen to move. The speed it is told to have is higher, and the flames would run ahead of it
            private _foot = getPosASLVisual _pod;
            private _speed = if (_seenAt isEqualTo [] || {diag_deltaTime <= 0}) then {
                velocity _pod
            } else {
                (_foot vectorDiff _seenAt) vectorMultiply (1 / (diag_deltaTime * accTime max 0.001))
            };
            if (_seen isNotEqualTo []) then {_speed = (_seen vectorMultiply 0.8) vectorAdd (_speed vectorMultiply 0.2)};
            _state set [15, _foot];
            _state set [16, _speed];
            // Bright enough to stand out from the sky by day, like the rocket flames
            private _light = getLighting select 1;
            private _bright = _strength * (switch (true) do {
                case (_light > 20000): {20000};
                case (_light > 3000): {7000};
                case (_light > 30): {350};
                default {25};
            });
            for "_i" from 1 to ([BURNS_MANY, BURNS] select _alone) do {
                private _angle = random 360;
                private _out = [sin _angle, cos _angle, 0];
                drop [
                    ["\A3\data_f\ParticleEffects\Universal\Universal", 16, 10, 32, 1], "", "Billboard", 1, 0.3 + random 0.15,
                    ASLToAGL (_foot vectorAdd (_out vectorMultiply (0.5 + random 0.8)) vectorAdd [0, 0, -0.4 - random 0.5]),
                    _speed vectorAdd (_out vectorMultiply 4) vectorAdd [0, 0, 14 + random 6], random 2, 1.275, 1, 0, [1.4, 2.6, 2] apply {_x * (0.4 + 0.6 * _strength)},
                    [[1, 0.55, 0.2, 0.9 * _strength], [1, 0.4, 0.12, 0.75 * _strength], [0.8, 0.2, 0.05, 0]],
                    [1.5 + random 1], 0, 0, "", "", "", random 360, false, 0,
                    [[_bright, _bright * 0.45, _bright * 0.12, 0], [_bright * 0.7, _bright * 0.22, _bright * 0.04, 0], [0, 0, 0, 0]]
                ];
            };
            if (player in _pod && {time > _shakeAt}) then {
                addCamShake [2 * _strength, 1, 11];
                _state set [11, time + 0.6];
            };
        } else {
            if (!isNull _glow) then {_glow setLightBrightness 0};
        };
    };

    // When a player's machine drops out, the server takes over the pod and whoever is left in it. AI climb out at any height then
    if (isServer && {time > _seatedAt}) then {
        _state set [17, time + 0.5];
        private _soldier = _pod getVariable ["STB73_DropPod_soldier", objNull];
        if (alive _soldier && {local _soldier} && {!isPlayer _soldier}) then {
            _soldier allowDamage false;
            if (isNull gunner _pod) then {_soldier moveInGunner _pod};
        };
    };

    // Fast until the air brake is out, then slower and slower, and a hard landing at the end
    if (local _pod) then {
        private _speed = if (_height > BRAKE_GONE) then {
            linearConversion [BRAKE_OPEN - 40, BRAKE_GONE, _height, 160, 30, true]
        } else {
            linearConversion [BRAKE_GONE, 8, _height, 30, 14, true]
        };
        // From standing still to full speed in two seconds
        _speed = _speed min (20 + 70 * (time - _started));
        if (_height < _speed * (diag_deltaTime min 0.05) * 1.5 + 0.2 || {_height < 6 && {isTouchingGround _pod}}) then {
            _pod setVelocity [0, 0, 0];
            _pod setPosASL _ground;
            if !(_pod getVariable ["STB73_DropPod_reported", false]) then {
                _pod setVariable ["STB73_DropPod_reported", true];
                [_pod] remoteExecCall ["STB73_DropPod_fnc_land", 2];
            };
        } else {
            // Over to the landing spot: gently from high up, as pods from a ship start well beside it
            private _position = getPosASL _pod;
            private _pull = 2 min (3 * _speed / (_height max 1));
            _pod setVelocity [
                ((_ground select 0) - (_position select 0)) * _pull,
                ((_ground select 1) - (_position select 1)) * _pull,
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
            if (player in _pod || {STB73_DropPod_falls <= HEARD}) then {_pod say3D ["STB73_DropPod_brake", 700]};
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
}, 0, [_pod, _ground, _effects, 0, time + 120, time + 1, 1e6, _smokeFrom, "none", _pod getVariable ["STB73_DropPod_fire", []], objNull, 0, time, [], 0, [], [], time + 1]] call CBA_fnc_addPerFrameHandler;

// The first look at the ground up close can stop the picture right at the landing, so the game loads it on the way down
if (hasInterface) then {
    [_pod, _ground] spawn {
        params ["_pod", "_ground"];
        sleep 3;    // away from the launch, and time to be seated
        if !(player in _pod) exitWith {};
        private _eyes = ASLToAGL (_ground vectorAdd [0, 0, 2]);
        private _latest = time + 20;
        waitUntil {
            sleep 0.1;
            time > _latest || {preloadCamera _eyes}
        };
    };
};
