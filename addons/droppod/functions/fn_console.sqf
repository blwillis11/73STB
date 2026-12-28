/*
    Makes an object the console of some drop pods: whoever uses it gets the drop menu.
    The module "Drop Pod Console" does this. From a script, on the server:

    0: OBJECT or ARRAY - the console, any object. Several consoles share the same pods
    1: ARRAY  - the pods, as objects or variable names. Several bays: [name, [pods]] for each one, up to 6. The players can then
                pick bays, and a landing spot for each
    2: ARRAY  - what the module can set, as [name, value] pairs. All optional:
        "side"    "ANY", "WEST", "EAST" or "INDEPENDENT": who may use it (Default: "ANY")
        "ship"    a class of STB73_DropPod_Ships, "None", or "" to let the players choose (Default: "")
        "height"  meters over the ground the slider starts at (Default: 5000)
        "refill"  true: the pods stay for the next drop, false: each one goes away once it has been used (Default: true)
        "cleanUp" minutes after landing until an empty pod goes away, 0 for never (Default: 10)
        "areas"   triggers. If there are any, pods can only land inside them (Default: [])

    Example: [myConsole, ["pod_1", "pod_2"], [["ship", "Frigate"]]] call STB73_DropPod_fnc_console
    Example: [myConsole, [["Alpha", ["pod_1", "pod_2"]], ["Bravo", ["pod_3", "pod_4"]]]] call STB73_DropPod_fnc_console
*/
params ["_consoles", "_pods", ["_settings", []]];
if (!isServer) exitWith {};
if (_consoles isEqualType objNull) then {_consoles = [_consoles]};
_consoles = _consoles select {!isNull _x};
if (_consoles isEqualTo []) exitWith {};

private _all = createHashMapFromArray [
    ["side", "ANY"], ["ship", ""], ["height", 5000], ["refill", true], ["cleanUp", 10], ["areas", []]
];
{_all set _x} forEach _settings;
// As plain shapes: a trigger may exist on the server only
_all set ["areas", (_all get "areas") apply {
    (triggerArea _x) params ["_a", "_b", "_angle", "_isRectangle"];
    [getPosWorld _x, _a, _b, _angle, _isRectangle]
}];

private _bays = [];
private _given = [];
{
    if (_x isEqualType []) then {
        _x params ["_bay", "_inBay"];
        if (_bay in _bays || {count _bays < 6}) then {_bays pushBackUnique _bay} else {_bay = ""};
        {_given pushBack [_x, _bay]} forEach _inBay;
    } else {
        _given pushBack [_x, ""];
    };
} forEach _pods;
_pods = [];
{
    _x params ["_pod", "_bay"];
    if (_pod isEqualType "") then {_pod = missionNamespace getVariable [_pod, objNull]};
    if (_pod isEqualType objNull && {_pod isKindOf "STB73_DropPod"} && {!(_pod in _pods)}) then {
        _pods pushBack _pod;
        _pod setVariable ["STB73_DropPod_bay", _bay, true];
    };
} forEach _given;

// The first console keeps everything, the others point to it
private _main = _consoles select 0;
_main setVariable ["STB73_DropPod_console", (keys _all) apply {[_x, _all get _x]}, true];
_main setVariable ["STB73_DropPod_pods", _pods, true];
_main setVariable ["STB73_DropPod_countdown", [], true];
_main setVariable ["STB73_DropPod_bays", _bays, true];
_main setVariable ["STB73_DropPod_choice", [[], [], []], true];   // empty pods that go, pods with someone in them that stay, bays that stay
{
    _x setVariable ["STB73_DropPod_main", _main, true];
    ["action", _x] remoteExecCall ["STB73_DropPod_fnc_menu", 0, _x];
} forEach _consoles;
