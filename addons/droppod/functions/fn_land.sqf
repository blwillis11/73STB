/*
    The pod has hit the ground: hold it there, show the impact, and let the soldier out.

    0: OBJECT - the pod

    Server only.
*/
params ["_pod"];
if (!isServer || {isNull _pod} || {!(_pod getVariable ["STB73_DropPod_falling", false])}) exitWith {};
_pod setVariable ["STB73_DropPod_falling", false, true];
_pod setVariable ["STB73_DropPod_sealed", false, true];

// Tied to a spot on the ground, or it slides down slopes. fn_loosen.sqf does it once the side pockets are out
private _ground = _pod getVariable "STB73_DropPod_ground";
private _direction = getDir _pod;
private _anchor = createVehicle ["Land_HelipadEmpty_F", ASLToATL _ground, [], 0, "CAN_COLLIDE"];
_anchor setPosASL _ground;
_anchor setDir _direction;
_pod setVariable ["STB73_DropPod_anchor", _anchor];
[_pod, 2.4] call STB73_DropPod_fnc_loosen;
_pod setVariable ["STB73_DropPod_landed", true, true];

private _crater = createVehicle ["CraterLong_small", ASLToATL _ground, [], 0, "CAN_COLLIDE"];
_crater setPosASL _ground;
_pod setVariable ["STB73_DropPod_crater", _crater];
_pod addEventHandler ["Deleted", {
    params ["_pod"];
    deleteVehicle (_pod getVariable ["STB73_DropPod_anchor", objNull]);
    deleteVehicle (_pod getVariable ["STB73_DropPod_crater", objNull]);
}];

[[_pod], {
    params ["_pod"];
    if (!hasInterface || {isNull _pod}) exitWith {};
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

// The sounds of OPTRE's HEV landing
playSound3D ["A3\Sounds_F\sfx\missions\vehicle_collision.wss", _pod, false, _ground, 2, 1, 1000];
playSound3D ["OPTRE_FunctionsLibrary\sound\OPTRE_HEV_ImpactDebris.ogg", _pod, false, _ground, 1.5, 1, 450];

// Its inventory can be reached from now on
[_pod, 0] remoteExecCall ["lock", _pod];

// The side pockets slide out with the gun and the ammunition in them
private _soldier = _pod getVariable ["STB73_DropPod_soldier", objNull];
if (!isNull _soldier || {magazineCargo _pod isNotEqualTo []}) then {_pod animateSource ["ammo", 1, true]};
_pod animateSource ["hatches", 1];
if (isNull _soldier) exitWith {
    // Sent down with supplies only: open for everyone
    [_pod, "blow"] call STB73_DropPod_fnc_door;
};
// Ammunition for the weapons the soldier carries, into the pod's storage
[[_pod, _soldier], {
    // On the soldier's own machine: only that one is sure to know what is loaded
    params ["_pod", "_soldier"];
    {
        _x params ["_magazines", "_count"];
        {_pod addMagazineCargoGlobal [_x, _count]} forEach (_magazines arrayIntersect _magazines);
    } forEach [
        [primaryWeaponMagazine _soldier, 4],
        [handgunMagazine _soldier, 2],
        [secondaryWeaponMagazine _soldier, 1]
    ];
}] remoteExec ["call", _soldier];

if (isPlayer _soldier) exitWith {
    // Players blow the door themselves
    [_soldier, true] remoteExecCall ["allowDamage", _soldier];
};

[_pod, _soldier] spawn {
    params ["_pod", "_soldier"];
    sleep (1 + random 1.5);
    [_pod, "blow"] call STB73_DropPod_fnc_door;
    waitUntil {sleep 0.5; isNull _pod || {isNull gunner _pod}};     // the door takes care of that
    [[_soldier], {
        params ["_soldier"];
        unassignVehicle _soldier;
        [_soldier] orderGetIn false;
        [{_this allowDamage true}, _soldier, 2] call CBA_fnc_waitAndExecute;   // as for players, see fn_door.sqf
    }] remoteExec ["call", _soldier];
    // Nobody else needs a used pod
    _pod lockTurret [[0], true];
};
