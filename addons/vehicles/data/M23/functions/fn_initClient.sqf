/*
 * Runs once on every machine. ACE sends this event to whoever owns the mortar when a round goes in.
 */
["ace_csw_addTurretMag", { _this call STB73_M23_fnc_roundIn }] call CBA_fnc_addEventHandler;
if (!hasInterface) exitWith {};
["STB73_M23_sound", {
    params ["_file", "_posASL", "_volume", "_distance"];
    playSound3D ["z\73STB\addons\vehicles\data\M23\sounds\" + _file, objNull, false, _posASL, _volume, 1, _distance, 0, true];
}] call CBA_fnc_addEventHandler;

// Our moves are drawn on every machine: the real mortar only exists once ACE's bar has finished
STB73_M23_drawn = [];
STB73_M23_lag = 0.02;           // the soldier on screen is this many seconds behind the move's own clock
STB73_M23_overMuzzle = 0.06;    // the round's middle over the muzzle as the hand lets go, see animwork\load.py
["STB73_M23_setup", { _this call STB73_M23_fnc_setupPreview }] call CBA_fnc_addEventHandler;
["STB73_M23_setupEnd", { params ["_unit"]; _unit setVariable ["STB73_M23_setupOver", true]; }] call CBA_fnc_addEventHandler;
["STB73_M23_packStart", {
    params ["_unit", "_time"];
    // The back frame is on while the soldier packs, ready for the mortar
    _unit setVariable ["STB73_M23_frameUntil", CBA_missionTime + _time + 1];      // packEnd ends it, with no gap that shows the backpack
    [true] call STB73_M23_fnc_wear;
}] call CBA_fnc_addEventHandler;
["STB73_M23_packLift", { _this call STB73_M23_fnc_packLift }] call CBA_fnc_addEventHandler;
["STB73_M23_packEnd", {
    params ["_unit"];
    _unit setVariable ["STB73_M23_packOver", true];
    _unit setVariable ["STB73_M23_frameUntil", CBA_missionTime + 0.3];
    [true] call STB73_M23_fnc_wear;
}] call CBA_fnc_addEventHandler;
["STB73_M23_round", { _this call STB73_M23_fnc_roundInHand }] call CBA_fnc_addEventHandler;
["STB73_M23_roundEnd", { params ["_unit", "_wait"]; _unit setVariable ["STB73_M23_roundOver", CBA_missionTime + _wait]; }] call CBA_fnc_addEventHandler;
// Long sounds are played by each machine for itself, so a cancelled job goes quiet for everyone
["STB73_M23_workSound", {
    params ["_unit", "_file", "_pos"];
    _unit setVariable ["STB73_M23_soundId", playSound3D ["z\73STB\addons\vehicles\data\M23\sounds\" + _file, objNull, false, _pos, 1.5, 1, 30, 0, true]];
}] call CBA_fnc_addEventHandler;
["STB73_M23_workSoundStop", { params ["_unit"]; stopSound (_unit getVariable ["STB73_M23_soundId", -1]); }] call CBA_fnc_addEventHandler;
["loadout", { _this call STB73_M23_fnc_setupStart; }] call CBA_fnc_addPlayerEventHandler;

// The folded mortar on soldiers' backs in place of their backpack
STB73_M23_carriers = [];
STB73_M23_onGround = [];
STB73_M23_hasFrame = fileExists "\z\73STB\addons\vehicles\data\M23\stb73_m23_frame.p3d";
// A frame later, so the M22 has finished with the backpack when a soldier swaps from one to the other
["loadout", { [{ [true] call STB73_M23_fnc_wear; }] call CBA_fnc_execNextFrame; }] call CBA_fnc_addPlayerEventHandler;
[{ [false] call STB73_M23_fnc_wear; }, 0.1] call CBA_fnc_addPerFrameHandler;
[{ [true] call STB73_M23_fnc_wear; [] call STB73_M23_fnc_showOnGround; }, 0.5] call CBA_fnc_addPerFrameHandler;
