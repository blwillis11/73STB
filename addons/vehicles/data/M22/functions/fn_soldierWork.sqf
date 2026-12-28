/*
 * Kneels the soldier to work on the mortar with both hands, or ends that.
 * Setting up and packing have our own moves. Anything else uses the base game's kneeling "working on something" move.
 * A prone soldier stays prone.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Start, false to end <BOOL>
 * 2: How long the work takes, or for ending: finished, false if cancelled <NUMBER, BOOL>
 * 3: For ending: leave the soldier's pose alone, because something else moves them next <BOOL> (default: false)
 * 4: For starting: our own move, "setup", "pack", "load", "unload", "shoulder", "packed" or "" <STRING> (default: "")
 * 5: For starting: speed of our own move <NUMBER> (default: 1)
 *
 * Return Value:
 * For starting: our own move is playing <BOOL>
 */
params ["_unit", "_start", "_info", ["_keepPose", false], ["_kind", ""], ["_rate", 1]];

if (_start) exitWith {
    if !(stance _unit in ["STAND", "CROUCH"]) exitWith { false };
    private _weapon = currentWeapon _unit;
    private _hands = switch (true) do {
        case (_weapon == ""): { "Wnon" };
        case (_weapon == primaryWeapon _unit): { "Wrfl" };
        case (_weapon == handgunWeapon _unit): { "Wpst" };
        case (_weapon == secondaryWeapon _unit): { "Wlnr" };
        default { "Wnon" };
    };
    _unit setVariable ["STB73_work", [_hands, getAnimSpeedCoef _unit]];
    // ACE's advanced fatigue sets the speed back to 1 unless it is told to keep off, the way ACE medical does it
    if (!isNil "ace_advanced_fatigue_setAnimExclusions") then { ace_advanced_fatigue_setAnimExclusions pushBackUnique "STB73_mortar60"; };
    private _own = format ["STB73_M22_%1_%2", _kind, _hands];
    private _isOwn = _kind != "" && {isClass (configFile >> "CfgMovesMaleSdr" >> "States" >> _own)};
    // The base game's move lasts 7.5 s, so it is sped up to finish with the bar. Ours are made to the bar's length
    ["ace_common_setAnimSpeedCoef", [_unit, [7.5 / (_info max 2), _rate] select _isOwn]] call CBA_fnc_globalEvent;
    [_unit, [format ["AinvPknlMstpSlay%1Dnon_medicOther", _hands], _own] select _isOwn, 1] call ace_common_fnc_doAnimation;
    _isOwn
};

(_unit getVariable ["STB73_work", []]) params [["_hands", ""], ["_speed", 1]];
if (_hands == "") exitWith {};
_unit setVariable ["STB73_work", nil];
if (!isNil "ace_advanced_fatigue_setAnimExclusions") then {
    ace_advanced_fatigue_setAnimExclusions deleteAt (ace_advanced_fatigue_setAnimExclusions find "STB73_mortar60");
};
["ace_common_setAnimSpeedCoef", [_unit, _speed]] call CBA_fnc_globalEvent;
if (!_keepPose && {alive _unit} && {lifeState _unit != "INCAPACITATED"} && {isNull objectParent _unit}) then {
    private _move = ["AmovPknlMstpSras" + _hands + "Dnon", "AmovPknlMstpSnonWnonDnon"] select (_hands == "Wnon");
    [_unit, _move, [2, 1] select _info] call ace_common_fnc_doAnimation;       // a cancelled job stops at once
};
