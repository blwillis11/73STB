/*
 * Builds the squad list on the VISR display, replacing the previous rows.
 * STB73_tcpHud_fnc_updateSquadList places them, as that depends on their text.
 *
 * Arguments: 0: VISR display <DISPLAY>, 1: Number of members <NUMBER>
 * Return: Rows, each [icon, name, detail] <ARRAY>
 */
disableSerialization;
params ["_display", "_count"];

{
    {ctrlDelete _x} forEach _x;
} forEach (_display getVariable ["STB73_tcpHud_rows", []]);

private _rows = [];
for "_i" from 1 to _count do {
    _rows pushBack (
        ["STB73_tcpHud_RscIcon", "STB73_tcpHud_RscText", "STB73_tcpHud_RscText"] apply {_display ctrlCreate [_x, -1]}
    );
};

_display setVariable ["STB73_tcpHud_rows", _rows];
_display setVariable ["STB73_tcpHud_columnWidths", []];
_rows
