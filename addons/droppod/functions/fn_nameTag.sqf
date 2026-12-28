/*
    The line under a face on the screens in the door: last name, number and pay grade, in green.

    0: OBJECT - whose name (objNull for none)

    Returns a texture.

    Example: _pod setObjectTexture [5, [player] call STB73_DropPod_fnc_nameTag]
*/
params ["_unit"];
if (isNull _unit) exitWith {""};

// Only what fits and can't break the texture's own text
private _allowed = toArray "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-. ";
private _name = toString ((toArray toUpper name _unit) select {_x in _allowed});
private _words = (_name splitString " ") select {_x != ""};
if (_words isEqualTo []) exitWith {""};
private _last = (_words select -1) select [0, 12];

// Always the same number for the same name
private _number = 0;
{_number = (_number * 31 + _x + 7) mod 899981} forEach toArray _name;
private _grade = ["E2", "E4", "E5", "O1", "O3", "O4", "O6"] param [rankId _unit, "E2"];

// The strips on the screens show the middle eighth of this square
format [
    "#(argb,1024,1024,3)text(1,1,""RobotoCondensed"",0.085,""#000000b0"",""#2fd04a"",""%1  %2.%3(%4)"")",
    _last, (_words select 0) select [0, 1], _number + 100000, _grade
]
