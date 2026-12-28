/*
 * Starts the setup animation and sound. ACE has no event for its setup, so this watches the launcher slot.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: New loadout <ARRAY>
 */
params ["_unit", "_loadout"];

private _new = (_loadout param [1, []]) param [0, ""];
private _old = _unit getVariable "STB73_lastLauncher";
_unit setVariable ["STB73_lastLauncher", _new];
if (isNil "_old" || {_new == _old}) exitWith {};    // nothing to compare with on the first look at a soldier

// Setting up: ACE takes the mortar off the soldier and starts its progress bar
private _bar = uiNamespace getVariable ["ace_common_dlgProgress", displayNull];
if (_new != "" || {!(_old in ["STB73_M22_Hooligan_Carry", "STB73_M22_Hooligan_Shoulder"])} || {isNull _bar}) exitWith {};

private _time = getNumber (configFile >> "CfgWeapons" >> _old >> "ace_csw" >> "deployTime") * (missionNamespace getVariable ["ace_csw_progressBarTimeCoefficent", 1]);
private _speed = 1 max (5 / (_time max 0.1));
private _inHands = [_unit, true, _time, false, "setup", _speed] call STB73_fnc_soldierWork;
["STB73_m22_sound", [_unit, "m22_deploy.ogg", getPosASL _unit, 1.5]] call CBA_fnc_globalEvent;

// Where ACE's preview last stood, put on the ground the way ACE does it
(missionNamespace getVariable ["STB73_lastPreview", []]) params [["_pos", []], ["_dir", []], ["_up", []], ["_when", -10]];
if (_pos isNotEqualTo [] && {CBA_missionTime - _when < 1}) then {
    private _hit = lineIntersectsSurfaces [_pos, _pos vectorAdd [0, 0, -1.5], _unit, objNull, true, 1, "ROADWAY", "FIRE"];
    if (_hit isNotEqualTo []) then { _pos = _hit select 0 select 0; _up = _hit select 0 select 1; };
    // Arma keeps the direction and bends "up" to fit it, so the direction has to lie along the slope
    _dir = vectorNormalized (_dir vectorDiff (_up vectorMultiply (_dir vectorDotProduct _up)));
    ["STB73_m22_setup", [_unit, _pos, [_dir, _up], _speed, _inHands]] call CBA_fnc_globalEvent;
};

[{ isNull (_this select 1) }, {
    params ["_unit"];
    ["STB73_m22_setupEnd", [_unit]] call CBA_fnc_globalEvent;
    // a cancelled setup hands the mortar back to the soldier
    [{
        params ["_unit"];
        private _finished = secondaryWeapon _unit == "";
        if (!_finished) then { ["STB73_m22_soundStop", [_unit]] call CBA_fnc_globalEvent; };
        // With ACE's "drag after deploy" setting on, the soldier picks the mortar up next and ACE moves them
        [_unit, false, _finished, _finished && {missionNamespace getVariable ["ace_csw_dragAfterDeploy", false]}] call STB73_fnc_soldierWork;
    }, [_unit]] call CBA_fnc_execNextFrame;
}, [_unit, _bar]] call CBA_fnc_waitUntilAndExecute;
