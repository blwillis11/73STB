/*
    The drop menu at a console (Menu.hpp). Runs on the machine of the player who uses it; fn_launch.sqf does the rest on the server.
    ["action", object]         gives a console the action that opens the menu
    ["open", object]           opens the menu
    ["load", display]          fills it
    ["update", display]        shows what changed: who sits in which pod, the countdown
    ["pod", display, row]      takes a pod along or leaves it out
    ["choose", display, idc]   picks a ship, a countdown, or the bay that the list and the map are for
    ["slider", display]        height and spread
    ["map", display, click]    picks the landing spot
    ["draw", display, map]     draws the spot on the map
    ["launch", display]        starts the countdown, or stops it
*/
params ["_mode", ["_display", displayNull], ["_argument", 0]];

#define AMBER [1,0.62,0.2,1]
#define LINE [0.13,0.42,0.375,1]
#define CARD [0.02,0.17,0.155,0.9]
#define PICKED [0.3,0.17,0.04,1]
#define TEXT [0.8,0.98,0.92,1]
#define MUTED [0.4,0.7,0.63,1]
#define RED [1,0.36,0.26,1]
#define COUNTDOWNS [0, 10, 30, 60]

// The console the menu is open for, and what is picked in it
private _fnc_console = {uiNamespace getVariable ["STB73_DropPod_menuConsole", objNull]};
private _fnc_picked = {uiNamespace getVariable ["STB73_DropPod_menuPicked", createHashMap]};
private _fnc_settings = {createHashMapFromArray (call _fnc_console getVariable ["STB73_DropPod_console", []])};
private _fnc_ships = {
    private _ships = ("isClass (configFile >> 'CfgVehicles' >> (getArray (_x >> 'parts') select 0 select 0))" configClasses (configFile >> "STB73_DropPod_Ships")) apply {
        [configName _x, getText (_x >> "name")]
    };
    _ships + [["None", "NO SHIP"]]
};
private _fnc_allowed = {
    params ["_spot"];
    private _areas = (call _fnc_settings) getOrDefault ["areas", []];
    if (surfaceIsWater _spot) exitWith {"That is water"};
    if (_areas isNotEqualTo [] && {_areas findIf {_spot inArea _x} < 0}) exitWith {"Outside the landing area"};
    ""
};
private _fnc_mark = {
    params ["_idc", "_active", ["_text", nil]];
    private _choice = _display displayCtrl _idc;
    (_choice controlsGroupCtrl 10) ctrlSetBackgroundColor ([LINE, AMBER] select _active);
    (_choice controlsGroupCtrl 11) ctrlSetBackgroundColor ([CARD, PICKED] select _active);
    (_choice controlsGroupCtrl 12) ctrlSetTextColor ([MUTED, AMBER] select _active);
    if (!isNil "_text") then {(_choice controlsGroupCtrl 12) ctrlSetText _text};
};

