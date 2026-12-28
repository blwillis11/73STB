/*
    Starts the countdown of the drop menu (fn_menu.sqf), or stops it. Until zero the linked pods stay open: people can still
    get in and out. Then whoever sits in them is moved into new pods under the ship, together with what is stored there, as in OPTRE's
    HEV drop. The linked pods stay where they are, empty and ready for the next drop. Server only.

    0: OBJECT - the console
    1: OBJECT - the player who pressed the button
    2: ARRAY  - pods that go even if nobody sits in them. The players can pick more in the menu
    3: ARRAY  - where the first pod lands. Nothing: stop the countdown
    4: ARRAY  - what was picked, as [name, value] pairs: "ship", "height", "spread", "countdown". A script can also set "fire" to false for a drop without reentry flames.
                "bays" is a list of [bay, landing spot] for bays that land somewhere else

    From a script: [myConsole, objNull, [], getMarkerPos "lz", [["ship", "None"], ["height", 5000]]] call STB73_DropPod_fnc_launch
*/
#define DOORS 1     // seconds for the doors to close
#define FADE 0.6    // until the picture is black
#define DARK 8      // from there to the launch
#define LIGHT 4     // seconds before the launch when the picture comes back: time to see the ship from the seat
#define ONE_SHIP 500    // meters between landing spots that one ship can serve
#define SEATED 10   // seconds that a player's machine has to change pods. The launch only waits this long if someone is late
#define NEAR 40     // meters around the console where players are told that nobody was in a pod

params ["_console", "_player", ["_extra", []], ["_spot", []], ["_picked", []]];
if (!isServer || {isNull _console}) exitWith {};

if ((_console getVariable ["STB73_DropPod_countdown", []]) isNotEqualTo []) exitWith {
    if (_spot isEqualTo []) then {_console setVariable ["STB73_DropPod_stop", true]};
};

private _settings = createHashMapFromArray (_console getVariable ["STB73_DropPod_console", []]);
private _all = createHashMapFromArray [["ship", "None"], ["height", 5000], ["spread", 20], ["countdown", 10], ["fire", true], ["bays", []]];
{_all set _x} forEach _picked;
private _areas = _settings getOrDefault ["areas", []];
private _fnc_wrong = {
    params ["_place"];
    _place isEqualTo [] || {surfaceIsWater _place} || {_areas isNotEqualTo [] && {_areas findIf {_place inArea _x} < 0}}
};
if ([_spot] call _fnc_wrong) exitWith {};
_all set ["bays", (_all get "bays") select {!([_x select 1] call _fnc_wrong)}];

if (_extra isNotEqualTo []) then {
    (_console getVariable ["STB73_DropPod_choice", [[], [], []]]) params ["_before", "_skipped", ["_staying", []]];
    _console setVariable ["STB73_DropPod_choice", [_before + _extra, _skipped - _extra, _staying], true];
};
_console setVariable ["STB73_DropPod_stop", false];
_console setVariable ["STB73_DropPod_lastSpot", _spot, true];
_console setVariable ["STB73_DropPod_lastBays", _all get "bays", true];
_console setVariable ["STB73_DropPod_countdown", [CBA_missionTime + (_all get "countdown")], true];

