/*
 * Runs once on each player's machine. Setup is drawn on every machine, because the real mortar
 * only exists once ACE's progress bar has finished.
 */
["STB73_m22_setup", { _this call STB73_fnc_setupPreview }] call CBA_fnc_addEventHandler;
["STB73_m22_setupEnd", { params ["_unit"]; _unit setVariable ["STB73_setupOver", true]; }] call CBA_fnc_addEventHandler;
["STB73_m22_packLift", { _this call STB73_fnc_packLift }] call CBA_fnc_addEventHandler;
["STB73_m22_packEnd", { params ["_unit"]; _unit setVariable ["STB73_packOver", true]; }] call CBA_fnc_addEventHandler;
// Long sounds are played by each machine for itself, so a cancelled job goes quiet for everyone
["STB73_m22_sound", {
    params ["_unit", "_file", "_pos", "_volume"];
    if (!hasInterface) exitWith {};
    _unit setVariable ["STB73_sound", playSound3D ["z\73STB\addons\vehicles\data\M22\sounds\" + _file, objNull, false, _pos, _volume, 1, 40, 0, true]];
}] call CBA_fnc_addEventHandler;
["STB73_m22_soundStop", { params ["_unit"]; stopSound (_unit getVariable ["STB73_sound", -1]); }] call CBA_fnc_addEventHandler;
["STB73_m22_drum", { _this call STB73_fnc_drumInHand }] call CBA_fnc_addEventHandler;
["STB73_m22_drumEnd", { params ["_unit", "_wait"]; _unit setVariable ["STB73_drumOver", CBA_missionTime + _wait]; }] call CBA_fnc_addEventHandler;
["STB73_m22_swap", { _this call STB73_fnc_swapCarry }] call CBA_fnc_addEventHandler;
["loadout", { _this call STB73_fnc_handleLoadout; if (hasInterface) then { [true] call STB73_fnc_wearMortar; }; }] call CBA_fnc_addPlayerEventHandler;

// The packed mortar on soldiers' backs in place of their backpack
STB73_carriers = [];
STB73_onGround = [];
// Arma hides the launcher's own model on the ground too (seen 27 December), so we draw it there
if (isNil "STB73_drawOnGround") then { STB73_drawOnGround = true; };
STB73_hasStraps = fileExists "\z\73STB\addons\vehicles\data\M22\stb73_mortar60_straps.p3d";
if (hasInterface) then {
    [{ [false] call STB73_fnc_wearMortar; }, 0.1] call CBA_fnc_addPerFrameHandler;
    // A carrier who gets another backpack, players and AI alike: hide it in the same moment, not a tenth of a second later
    [{
        if (STB73_carriers findIf { backpackContainer (_x select 0) isNotEqualTo (_x select 1) } >= 0) then { [false] call STB73_fnc_wearMortar; };
    }, 0] call CBA_fnc_addPerFrameHandler;
    [{ [true] call STB73_fnc_wearMortar; if (STB73_drawOnGround) then { [] call STB73_fnc_showOnGround; }; }, 0.5] call CBA_fnc_addPerFrameHandler;
};
