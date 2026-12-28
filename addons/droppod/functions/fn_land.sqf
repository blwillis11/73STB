/*
    The pod has hit the ground: hold it there, show the impact, and let the soldier out.

    0: OBJECT - the pod

    Server only.
*/
params ["_pod"];
if (!isServer || {isNull _pod} || {!(_pod getVariable ["STB73_DropPod_falling", false])}) exitWith {};
_pod setVariable ["STB73_DropPod_falling", false, true];

// Tied to a spot on the ground, or it slides down slopes
private _ground = _pod getVariable "STB73_DropPod_ground";
private _direction = getDir _pod;
private _anchor = createVehicle ["Land_HelipadEmpty_F", ASLToATL _ground, [], 0, "CAN_COLLIDE"];
_anchor setPosASL _ground;
_anchor setDir _direction;
_pod attachTo [_anchor, [0, 0, 0]];
_pod setVariable ["STB73_DropPod_landed", true, true];
_pod addEventHandler ["Deleted", {
    params ["_pod"];
    deleteVehicle attachedTo _pod;
}];

private _crater = createVehicle ["CraterLong_small", ASLToATL _ground, [], 0, "CAN_COLLIDE"];
_crater setPosASL _ground;

[[_pod], {
    params ["_pod"];
    if (!hasInterface || {isNull _pod}) exitWith {};
    _pod say3D ["STB73_DropPod_impact", 1500];
    private _distance = player distance _pod;
    if (_distance < 150) then {addCamShake [linearConversion [0, 150, _distance, 14, 1, true], 1.5, 20]};

    private _dust = "#particlesource" createVehicleLocal (getPosATL _pod);
    _dust setParticleCircle [1.5, [6, 6, 0]];
    _dust setParticleParams [
        ["\A3\data_f\ParticleEffects\Universal\Universal", 16, 12, 9, 0], "", "Billboard", 1, 5, [0, 0, 0.3],
        [0, 0, 1.5], 0, 1.3, 1, 0.15, [2, 5, 8], [[0.45, 0.4, 0.33, 0.5], [0.5, 0.45, 0.38, 0.25], [0.55, 0.5, 0.45, 0]],
        [0.6], 0.1, 0.3, "", "", ""
    ];
    _dust setParticleRandom [2, [0.6, 0.6, 0.3], [2, 2, 1.5], 1, 0.6, [0.05, 0.05, 0.05, 0.1], 0, 0];
    _dust setDropInterval 0.006;
    [{deleteVehicle _this}, _dust, 0.5] call CBA_fnc_waitAndExecute;
}] remoteExec ["call", 0];

// Its inventory can be reached from now on
_pod lock 0;

private _soldier = _pod getVariable ["STB73_DropPod_soldier", objNull];
if (isNull _soldier || {isPlayer _soldier}) exitWith {
    // Players blow the door themselves
    [_soldier, true] remoteExecCall ["allowDamage", _soldier];
};

[_pod, _soldier] spawn {
    params ["_pod", "_soldier"];
    sleep (1 + random 1.5);
    [_pod, "blow"] call STB73_DropPod_fnc_door;
    sleep 1.2;
    private _out = _pod modelToWorld [0, 2.6, 0];
    _out set [2, 0];
    moveOut _soldier;
    [_soldier, _out] remoteExecCall ["setPosATL", _soldier];
    [_soldier, getDir _pod] remoteExecCall ["setDir", _soldier];
    [[_soldier], {
        params ["_soldier"];
        unassignVehicle _soldier;
        [_soldier] orderGetIn false;
        _soldier allowDamage true;
    }] remoteExec ["call", _soldier];
    // Nobody else needs a used pod
    _pod lockTurret [[0], true];
};
