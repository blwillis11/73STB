#include "LiveLayout.hpp"
/*
    The lit screens in the door with real values, for the player who sits in the pod. Only this player's machine draws them, so more pods
    in the air cost nothing more. All screens are one texture that the game draws again only when a value has changed, four times a second at most.
    Everyone else sees the painted ones.

    0: OBJECT - the player
    1: OBJECT - the pod

    Scheduled. Runs until the player is out or the door is gone.
*/
#define NAME "stb73_droppod_live"
#define SCREENS 15          // the place of the screens in the pod's hiddenSelections
#define EVERY 0.25
#define BLIPS 12
#define CHUTE_AT 420        // as in fn_fall.sqf
#define SLOW_AT 380
#define BRACE_AT 55
#define FAST 160
#define ORBIT 300000        // meters: what the DESCENT screen says at the start. The pod really starts a few thousand meters up
#define ORBIT_SPEED 7800
#define FONT 1.65           // from the height of a capital letter to that of a line

#define MINT [0.48, 0.93, 0.82, 1]
#define PALE [0.84, 0.98, 0.94, 1]
#define AMBER [0.94, 0.59, 0.16, 1]
#define DARK [0.33, 0.7, 0.62, 1]
#define RED [0.9, 0.23, 0.16, 1]

params ["_unit", "_pod"];
if (!hasInterface) exitWith {};
disableSerialization;

// The painted screens come back when the player leaves
private _painted = getArray (configOf _pod >> "hiddenSelectionsTextures") param [SCREENS, ""];
// The 6: smaller versions for looking from further away, or small text turns ragged
_pod setObjectTexture [SCREENS, format ["#(rgb,2048,2048,6)ui('STB73_DropPod_Live','%1')", NAME]];

private _controls = createHashMap;
private _shown = createHashMap;     // what each control shows now, so that only changes are written
private _changed = false;

// _place: [x, middle, height of a capital letter]
private _fnc_text = {
    params ["_name", "_class", "_place", "_color"];
    _place params ["_x", "_y", "_size"];
    private _control = _display ctrlCreate [_class, -1];
    private _wide = 0.13;
    private _high = _size * FONT * 1.3;
    private _left = switch _class do {
        case "STB73_DropPod_LiveTextRight": {_x - _wide};
        case "STB73_DropPod_LiveTextCenter": {_x - _wide / 2};
        default {_x};
    };
    _control ctrlSetFontHeight (_size * FONT);
    _control ctrlSetPosition [_left, _y - _high / 2, _wide, _high];
    _control ctrlSetTextColor _color;
    _control ctrlCommit 0;
    _controls set [_name, _control];
};
private _fnc_box = {
    params ["_name", "_place", "_color"];
    private _control = _display ctrlCreate ["STB73_DropPod_LiveText", -1];
    _control ctrlSetPosition _place;
    _control ctrlSetBackgroundColor _color;
    _control ctrlCommit 0;
    _controls set [_name, _control];
};
private _fnc_picture = {
    params ["_name", "_file", "_place", "_color"];
    private _control = _display ctrlCreate ["STB73_DropPod_LivePicture", -1];
    _control ctrlSetText _file;
    _control ctrlSetPosition _place;
    _control ctrlSetTextColor _color;
    _control ctrlCommit 0;
    _controls set [_name, _control];
};