switch _mode do {
    case "action": {
        private _console = _display;    // no menu yet
        if (!hasInterface || {isNull _console}) exitWith {};
        _console addAction [
            "<t color='#FF9E33'>Drop Master Panel</t>",
            {["open", _this select 0] call STB73_DropPod_fnc_menu},
            nil, 6, true, true, "",
            "['allowed', _target, _this] call STB73_DropPod_fnc_menu",
            4
        ];
    };

    case "allowed": {
        private _main = _display getVariable ["STB73_DropPod_main", objNull];
        if (isNull _main) exitWith {false};
        private _side = (createHashMapFromArray (_main getVariable ["STB73_DropPod_console", []])) getOrDefault ["side", "ANY"];
        _side == "ANY" || {side group _argument == ([west, east, independent] param [["WEST", "EAST", "INDEPENDENT"] find _side, civilian])}
    };

    case "open": {
        private _console = _display getVariable ["STB73_DropPod_main", objNull];
        if (isNull _console) exitWith {};
        uiNamespace setVariable ["STB73_DropPod_menuFrom", _display];
        uiNamespace setVariable ["STB73_DropPod_menuConsole", _console];
        createDialog "STB73_DropPod_Menu";
    };

    case "load": {
        private _console = call _fnc_console;
        private _settings = call _fnc_settings;
        private _last = createHashMapFromArray (profileNamespace getVariable ["STB73_DropPod_menu", []]);
        private _ships = (call _fnc_ships) apply {_x select 0};
        private _ship = _settings getOrDefault ["ship", ""];
        if (_ship == "") then {_ship = _ships select 0};     // not the last one: after one drop without a ship there would never be one again
        if !(_ship in _ships) then {_ship = "None"};

        private _picked = createHashMapFromArray [
            ["ship", _ship],
            ["height", _settings getOrDefault ["height", 5000]],
            ["spread", _last getOrDefault ["spread", 20]],
            ["countdown", _last getOrDefault ["countdown", 10]],
            ["spot", _console getVariable ["STB73_DropPod_lastSpot", []]],
            ["bays", createHashMapFromArray (_console getVariable ["STB73_DropPod_lastBays", []])],   // bays with a landing spot of their own
            ["bay", ""],    // the one that the list and the map are for. "": all
            ["rows", []]    // what is in each row of the list: a pod, or a bay
        ];
        uiNamespace setVariable ["STB73_DropPod_menuPicked", _picked];

        (_display displayCtrl 1900) sliderSetRange [1000, 6000];
        (_display displayCtrl 1900) sliderSetSpeed [500, 500];
        (_display displayCtrl 1900) sliderSetPosition (_picked get "height");
        (_display displayCtrl 1901) sliderSetRange [10, 100];
        (_display displayCtrl 1901) sliderSetSpeed [10, 10];
        (_display displayCtrl 1901) sliderSetPosition (_picked get "spread");

        private _map = _display displayCtrl 1200;
        private _spot = _picked get "spot";
        private _center = if (_spot isEqualTo []) then {getPosWorld _console} else {_spot};
        _map ctrlMapAnimAdd [0, 0.15, _center];
        ctrlMapAnimCommit _map;

        // One button for all, and one for each bay
        private _bays = _console getVariable ["STB73_DropPod_bays", []];
        private _buttons = if (count _bays > 1) then {["ALL"] + (_bays apply {toUpper _x})} else {[]};
        private _list = _display displayCtrl 1500;
        (ctrlPosition _list) params ["_left", "_top", "_width", "_height"];
        for "_i" from 0 to 6 do {
            private _choice = _display displayCtrl (2320 + _i);
            if (_i >= count _buttons) then {_choice ctrlShow false; continue};
            private _each = _width / count _buttons;
            (ctrlPosition _choice) params ["", "", "", "_tall"];
            _choice ctrlSetPosition [_left + _each * _i, _top, _each * 0.96, _tall];
            _choice ctrlCommit 0;
            {
                private _part = _choice controlsGroupCtrl _x;
                (ctrlPosition _part) params ["_x0", "_y0", "", "_h0"];
                _part ctrlSetPosition [_x0, _y0, _each * 0.96 - 2 * _x0, _h0];
                _part ctrlCommit 0;
            } forEach [10, 11, 12, 13];
            (_choice controlsGroupCtrl 12) ctrlSetText (_buttons select _i);
        };
        if (_buttons isNotEqualTo []) then {
            private _tall = (ctrlPosition (_display displayCtrl 2320)) select 3;
            _list ctrlSetPosition [_left, _top + _tall * 1.15, _width, _height - _tall * 1.15];
            _list ctrlCommit 0;
        };

        ["update", _display] call STB73_DropPod_fnc_menu;
        [{
            params ["_display", "_handle"];
            if (isNull _display) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
            ["update", _display] call STB73_DropPod_fnc_menu;
        }, 0.25, _display] call CBA_fnc_addPerFrameHandler;
    };

    case "update": {
        private _console = call _fnc_console;
        if (isNull _console || {!alive player} || {player distance (uiNamespace getVariable ["STB73_DropPod_menuFrom", _console]) > 12}) exitWith {
            _display closeDisplay 2;
        };
        private _picked = call _fnc_picked;
        private _settings = call _fnc_settings;

        // Pods
        private _list = _display displayCtrl 1500;
        private _pods = _console getVariable ["STB73_DropPod_pods", []];
        private _going = [_console] call STB73_DropPod_fnc_going;
        private _bays = _console getVariable ["STB73_DropPod_bays", []];
        private _bay = _picked get "bay";
        private _staying = (_console getVariable ["STB73_DropPod_choice", [[], [], []]]) param [2, []];
        private _rows = _pods select {_bay == "" || {_x getVariable ["STB73_DropPod_bay", ""] == _bay}};
        if (_bay != "") then {_rows = [_bay] + _rows};
        _picked set ["rows", _rows];
        while {lbSize _list > count _rows} do {_list lbDelete (lbSize _list - 1)};
        {
            if (lbSize _list <= _forEachIndex) then {_list lbAdd ""};
            if (_x isEqualType "") then {
                private _goes = !(_x in _staying);
                _list lbSetText [_forEachIndex, "WHOLE BAY"];
                _list lbSetTextRight [_forEachIndex, ["Stays", "Goes along"] select _goes];
                private _color = [MUTED, AMBER] select _goes;
                _list lbSetColor [_forEachIndex, _color];
                _list lbSetSelectColor [_forEachIndex, _color];
                _list lbSetColorRight [_forEachIndex, _color];
                _list lbSetSelectColorRight [_forEachIndex, _color];
                continue;
            };
            private _soldier = gunner _x;
            private _here = !isNull _x && {!(_x getVariable ["STB73_DropPod_falling", false])};
            private _goes = _x in _going;
            private _name = vehicleVarName _x;
            if (_name == "") then {_name = format ["Pod %1", (_pods find _x) + 1]};
            private _inBay = _x getVariable ["STB73_DropPod_bay", ""];
            if (_bay == "" && {_inBay != ""}) then {_name = _name + "  -  " + _inBay};
            _list lbSetText [_forEachIndex, format ["%1  %2", ["   ", "> "] select _goes, toUpper (_name splitString "_" joinString " ")]];
            _list lbSetTextRight [_forEachIndex, if (!_here) then {"Gone"} else {if (isNull _soldier) then {"Empty"} else {name _soldier}}];
            private _color = [MUTED, AMBER] select _goes;
            _list lbSetColor [_forEachIndex, _color];
            _list lbSetSelectColor [_forEachIndex, _color];
            _list lbSetColorRight [_forEachIndex, [MUTED, TEXT] select _goes];
            _list lbSetSelectColorRight [_forEachIndex, [MUTED, TEXT] select _goes];
        } forEach _rows;
        _picked set ["going", _going];
        if (count _bays > 1) then {
            {[2320 + _forEachIndex, _x == _bay] call _fnc_mark} forEach ([""] + _bays);
        };
        (_display displayCtrl 1202) ctrlSetText format ["%1 of %2 will drop", count _going, count _pods];

        // Choices
        private _ships = call _fnc_ships;
        private _fixed = (_settings getOrDefault ["ship", ""]) != "";
        for "_i" from 0 to 2 do {
            private _choice = _display displayCtrl (2300 + _i);
            private _ship = _ships param [_i, []];
            private _show = _ship isNotEqualTo [] && {!_fixed || {_ship select 0 == _picked get "ship"}};
            if (ctrlShown _choice isNotEqualTo _show) then {_choice ctrlShow _show};
            if (_show) then {[2300 + _i, _ship select 0 == _picked get "ship", _ship select 1] call _fnc_mark};
        };
        {
            [2310 + _forEachIndex, _x == _picked get "countdown", [format ["%1 s", _x], "NONE"] select (_x == 0)] call _fnc_mark;
        } forEach COUNTDOWNS;
        (_display displayCtrl 1203) ctrlSetText format ["%1 m", _picked get "height"];
        (_display displayCtrl 1204) ctrlSetText format ["%1 m", _picked get "spread"];

        // What is still missing, or how the drop is going
        private _own = _picked get "bays";
        private _spot = if (_bay == "") then {_picked get "spot"} else {_own getOrDefault [_bay, _picked get "spot"]};
        (_display displayCtrl 1201) ctrlSetText (if (_spot isEqualTo []) then {"Click the map"} else {"Grid " + mapGridPosition _spot});
        private _countdown = _console getVariable ["STB73_DropPod_countdown", []];
        private _launch = _display displayCtrl 2200;
        private _status = _display displayCtrl 1205;
        private _say = {
            params ["_text", "_color"];
            _status ctrlSetText _text;
            _status ctrlSetTextColor _color;
        };
        if (_countdown isNotEqualTo []) exitWith {
            private _left = ceil ((_countdown select 0) - CBA_missionTime);
            _launch ctrlSetText "ABORT";
            _launch ctrlEnable (_left > 0);
            [if (_left > 0) then {format ["LAUNCH IN %1", _left]} else {"PODS AWAY"}, AMBER] call _say;
        };
        _launch ctrlSetText "LAUNCH";
        // People can still get in while it counts down
        private _problem = switch (true) do {
            case (_picked get "spot" isEqualTo [] && {_bays isEqualTo [] || {_bays findIf {!(_x in _staying) && {!(_x in _own)}} >= 0}}): {
                ["Pick a landing spot on the map", "Pick a landing spot for each bay"] select (count _own > 0)
            };
            case (_going isEqualTo [] && {_picked get "countdown" == 0}): {"Nobody is in a pod yet"};
            default {
                private _wrong = ([_picked get "spot"] + values _own) select {_x isNotEqualTo [] && {([_x] call _fnc_allowed) != ""}};
                if (_wrong isEqualTo []) then {""} else {[_wrong select 0] call _fnc_allowed}
            };
        };
        _launch ctrlEnable (_problem == "");
        if (_problem == "") then {
            private _ship = (_ships select {_x select 0 == _picked get "ship"}) param [0, ["None"]];
            private _from = if (_ship select 0 == "None") then {"No ship"} else {"From the " + toLower (_ship select 1)};
            [if (_going isEqualTo []) then {
                _from + ". Get in the pods before it reaches zero."
            } else {
                format ["%1, about %2 s to the ground.", _from, round ((_picked get "height") / 160 + 6)]
            }, TEXT] call _say;
        } else {
            [_problem, [MUTED, RED] select (_spot isNotEqualTo [] && {([_spot] call _fnc_allowed) != ""})] call _say;
        };
    };

    case "pod": {
        if (_argument < 0) exitWith {};
        private _console = call _fnc_console;
        private _pod = ((call _fnc_picked) get "rows") param [_argument, objNull];     // or a whole bay
        // Kept at the console, so that everyone sees the same list and it can change until zero
        private _choice = +(_console getVariable ["STB73_DropPod_choice", [[], [], []]]);
        private _list = _choice select (if (_pod isEqualType "") then {2} else {parseNumber alive gunner _pod});
        if (_pod in _list) then {
            _list deleteAt (_list find _pod);
        } else {
            _list pushBack _pod;
        };
        _console setVariable ["STB73_DropPod_choice", _choice, true];
        // So that the same row can be clicked again
        (_display displayCtrl 1500) lbSetCurSel -1;
        ["update", _display] call STB73_DropPod_fnc_menu;
    };

    case "choose": {
        private _picked = call _fnc_picked;
        switch (true) do {
            case (_argument < 2310): {_picked set ["ship", ((call _fnc_ships) param [_argument - 2300, ["None"]]) select 0]};
            case (_argument < 2320): {_picked set ["countdown", COUNTDOWNS select (_argument - 2310)]};
            default {
                private _bay = ([""] + (call _fnc_console getVariable ["STB73_DropPod_bays", []])) param [_argument - 2320, ""];
                _picked set ["bay", _bay];
            };
        };
        ["update", _display] call STB73_DropPod_fnc_menu;
    };

    case "slider": {
        private _picked = call _fnc_picked;
        _picked set ["height", 100 * round (sliderPosition (_display displayCtrl 1900) / 100)];
        _picked set ["spread", 5 * round (sliderPosition (_display displayCtrl 1901) / 5)];
        ["update", _display] call STB73_DropPod_fnc_menu;
    };

    case "map": {
        _argument params ["_map", "_button", "_x", "_y"];
        if (_button != 0) exitWith {};
        private _picked = call _fnc_picked;
        private _spot = _map ctrlMapScreenToWorld [_x, _y];
        if (_picked get "bay" == "") then {
            _picked set ["spot", _spot];
            _picked set ["bays", createHashMap];    // everyone goes there
        } else {
            (_picked get "bays") set [_picked get "bay", _spot];
        };
        ["update", _display] call STB73_DropPod_fnc_menu;
    };

    case "draw": {
        private _map = _argument;
        private _console = call _fnc_console;
        private _picked = call _fnc_picked;
        {
            _x params ["_middle", "_a", "_b", "_angle", "_isRectangle"];
            if (_isRectangle) then {
                _map drawRectangle [_middle, _a, _b, _angle, [0.33, 0.86, 0.73, 1], ""];
            } else {
                _map drawEllipse [_middle, _a, _b, _angle, [0.33, 0.86, 0.73, 1], ""];
            };
        } forEach ((call _fnc_settings) getOrDefault ["areas", []]);
        _map drawIcon ["\a3\ui_f\data\map\markers\military\box_ca.paa", [0.33, 0.86, 0.73, 1], getPosWorld _console, 18, 18, 0, "Console", 0, 0.05, "RobotoCondensed", "right"];

        private _own = _picked getOrDefault ["bays", createHashMap];
        private _bays = _console getVariable ["STB73_DropPod_bays", []];
        // The spot for all is left out when every bay has its own
        private _spots = if (_bays isNotEqualTo [] && {_bays findIf {!(_x in _own)} < 0}) then {[]} else {[["LZ", _picked getOrDefault ["spot", []]]]};
        {_spots pushBack ["LZ " + toUpper _x, _own get _x]} forEach (_bays select {_x in _own});
        {
            _x params ["_name", "_spot"];
            if (_spot isEqualTo []) then {continue};
            private _good = ([_spot] call _fnc_allowed) == "";
            private _color = [RED, AMBER] select _good;
            private _pods = {
                private _bay = _x getVariable ["STB73_DropPod_bay", ""];
                if (_name == "LZ") then {!(_bay in _own)} else {_name == "LZ " + toUpper _bay}
            } count (_picked getOrDefault ["going", []]);
            if (_pods > 1) then {
                // As many rings as fn_spotFor.sqf makes
                private _rings = if (_pods <= 9) then {1} else {ceil ((sqrt (12 * _pods - 3) - 3) / 6)};
                private _radius = (_picked get "spread") * (_rings + 0.2);
                _map drawEllipse [_spot, _radius, _radius, 0, _color, ""];
            };
            _map drawIcon ["\a3\ui_f\data\map\markers\military\end_ca.paa", _color, _spot, 28, 28, 0, _name, 0, 0.06, "RobotoCondensedBold", "right"];
        } forEach _spots;
    };

    case "launch": {
        private _console = call _fnc_console;
        if ((_console getVariable ["STB73_DropPod_countdown", []]) isNotEqualTo []) exitWith {
            [_console, player] remoteExecCall ["STB73_DropPod_fnc_launch", 2];
        };
        private _picked = call _fnc_picked;
        private _settings = ["ship", "height", "spread", "countdown"] apply {[_x, _picked get _x]};
        profileNamespace setVariable ["STB73_DropPod_menu", _settings select {_x select 0 != "ship"}];
        private _own = _picked get "bays";
        _settings pushBack ["bays", (keys _own) apply {[_x, _own get _x]}];
        private _spot = _picked get "spot";
        if (_spot isEqualTo []) then {_spot = (values _own) param [0, []]};
        [_console, player, [], _spot, _settings] remoteExecCall ["STB73_DropPod_fnc_launch", 2];
        // Time to get in. The menu opens again at the console, to stop the countdown
        _display closeDisplay 1;
    };
};