[_console, _spot, _all, _settings] spawn {
    params ["_console", "_spot", "_all", "_settings"];
    private _height = _all get "height";
    private _zero = (_console getVariable "STB73_DropPod_countdown") select 0;
    private _launch = _zero + DOORS + FADE + DARK;
    private _ship = configFile >> "STB73_DropPod_Ships" >> (_all get "ship");
    private _hasShip = isClass _ship && {isClass (configFile >> "CfgVehicles" >> (getArray (_ship >> "parts") select 0 select 0))};

    // The countdown: only for players who sit in one of these pods. Whoever gets out no longer sees or hears it
    private _told = [];
    private _fnc_tellSeated = {
        private _pods = _console getVariable ["STB73_DropPod_pods", []];
        private _players = allPlayers select {alive _x && {vehicle _x in _pods}};
        private _gone = _told select {!isNull _x && {!(_x in _players)}};
        if (_gone isNotEqualTo []) then {["out"] remoteExecCall ["STB73_DropPod_fnc_seat", _gone]};
        if (_players isNotEqualTo []) then {_this remoteExecCall ["STB73_DropPod_fnc_seat", _players]};
        _told = _players;
    };
    private _fnc_stopped = {_console getVariable ["STB73_DropPod_stop", false]};
    for "_left" from (_all get "countdown") to 1 step -1 do {
        waitUntil {CBA_missionTime >= _zero - _left || _fnc_stopped};
        if (call _fnc_stopped) exitWith {};
        ["tick", _left, _launch - CBA_missionTime] call _fnc_tellSeated;
    };
    waitUntil {CBA_missionTime >= _zero || _fnc_stopped};
    if (call _fnc_stopped) exitWith {
        ["stop"] call _fnc_tellSeated;
        _console setVariable ["STB73_DropPod_countdown", [], true];
    };

    // Zero: whoever sits in a pod now goes, and the empty pods that were picked
    private _pods = [_console] call STB73_DropPod_fnc_going;
    if (_pods isEqualTo []) exitWith {
        private _near = allPlayers select {_x distance _console < NEAR};
        if (_near isNotEqualTo []) then {["nobody"] remoteExecCall ["STB73_DropPod_fnc_seat", _near]};
        _console setVariable ["STB73_DropPod_countdown", [], true];
    };
    ["zero"] call _fnc_tellSeated;
    diag_log text format ["Drop pods: %1 from %2 m, ship %3 (%4)", count _pods, _height, _all get "ship", ["not there", "there"] select _hasShip];
    {
        [_x, "close"] call STB73_DropPod_fnc_door;
        [_x, 2] remoteExecCall ["lock", _x];
        _x setVariable ["STB73_DropPod_sealed", true, true];  // getting out doesn't open its doors
    } forEach _pods;

    private _fnc_tell = {
        private _players = (_pods apply {gunner _x}) select {!isNull _x && {isPlayer _x}};
        if (_players isNotEqualTo []) then {_this remoteExecCall ["STB73_DropPod_fnc_seat", _players]};
    };
    ["engine", 0, _launch - CBA_missionTime] call _fnc_tell;

    // One group of pods for each landing spot: the first pod on it, the others in rings around it
    private _spots = createHashMapFromArray (_all get "bays");
    private _groups = [];
    {
        private _where = _spots getOrDefault [_x getVariable ["STB73_DropPod_bay", ""], _spot];
        private _index = _groups findIf {(_x select 0) distance2D _where < 5};
        if (_index < 0) then {_index = _groups pushBack [_where, []]};
        (_groups select _index select 1) pushBack _x;
    } forEach _pods;
    private _places = [];
    {
        private _pod = _x;
        (_groups select (_groups findIf {_pod in (_x select 1)})) params ["_where", "_together"];
        private _wanted = [_where, _together find _pod, count _together, _all get "spread"] call STB73_DropPod_fnc_spotFor;
        _places pushBack ([_wanted, _places] call STB73_DropPod_fnc_placeFor);
    } forEach _pods;
    sleep DOORS;

    // Black while they change pods. They hang there in the dark at first, then see the ship and the ground until they are let go
    ["dark"] call _fnc_tell;
    sleep FADE;
    remoteExecCall ["STB73_DropPod_fnc_preload", 0];

    // The last drop's ship can still be there. All of its pods are gone by now
    {deleteVehicle _x} forEach (_console getVariable ["STB73_DropPod_vessel", []]);

    // A new pod for each one that goes
    private _drops = [];
    {
        private _drop = createVehicle ["STB73_DropPod", ASLToAGL ((_places select _forEachIndex) vectorAdd [0, 0, _height + 15 * _forEachIndex]), [], 0, "CAN_COLLIDE"];
        _drop allowDamage false;
        _drop setDir getDir _x;
        _drop setVariable ["STB73_DropPod_sealed", true, true];   // its doors stay shut until it has landed
        _drops pushBack _drop;
    } forEach _pods;
    private _vessel = [];
    if (_hasShip) then {
        // Landing spots far from each other get a ship each
        private _ships = [];
        {
            _x params ["_where", "_together"];
            _together = _together apply {_drops select (_pods find _x)};
            private _index = _ships findIf {(_x select 0) distance2D _where < ONE_SHIP};
            if (_index < 0) then {_ships pushBack [_where, _together]} else {(_ships select _index select 1) append _together};
        } forEach _groups;
        {
            _x params ["_where", "_together"];
            _vessel append ([_ship, [_where select 0, _where select 1, (getTerrainHeightASL _where max 0) + _height], _together] call STB73_DropPod_fnc_ship);
        } forEach _ships;
    };
    _console setVariable ["STB73_DropPod_vessel", _vessel];
    private _hooks = [];
    {
        // No ship, or no free bay in it: hung up in the air
        if (!_hasShip || {!(attachedTo _x in _vessel)}) then {
            private _up = (_places select _forEachIndex) vectorAdd [0, 0, _height + 15 * _forEachIndex];
            private _hook = createVehicle ["Land_HelipadEmpty_F", ASLToAGL _up, [], 0, "CAN_COLLIDE"];    // see fn_ship.sqf
            _hook setPosASL _up;
            _x attachTo [_hook, [0, 0, 0]];
            _hooks pushBack _hook;
        };
    } forEach _drops;

    // Everyone and everything stored goes over into the new pods
    private _back = _launch - LIGHT;
    private _soldiers = _pods apply {if (alive gunner _x) then {gunner _x} else {objNull}};
    private _moving = [];
    {
        private _drop = _drops select _forEachIndex;
        private _soldier = _soldiers select _forEachIndex;
        [_x, _drop] call STB73_DropPod_fnc_moveCargo;
        if (!isNull _soldier) then {
            _moving pushBack [_soldier, _drop];
            // For the LZ screen, already while they hang there
            _drop setVariable ["STB73_DropPod_ground", _places select _forEachIndex, true];
            ["watch", _places select _forEachIndex, side group _soldier] call STB73_DropPod_fnc_threat;
            [_soldier, _drop, netId _drop] remoteExec ["STB73_DropPod_fnc_changePod", _soldier];
        };
    } forEach _pods;
    private _until = CBA_missionTime + SEATED;
    waitUntil {
        sleep 0.1;
        CBA_missionTime > _until || {_moving findIf {_x params ["_soldier", "_drop"]; alive _soldier && {gunner _drop != _soldier}} < 0}
    };
    {
        _x params ["_soldier", "_drop"];
        if (gunner _drop != _soldier) then {
            diag_log text format ["Drop pods: %1 did not get into the new pod in time", _soldier];
            _soldiers set [_drops find _drop, objNull];
            if (isPlayer _soldier) then {["light"] remoteExecCall ["STB73_DropPod_fnc_seat", _soldier]};   // not left in the dark
        };
    } forEach _moving;
    {[_x, 2] remoteExecCall ["lock", _x]} forEach _drops;

    // The linked pods are free again, or gone if they only serve once
    {
        _x setVariable ["STB73_DropPod_sealed", false, true];
        if (_settings getOrDefault ["refill", true]) then {[_x, "open"] call STB73_DropPod_fnc_door} else {deleteVehicle _x};
    } forEach _pods;
    if !(_settings getOrDefault ["refill", true]) then {
        _console setVariable ["STB73_DropPod_pods", (_console getVariable ["STB73_DropPod_pods", []]) - _pods, true];
    };
    _console setVariable ["STB73_DropPod_choice", [[], [], []], true];
    {
        _x addCuratorEditableObjects [_drops, true];
    } forEach allCurators;

    // From here on it is about the new pods. The sounds must end with the launch, however long the ship took to load
    _pods = _drops;
    sleep ((_back - CBA_missionTime) max 0);
    ["light", 0, LIGHT] call _fnc_tell;
    sleep (LIGHT - 2);
    ["tone", 0, 2] call _fnc_tell;
    sleep 2;

    // One after another, but nobody waits for more than 6 seconds. At full speed that leaves 30 m between two of 28 pods
    private _between = 0.35 min (6 / count _pods);
    {
        private _pod = _x;
        private _soldier = if (alive gunner _pod) then {gunner _pod} else {_soldiers select _forEachIndex};
        private _from = getPosASL _pod;
        detach _pod;
        [_pod, [0, 0, 1]] remoteExecCall ["setVectorUp", _pod];
        [_pod, _soldier, _places select _forEachIndex, _from, _all get "fire"] call STB73_DropPod_fnc_start;
        playSound3D ["OPTRE_FunctionsLibrary\sound\PodDetach.ogg", _pod, false, _from, 2, 1, 500];
        if (isPlayer _soldier) then {["launch"] remoteExecCall ["STB73_DropPod_fnc_seat", _soldier]};
        sleep _between;
    } forEach _pods;
    {deleteVehicle _x} forEach _hooks;

    sleep 3;
    _console setVariable ["STB73_DropPod_countdown", [], true];
    // Taking away something as big as a ship can stop the picture for a moment, so not while anyone is still in the air
    private _latest = time + 120;
    waitUntil {
        sleep 1;
        time > _latest || {_pods findIf {!isNull _x && {_x getVariable ["STB73_DropPod_falling", false]}} < 0}
    };
    sleep 20;
    {
        deleteVehicle _x;
        sleep 0.5;
    } forEach _vessel;

    // Used pods go away when nobody needs them any more
    private _minutes = _settings getOrDefault ["cleanUp", 10];
    if (_minutes <= 0) exitWith {};
    sleep (60 * _minutes);
    while {_pods = _pods select {!isNull _x}; _pods isNotEqualTo []} do {
        {
            private _pod = _x;
            if (isNull gunner _pod && {allPlayers findIf {_x distance _pod < 50} < 0}) then {deleteVehicle _pod};
        } forEach _pods;
        sleep 30;
    };
};