private _fnc_build = {
    _controls = createHashMap;
    _shown = createHashMap;
    // The game keeps the display for the next pod
    {ctrlDelete _x} forEach (_display getVariable ["STB73_DropPod_controls", []]);
    {
        _x params ["_name", "_place", "_color"];
        [_name, "STB73_DropPod_LiveTextRight", _place, _color] call _fnc_text;
    } forEach [
        ["range", AT_RANGE, MINT], ["alt", AT_ALT, PALE], ["speed", AT_SPEED, PALE], ["land", AT_LAND, AMBER],
        ["seal", AT_POD_SEAL, PALE], ["chute", AT_POD_CHUTE, AMBER], ["jets", AT_POD_JETS, AMBER], ["heat", AT_POD_HEAT, PALE],
        ["door", AT_POD_DOOR, PALE], ["hull", AT_HULL, MINT], ["phase", AT_PHASE, AMBER]
    ];
    {
        [format ["stage%1", _forEachIndex], "STB73_DropPod_LiveText", _x, DARK] call _fnc_text;
    } forEach [AT_STAGE_1, AT_STAGE_2, AT_STAGE_3, AT_STAGE_4, AT_STAGE_5];
    {
        _x params ["_name", "_place", "_color"];
        [_name, "STB73_DropPod_LiveTextCenter", _place, _color] call _fnc_text;
    } forEach [
        ["zoneState", AT_ZONE, MINT], ["zoneCount", AT_ZONE_COUNT, PALE], ["zoneNear", AT_ZONE_NEAR, AMBER],
        ["next1", AT_NEXT_1, AMBER], ["next2", AT_NEXT_2, AMBER], ["nextIn", AT_NEXT_IN, PALE]
    ];
    ["gun", "", AT_GUN, [1, 1, 1, 1]] call _fnc_picture;
    {
        _x params ["_name", "_place", "_color"];
        [_name, "STB73_DropPod_LiveText", _place, _color] call _fnc_text;
    } forEach [["gunName", AT_GUN_NAME, MINT], ["mags", AT_MAGS, PALE], ["loaded", AT_LOADED, PALE]];
    AT_RADAR_LETTER params ["", "_letter"];
    {[_x, "STB73_DropPod_LiveTextCenter", [0, 0, _letter], PALE] call _fnc_text} forEach ["N", "E", "S", "W"];
    for "_i" from 1 to BLIPS do {
        [format ["blip%1", _i], "\A3\ui_f\data\map\markers\military\dot_ca.paa", [0, 0, 0.016, 0.016], MINT] call _fnc_picture;
    };
    ["zone", "\A3\ui_f\data\map\markers\military\circle_ca.paa", [0, 0, 0.022, 0.022], AMBER] call _fnc_picture;
    ["zoneName", "STB73_DropPod_LiveText", [0, 0, _letter], AMBER] call _fnc_text;
    ["way", "\A3\ui_f\data\map\markers\military\dot_ca.paa", [0, 0, 0.024, 0.024], AMBER] call _fnc_picture;
    for "_i" from 0 to 28 do {[format ["tick%1", _i], [0, 0, 0.001, 0.01], MINT] call _fnc_box};
    AT_COMPASS_TEXT params ["_middle", "_size"];
    for "_i" from 0 to 5 do {[format ["bearing%1", _i], "STB73_DropPod_LiveTextCenter", [0, _middle, _size], PALE] call _fnc_text};
    // The painted bars are all lit. These leave dark what is not reached
    {
        _x params ["_name", "_place"];
        [_name, _place, [0.015, 0.1, 0.095, 0.85]] call _fnc_box;
    } forEach [["bars", AT_BARS], ["hot", AT_HEAT]];
    _display setVariable ["STB73_DropPod_controls", values _controls];
};

// Each writes only what is new
private _fnc_write = {
    params ["_name", "_text", ["_color", []]];
    if ((_shown getOrDefault [_name, ""]) isEqualTo [_text, _color]) exitWith {};
    _shown set [_name, [_text, _color]];
    private _control = _controls get _name;
    _control ctrlSetText _text;
    if (_color isNotEqualTo []) then {_control ctrlSetTextColor _color};
    _changed = true;
};
// _middle: where the middle of the control goes. Nothing: hidden
private _fnc_move = {
    params ["_name", "_middle"];
    _middle = _middle apply {round (_x * 2048) / 2048};
    if ((_shown getOrDefault [_name + "@", ""]) isEqualTo _middle) exitWith {};
    _shown set [_name + "@", _middle];
    private _control = _controls get _name;
    _control ctrlShow (_middle isNotEqualTo []);
    if (_middle isNotEqualTo []) then {
        (ctrlPosition _control) params ["", "", "_w", "_h"];
        _control ctrlSetPosition [(_middle select 0) - _w / 2, (_middle select 1) - _h / 2];
        _control ctrlCommit 0;
    };
    _changed = true;
};
// _part: how much of the bar is lit, 0 to 1, from the left
private _fnc_bar = {
    params ["_name", "_place", "_part", "_steps"];
    _part = round (_part * _steps) / _steps;
    if ((_shown getOrDefault [_name, ""]) isEqualTo _part) exitWith {};
    _shown set [_name, _part];
    _place params ["_x", "_y", "_w", "_h"];
    private _control = _controls get _name;
    _control ctrlSetPosition [_x + _w * _part, _y, _w * (1 - _part), _h];
    _control ctrlCommit 0;
    _changed = true;
};

