/*
 * True when the unit's helmet or facewear is set up for the TCP VISR.
 *
 * TCP marks this gear with one of the config entries below. Whether the VISR
 * is currently switched on is not checked: TCP's own state variable is unknown.
 *
 * Arguments: 0: Unit <OBJECT>
 * Return: <BOOL>
 */
params ["_unit"];

if (isNil "STB73_tcpHud_visrCache") then {STB73_tcpHud_visrCache = createHashMap};

private _fnc_check = {
    params ["_root", "_class"];
    if (_class == "") exitWith {false};

    private _cached = STB73_tcpHud_visrCache get _class;
    if (!isNil "_cached") exitWith {_cached};

    private _config = configFile >> _root >> _class;
    private _result = isArray (_config >> "TCP_visrClasses")
        || {isText (_config >> "TCP_visrRscTitlesClass")}
        || {isText (_config >> "TCP_visrActivatedClass")};
    STB73_tcpHud_visrCache set [_class, _result];
    _result
};

(["CfgWeapons", headgear _unit] call _fnc_check) || {["CfgGlasses", goggles _unit] call _fnc_check}
