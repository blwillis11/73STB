/*
 * Refreshes the squad panel, opening or closing it as needed.
 *
 * Arguments: None
 * Return: None
 */
disableSerialization;

private _unit = call CBA_fnc_currentUnit;
private _display = uiNamespace getVariable ["STB73_tcpHud_display", displayNull];

private _show = STB73_tcpHud_enabled
    && STB73_tcpHud_visible
    && {alive _unit}
    && {!(_unit getVariable ["ACE_isUnconscious", false])}
    && {isNull findDisplay 312} // Zeus
    && {!STB73_tcpHud_requireVisr || {[_unit] call STB73_tcpHud_fnc_hasVisr}};

if (!_show) exitWith {
    if (!isNull _display) then {"STB73_tcpHud" cutText ["", "PLAIN"]};
};

if (isNull _display) then {
    "STB73_tcpHud" cutRsc ["STB73_tcpHud_SquadPanel", "PLAIN", 0, false];
    _display = uiNamespace getVariable ["STB73_tcpHud_display", displayNull];
};
if (isNull _display) exitWith {};

private _rows = _display getVariable "STB73_tcpHud_rows";
if (isNil "_rows") then {_rows = [_display] call STB73_tcpHud_fnc_createRows};

// Leader first, then group order
private _leader = leader _unit;
private _members = units _unit - [_unit];
if (_leader in _members) then {_members = [_leader] + (_members - [_leader])};

{
    private _controls = _x;
    private _used = _forEachIndex < count _members;
    {_x ctrlShow _used} forEach _controls;

    if (_used) then {
        _controls params ["", "_bar", "_nameText", "_statusText", "_distanceText"];
        ([_members select _forEachIndex, _unit] call STB73_tcpHud_fnc_getMemberInfo)
            params ["_name", "_teamColor", "_status", "_statusColor", "_distance"];

        _bar ctrlSetBackgroundColor _teamColor;
        _nameText ctrlSetText _name;
        _nameText ctrlSetTextColor _teamColor;
        _statusText ctrlSetText _status;
        _statusText ctrlSetTextColor _statusColor;
        _distanceText ctrlSetText _distance;
    };
} forEach _rows;
