/*
 * Plays the drum turning after each shot, and warns the gunner shortly before the shell lands.
 * Runs on every machine that sees the shot, so the sounds are local.
 *
 * Arguments: those of the Fired event handler
 */
params ["_shooter", "", "", "", "", "", "_projectile"];

if (!hasInterface) exitWith {};

// The drum starts to turn 0.40 s after the shot and locks at 0.62 s
[{
    params ["_shooter"];
    if (alive _shooter) then { _shooter say3D ["STB73_m22_drum_step", 40]; };
}, [_shooter], 0.4] call CBA_fnc_waitAndExecute;

// Splash warning: only for the gunner of a mortar that is set up
if !(_shooter isKindOf "STB73_M22_Hooligan" && {gunner _shooter == ACE_player}) exitWith {};

[{
    params ["_args", "_handle"];
    _args params ["_projectile", "_mortar"];

    if (isNull _projectile || {gunner _mortar != ACE_player}) exitWith { [_handle] call CBA_fnc_removePerFrameHandler; };

    // The shell has no drag, so the time left follows from its height and speed
    private _pos = getPosASL _projectile;
    private _vel = velocity _projectile;
    private _up = _vel select 2;
    private _time = 0;
    private _ground = getTerrainHeightASL _pos;
    for "_i" from 1 to 3 do {
        _time = (_up + sqrt ((_up ^ 2 + 19.62 * ((_pos select 2) - _ground)) max 0)) / 9.81;
        _ground = (getTerrainHeightASL (_pos vectorAdd (_vel vectorMultiply _time))) max 0;
    };

    if (_time <= 5) then {
        playSound "STB73_m22_computer_splash";
        [_handle] call CBA_fnc_removePerFrameHandler;
    };
}, 0.25, [_projectile, _shooter]] call CBA_fnc_addPerFrameHandler;
