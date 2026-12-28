/*
    What a player sees and hears between the countdown and the launch. Runs on that player's machine. The sounds are those of OPTRE's HEV drop.

    0: STRING - "tick": one more second of the countdown, "stop": it was stopped, "out": the player got out before its end,
                "zero": it is over. "nobody": it ended with nobody in the pods, for those near the console.
                For those in a pod: "engine": the doors close, "dark": the picture goes black, for the move up to the ship,
                "light": the picture comes back, under the ship, "tone": two seconds until the launch, "launch": the pod is let go
    1: NUMBER - "tick": seconds left
    2: NUMBER - "tick", "engine", "light" and "tone": seconds until the launch
*/
#define ENGINES_BEFORE 19.6     // the engines start this long before the launch, as in OPTRE. The sound lasts 24 seconds

params ["_what", ["_left", 0], ["_untilLaunch", 0]];
if (!hasInterface) exitWith {};
private _fnc_text = {
    params ["_text", "_color"];
    ("STB73_DropPod_countdown" call BIS_fnc_rscLayer) cutText [
        format ["<t font='RobotoCondensedBold' size='2.2' shadow='2' color='%1'>%2</t>", _color, _text], "PLAIN", -1, true, true
    ];
};
private _fnc_enginesOff = {
    private _sound = missionNamespace getVariable ["STB73_DropPod_engines", -1];
    if (_sound >= 0) then {stopSound _sound};
    STB73_DropPod_engines = -1;
};
// Whoever gets in late, or has a short countdown, hears the rest of the sound: it always comes to its end at the launch
private _fnc_engines = {
    if !(vehicle player isKindOf "STB73_DropPod") exitWith {call _fnc_enginesOff};
    private _at = ENGINES_BEFORE - _untilLaunch;
    if (_at < 0) exitWith {};
    private _playing = soundParams (missionNamespace getVariable ["STB73_DropPod_engines", -1]);
    if (count _playing > 2 && {abs ((_playing select 1) * (_playing select 2) - _at) < 0.5}) exitWith {};
    call _fnc_enginesOff;
    STB73_DropPod_engines = playSoundUI ["OPTRE_Sounds_HEV_EngineStart", 1, 1, true, _at];
};
private _dark = "STB73_DropPod_dark" call BIS_fnc_rscLayer;
// For the screens in the pod, see fn_liveScreens.sqf
if (_what in ["tick", "engine", "light", "tone"]) then {STB73_DropPod_launchAt = time + _untilLaunch};
if (_what in ["stop", "out", "nobody", "launch"]) then {STB73_DropPod_launchAt = -1};
switch _what do {
    case "tick": {
        [format ["LAUNCH IN %1", _left], "#FF9E33"] call _fnc_text;
        playSound (["FD_Finish_F", "FD_Start_F"] select (_left <= 1));
        call _fnc_engines;
    };
    case "stop": {
        ["LAUNCH ABORTED", "#CCFAEB"] call _fnc_text;
        call _fnc_enginesOff;
    };
    case "out": {
        ["", "#CCFAEB"] call _fnc_text;
        call _fnc_enginesOff;
    };
    case "nobody": {
        ["NOBODY IS IN A POD", "#FF5C42"] call _fnc_text;
        call _fnc_enginesOff;
    };
    case "zero": {["", "#CCFAEB"] call _fnc_text};
    case "engine": {call _fnc_engines};
    case "dark": {
        _dark cutText ["", "BLACK OUT", 0.5];
        STB73_DropPod_isDark = true;
        // Never leave anyone in the dark who died or lost the seat in between
        [{
            if (STB73_DropPod_isDark) then {("STB73_DropPod_dark" call BIS_fnc_rscLayer) cutText ["", "BLACK IN", 1]};
        }, [], 20] call CBA_fnc_waitAndExecute;
    };
    case "light": {
        call _fnc_engines;
        STB73_DropPod_isDark = false;
        _dark cutText ["", "BLACK IN", 1.5];
    };
    case "tone": {
        call _fnc_engines;
        playSound "OPTRE_Sounds_HEV_Tone";
    };
    case "launch": {
        STB73_DropPod_engines = -1;   // the last seconds run out by themselves
        playSound "OPTRE_Sounds_DetachOLD";
        addCamShake [14, 3, 20];
    };
};