private _display = displayNull;
private _started = time;
private _warned = false;
private _last = [];         // height and time of the last look, for the speed
private _speed = 0;
private _wasFalling = false;
private _fellAt = 0;
private _others = [];
private _othersAt = 0;
private _gunAt = 0;
private _loadUntil = 0;
private _heat = 0;
private _guess = [];        // the first time to landing it showed, for the log

private _looks = 0;
private _cost = 0;

private _fnc_look = {
    // The game makes the display when it first draws the texture
    if (isNull _display) then {
        _display = findDisplay NAME;
        if (!isNull _display) then {call _fnc_build};
        if (isNull _display && {!_warned} && {time > _started + 10}) then {
            _warned = true;
            diag_log text "[73rd STB Drop Pod] The live screens have not been drawn yet";
        };
    };
    if (!isNull _display) then {
        private _falling = _pod getVariable ["STB73_DropPod_falling", false];
        private _landed = _pod getVariable ["STB73_DropPod_landed", false];
        private _ground = _pod getVariable ["STB73_DropPod_ground", []];
        private _here = getPosASLVisual _pod;
        private _heading = getDirVisual _pod;
        private _height = 0 max (if (_falling && {_ground isNotEqualTo []}) then {(_here select 2) - (_ground select 2)} else {(ASLToATL _here) select 2});
        if (_height < 3) then {_height = 0};
        if (_falling && {!_wasFalling}) then {
            _last = [];
            _speed = 0;
            _fellAt = time;
        };
        _wasFalling = _falling;
        if (_falling) then {
            if (_last isNotEqualTo [] && {time > (_last select 1) + 0.05}) then {
                private _now = 0 max (((_last select 0) - _height) / (time - (_last select 1)));
                _speed = 0.5 * _speed + 0.5 * _now;
            };
            _last = [_height, time];
        } else {
            _speed = 0;
        };

        // The way down, told as a fall from orbit: high orbit, low orbit, reentry, high atmosphere, low atmosphere
        private _fire = _pod getVariable ["STB73_DropPod_fire", []];
        private _launchIn = ceil ((missionNamespace getVariable ["STB73_DropPod_launchAt", -1]) - time);
        private _left = "-:--";
        private _way = [];
        private _next = ["STAND", "BY", -1, PALE];     // two lines, in how many seconds, color
        private _stage = -1;
        private _told = 0;      // how far above the chute the story is, 0 to 1
        if (_falling) then {
            // As fn_fall.sqf slows it down. Above the chute it is as fast as it is seen to be, once it has picked up speed
            private _full = [(_speed min FAST) max 90, FAST] select (time < _fellAt + 4);
            private _fnc_seconds = {     // from this height to the ground
                switch (true) do {
                    case (_this > SLOW_AT): {7 + (_this - SLOW_AT) / _full};
                    case (_this > BRACE_AT): {2.8 + 2.5 * ln (1 + 13 / 3 * (_this - BRACE_AT) / (SLOW_AT - BRACE_AT))};
                    default {_this / 20};
                }
            };
            private _seconds = _height call _fnc_seconds;
            _next = switch (true) do {
                case (_fire isNotEqualTo [] && {_height > _fire select 0}): {["REENTRY", "AHEAD", _seconds - ((_fire select 0) call _fnc_seconds), AMBER]};
                case (_height > CHUTE_AT): {["CHUTE", "OPENS", _seconds - (CHUTE_AT call _fnc_seconds), AMBER]};
                default {["BRACE", "IMPACT", _seconds, RED]};
            };
            if (_guess isEqualTo [] && {time > _started + 5} && {_speed > 80}) then {_guess = [time, _seconds]};
            _seconds = ceil _seconds;
            _left = format ["%1:%2%3", floor (_seconds / 60), ["", "0"] select (_seconds % 60 < 10), _seconds % 60];

            // Along the painted line. Reentry is where the flames are, low atmosphere where the chute opens
            private _top = _pod getVariable ["STB73_DropPod_from", 5000];
            private _entry = _fire param [0, _top * 0.6];
            private _through = _fire param [1, _top * 0.4];
            private _step = switch (true) do {
                case (_height > _entry): {linearConversion [_top, _entry, _height, 0, 11, true]};
                case (_height > _through): {linearConversion [_entry, _through, _height, 11, 14.4, true]};
                case (_height > CHUTE_AT): {linearConversion [_through, CHUTE_AT, _height, 14.4, 17.4, true]};
                default {linearConversion [CHUTE_AT, 0, _height, 17.4, 20, true]};
            };
            _stage = {_step >= _x} count [7, 11, 14.4, 17.4];
            _told = linearConversion [CHUTE_AT, _top, _height, 0, 1, true];
            private _line = AT_WAY;
            private _from = _line select floor _step;
            _way = _from vectorAdd (((_line select ceil _step) vectorDiff _from) vectorMultiply (_step % 1)) select [0, 2];
        };
        if (_landed) then {_left = "0:00"};
        if (!_falling && {!_landed} && {_launchIn >= 0}) then {_left = format ["T-%1", _launchIn]};
        ["land", _left] call _fnc_write;
        if (_landed) then {_stage = 5};
        if (!_falling && {!_landed} && {_height > CHUTE_AT}) then {   // under the ship
            _stage = 0;
            _told = 1;
            _way = AT_WAY select 0;
        };
        // From orbit down to the real values, which it shows once the chute is out
        private _altitude = if (_told > 0) then {CHUTE_AT * (ORBIT / CHUTE_AT) ^ _told} else {_height};
        private _pace = if (_told > 0) then {FAST * (ORBIT_SPEED / FAST) ^ _told} else {_speed};
        ["way", _way] call _fnc_move;
        ["alt", switch (true) do {
            case (_altitude >= 10000): {format ["%1 KM", round (_altitude / 1000)]};
            case (_altitude >= 1000): {format ["%1 KM", (_altitude / 1000) toFixed 1]};
            default {format ["%1 M", round _altitude]};
        }] call _fnc_write;
        ["speed", if (_pace >= 1000) then {format ["%1 KM/S", (_pace / 1000) toFixed 1]} else {format ["%1 M/S", round _pace]}] call _fnc_write;
        {
            private _color = switch (true) do {
                case (_forEachIndex > _stage): {DARK};
                case (_forEachIndex < _stage): {MINT};
                default {AMBER};
            };
            [format ["stage%1", _forEachIndex], _x, _color] call _fnc_write;
        } forEach ["HIGH ORBIT", "LOW ORBIT", "REENTRY", "HIGH ATMOSPHERE", "LOW ATMOSPHERE"];

        private _open = _pod animationSourcePhase "main_door_rotation" > 0.1;
        if (!_falling && {!_landed} && {_launchIn >= 0}) then {_next = ["HOLD", "ON", _launchIn, AMBER]};
        if (_landed) then {_next = [["BLOW", "DOOR", 0, MINT], ["GET", "OUT", 0, MINT]] select _open};
        _next params ["_next1", "_next2", "_nextIn", "_color"];
        ["next1", _next1, _color] call _fnc_write;
        ["next2", _next2, _color] call _fnc_write;
        ["nextIn", switch (true) do {
            case (_nextIn < 0): {""};
            case (_nextIn < 1): {"NOW"};
            default {format ["IN %1 S", round _nextIn]};
        }] call _fnc_write;

        // Enemies whom the player's side has spotted around the landing spot, see fn_threat.sqf. Hidden ones stay hidden
        private _zoneText = ["---", "", "", PALE];
        if (_ground isNotEqualTo []) then {
            private _side = side group _unit;
            private _spotted = (missionNamespace getVariable ["STB73_DropPod_threats", []]) select {(_x select 1) isEqualTo _side && {(_x select 0) distance2D _ground < 150}};
            if (_spotted isEqualTo []) exitWith {};     // nobody has looked, so it can't say that it is clear
            _spotted = _spotted select 0 select 2;
            if (_spotted isEqualTo []) then {
                _zoneText = ["CLEAR", "0 SPOTTED", "", MINT];
            } else {
                private _byDistance = [_spotted, [_ground], {_x distance2D _input0}, "ASCEND"] call BIS_fnc_sortBy;
                private _closest = _byDistance select 0;
                private _wind = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"] select (round ((_ground getDir _closest) / 45) % 8);
                _zoneText = ["HOT", format ["%1 SPOTTED", count _spotted], format ["%1 M %2", (round ((_closest distance2D _ground) / 10)) * 10, _wind], RED];
            };
        };
        ["zoneState", _zoneText select 0, _zoneText select 3] call _fnc_write;
        ["zoneCount", _zoneText select 1] call _fnc_write;
        ["zoneNear", _zoneText select 2] call _fnc_write;

        // The player's own weapon, once a second
        if (time > _gunAt) then {
            _gunAt = time + 1;
            private _gun = [primaryWeapon _unit, handgunWeapon _unit] select {_x != ""} param [0, ""];
            private _config = configFile >> "CfgWeapons" >> _gun;
            private _fits = if (_gun == "") then {[]} else {(compatibleMagazines _gun) apply {toLower _x}};
            private _mags = {toLower _x in _fits} count magazines _unit;
            private _loaded = if (_gun == "") then {0} else {_unit ammo _gun};
            private _picture = if (_gun == "") then {""} else {getText (_config >> "picture")};
            if ((_shown getOrDefault ["gun", [""]]) select 0 != _picture) then {_loadUntil = time + 3};
            ["gun", _picture] call _fnc_write;
            // Whole words, as many as the screen has room for
            private _name = "";
            {
                if (_name != "" && {count _name + count _x > 11}) exitWith {};
                _name = _name + ([" ", ""] select (_name == "")) + _x;
            } forEach (((toUpper getText (_config >> "displayName")) splitString " /") select {_x select [0, 1] != "["});  // without tags such as [73]
            ["gunName", [_name select [0, 12], "NONE"] select (_gun == "")] call _fnc_write;
            ["mags", str _mags, switch (true) do {
                case (_mags == 0): {RED};
                case (_mags < 3): {AMBER};
                default {PALE};
            }] call _fnc_write;
            ["loaded", str _loaded, [PALE, RED] select (_loaded == 0)] call _fnc_write;
        };
        if (time < _loadUntil) then {_changed = true};  // the picture of the weapon takes a moment to load

        // The state of the pod
        private _burns = _falling && {_height > CHUTE_AT};
        private _hot = if (_falling && {_fire isNotEqualTo []} && {_height < _fire select 0} && {_height > _fire select 1}) then {
            private _part = linearConversion [_fire select 0, _fire select 1, _height, 0, 1, true];
            (linearConversion [0, 0.45, _part, 0.35, 1, true]) min (linearConversion [0.65, 1, _part, 1, 0.55, true])
        } else {
            [0.12, 0.25] select _burns
        };
        _heat = _heat + (_hot - _heat) * 0.2;   // it takes a moment to heat up and to cool down
        ["seal", ["OK", "OPEN"] select _open, [PALE, AMBER] select _open] call _fnc_write;
        ["hull", ["HULL SEALED", "HULL OPEN"] select _open] call _fnc_write;
        ["door", ["LOCK", "OPEN"] select _open, [PALE, AMBER] select _open] call _fnc_write;
        private _chute = switch (true) do {
            case (_landed || {_falling && {_height <= BRACE_AT}}): {["GONE", PALE]};
            case (_falling && {_height <= CHUTE_AT}): {["OUT", MINT]};
            default {["SET", AMBER]};
        };
        (["chute"] + _chute) call _fnc_write;
        private _jets = switch (true) do {
            case _burns: {["BURN", MINT]};
            case (_landed || _falling): {["OFF", PALE]};
            default {["SET", AMBER]};
        };
        (["jets"] + _jets) call _fnc_write;
        ["heat", ["OK", "HIGH"] select (_heat > 0.6), [PALE, RED] select (_heat > 0.6)] call _fnc_write;
        private _phase = switch (true) do {
            case _landed: {["LANDED", MINT]};
            case (!_falling && {_launchIn >= 0}): {["LAUNCH", AMBER]};
            case (!_falling): {["DROP ARMED", AMBER]};
            case (_height <= BRACE_AT): {["BRACE", RED]};
            case (_height <= CHUTE_AT): {["CHUTE OUT", MINT]};
            case (_heat > 0.45): {["REENTRY", RED]};
            default {["FALLING", AMBER]};
        };
        (["phase"] + _phase) call _fnc_write;
        ["bars", AT_BARS, if (_falling) then {1 - (_height / ((_pod getVariable ["STB73_DropPod_from", 5000]) max 1) min 1)} else {[0, 1] select _landed}, 8] call _fnc_bar;
        ["hot", AT_HEAT, _heat, 20] call _fnc_bar;

        // The radar: the group, others who fall, and the landing spot. Ahead is up
        if (time > _othersAt) then {
            _othersAt = time + 1;
            private _all = (units _unit) select {alive _x};
            // Whoever stayed behind would only make the radar's circle useless
            private _group = (_all - [_unit]) select {vehicle _x isKindOf "STB73_DropPod" || {_x distance2D _pod < 500}};
            private _pods = (entities "STB73_DropPod") select {_x != _pod && {_x getVariable ["STB73_DropPod_falling", false]}};
            _others = _group + (((_pods apply {gunner _x}) select {!isNull _x && {side group _x == side group _unit}}) - _group);
            _others = _others select {alive _x && {_x distance2D _pod < 2500}};
            if (count _others > BLIPS) then {_others resize BLIPS};
        };
        AT_RADAR params ["_x0", "_y0", "_radius"];
        private _places = _others apply {getPosASLVisual vehicle _x};
        private _hasZone = _falling && {_ground isNotEqualTo []};
        private _far = 0;
        {_far = _far max (_x distance2D _here)} forEach (_places + ([[], [_ground]] select _hasZone));
        private _range = [50, 100, 250, 500, 1000, 2500] select {_x >= _far} param [0, 2500];
        private _fnc_place = {
            private _distance = (_here distance2D _this) / _range min 1;
            private _angle = (_here getDir _this) - _heading;
            [_x0 + _radius * _distance * sin _angle, _y0 - _radius * _distance * cos _angle]
        };
        ["range", format ["%1 M", _range]] call _fnc_write;
        for "_i" from 1 to BLIPS do {
            private _place = _places param [_i - 1, []];
            private _name = format ["blip%1", _i];
            [_name, if (_place isEqualTo []) then {[]} else {_place call _fnc_place}] call _fnc_move;
        };
        private _zone = if (_hasZone) then {_ground call _fnc_place} else {[]};
        ["zone", _zone] call _fnc_move;
        ["zoneName", ["", "LZ"] select _hasZone] call _fnc_write;
        if (_hasZone) then {["zoneName", [(_zone select 0) + 0.079, _zone select 1]] call _fnc_move};
        AT_RADAR_LETTER params ["_out"];
        {
            private _angle = 90 * _forEachIndex - _heading;
            [_x, _x] call _fnc_write;
            [_x, [_x0 + _out * sin _angle, _y0 - _out * cos _angle]] call _fnc_move;
        } forEach ["N", "E", "S", "W"];

        // The compass: a line every 5 degrees, a number every 30
        AT_COMPASS params ["_middle", "_top", "_degree", "_half"];
        AT_COMPASS_TEXT params ["_textAt"];
        private _first = ceil ((_heading - _half / _degree) / 5);
        private _bearing = 0;
        for "_i" from 0 to 28 do {
            private _mark = (_first + _i) * 5;
            private _at = (_mark - _heading) * _degree;
            [format ["tick%1", _i], if (_at > _half) then {[]} else {[_middle + _at, _top + 0.005]}] call _fnc_move;
            if (_mark % 30 == 0 && {abs _at < _half - 0.012} && {_bearing < 6}) then {
                private _name = format ["bearing%1", _bearing];
                private _number = (_mark + 360) % 360;
                private _text = switch _number do {
                    case 0: {"N"};
                    case 90: {"E"};
                    case 180: {"S"};
                    case 270: {"W"};
                    default {(["", "0"] select (_number < 100)) + str _number};
                };
                [_name, _text] call _fnc_write;
                [_name, [_middle + _at, _textAt]] call _fnc_move;
                _bearing = _bearing + 1;
            };
        };
        for "_i" from _bearing to 5 do {[format ["bearing%1", _i], []] call _fnc_move};

        if (_landed && {count _guess == 2}) then {
            diag_log text format ["[73rd STB Drop Pod] Live screens: landing expected in %1 s, took %2 s", round (_guess select 1), round (time - (_guess select 0))];
            _guess pushBack true;
        };
        if (_changed) then {
            displayUpdate _display;
            _changed = false;
        };
    };
};

while {alive _unit && {vehicle _unit == _pod} && {_pod animationSourcePhase "main_door_hide" < 0.5}} do {
    private _from = diag_tickTime;
    isNil _fnc_look;    // in one go, so that the values belong together and it takes the same time on a busy server
    _cost = _cost + diag_tickTime - _from;
    _looks = _looks + 1;
    sleep EVERY;
};
_pod setObjectTexture [SCREENS, _painted];
diag_log text format ["[73rd STB Drop Pod] Live screens: %1 looks, %2 ms each", _looks, (1000 * _cost / (_looks max 1)) toFixed 2];
