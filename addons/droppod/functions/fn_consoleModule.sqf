/*
    The module "Drop Pod Console": makes the synced objects consoles of the pods named in it. Runs on the server.
    Zeus has nothing to sync: there it is the object the module is dropped on, or the nearest one, with the pods around it.
*/
params ["_logic"];
if (!isServer) exitWith {};
if (!canSuspend) exitWith {_this spawn STB73_DropPod_fnc_consoleModule};
waitUntil {time > 0};
if (isNull _logic) exitWith {};

private _byZeus = _logic getVariable ["BIS_fnc_moduleInit_isCuratorPlaced", false];
private _fnc_tell = {
    params ["_text"];
    _text = "Drop Pod Console: " + _text;
    diag_log text _text;
    if (is3DENPreview) then {systemChat _text};
    if (_byZeus) then {_text remoteExecCall ["systemChat", _logic]};
};

private _synced = synchronizedObjects _logic;
private _areas = _synced select {_x isKindOf "EmptyDetector"};
private _pods = _synced select {_x isKindOf "STB73_DropPod"};
private _consoles = _synced - _areas - _pods select {!(_x isKindOf "Logic") && {!(_x isKindOf "CAManBase")}};

private _fnc_named = {
    params ["_names"];
    private _found = [];
    {
        private _pod = missionNamespace getVariable [_x, objNull];
        if (_pod isEqualType objNull && {_pod isKindOf "STB73_DropPod"}) then {
            _found pushBackUnique _pod;
        } else {
            [format ["there is no drop pod with the variable name %1.", _x]] call _fnc_tell;
        };
    } forEach (_names splitString " ,;" + toString [9, 10, 13]);
    _found
};
private _names = _logic getVariable ["pods", ""];
if (":" in _names) then {
    // Several bays: "Alpha: pod_1, pod_2; Bravo: pod_3, pod_4"
    {
        private _parts = _x splitString ":";
        if (count _parts > 1) then {
            private _inBay = [_parts select 1] call _fnc_named;
            _pods = _pods - _inBay;
            if (_inBay isNotEqualTo []) then {_pods pushBack [trim (_parts select 0), _inBay]};
        } else {
            _pods append ([_x] call _fnc_named);
        };
    } forEach (_names splitString ";");
} else {
    {_pods pushBackUnique _x} forEach ([_names] call _fnc_named);
};

if (_byZeus && {_consoles isEqualTo []}) then {
    sleep 0.5;  // until it is attached
    private _object = attachedTo _logic;
    if (isNull _object || {_object isKindOf "STB73_DropPod"}) then {
        private _near = nearestObjects [_logic, ["Thing", "Static", "LandVehicle", "ReammoBox_F"], 6] select {
            !(_x isKindOf "STB73_DropPod") && {getObjectType _x == 8} && {!(_x isKindOf "Logic")}
        };
        _object = _near param [0, objNull];
    };
    if (!isNull _object) then {_consoles = [_object]};
};
if (_consoles isEqualTo []) exitWith {
    ["sync it to the object that players should use, such as a terminal or a laptop."] call _fnc_tell;
};
if (_pods isEqualTo []) then {
    // Nothing named: whatever stands around the console
    _pods = nearestObjects [_consoles select 0, ["STB73_DropPod"], 50];
};
if (_pods isEqualTo []) exitWith {
    ["enter the variable names of the drop pods, or put them within 50 m of the console."] call _fnc_tell;
};

private _settings = [
    ["side", _logic getVariable ["side", "ANY"]],
    ["ship", _logic getVariable ["ship", ""]],
    ["height", _logic getVariable ["height", 5000]],
    ["refill", (_logic getVariable ["refill", 1]) in [true, 1]],
    ["cleanUp", _logic getVariable ["cleanUp", 10]],
    ["areas", _areas]
];
[_consoles, _pods, _settings] call STB73_DropPod_fnc_console;
