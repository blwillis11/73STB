/*
    The occupant's group on the tall screen left of the face screen, up to eight names. Only this player sees it.
    Green: in a pod too, pale: on foot or elsewhere, red: dead.

    0: OBJECT - the pod
    1: OBJECT - whose group. objNull clears the list
    2: ARRAY  - the lines this function returned last time, so that only changed ones are drawn again

    Returns the lines.
*/
params ["_pod", "_unit", ["_shown", []]];
private _allowed = toArray "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-. ";
private _units = if (isNull _unit) then {[]} else {units _unit};
if (count _units > 8) then {
    // Never leave out the leader or the player
    private _first = [leader _unit, _unit];
    _units = (_first arrayIntersect _first) + (_units - _first);
    _units resize 8;
};

private _lines = [];
for "_i" from 0 to 7 do {
    private _member = _units param [_i, objNull];
    private _line = "";
    if (!isNull _member) then {
        private _words = (toString ((toArray toUpper name _member) select {_x in _allowed}) splitString " ") select {_x != ""};
        private _color = switch (true) do {
            case (!alive _member): {"#ff4a38"};
            case (vehicle _member isKindOf "STB73_DropPod"): {"#2fd04a"};
            default {"#a8e8d8"};
        };
        // The strips on the screen show the middle eighth of this square. The first number in text() is up and down (1: middle), the second left and right (0: left)
        _line = format [
            "#(argb,512,512,3)text(1,0,""RobotoCondensed"",0.11,""#000000b0"",""%1"",""%2 %3"")",
            _color, [" ", "+"] select (_member == leader _member), (_words param [count _words - 1, "UNKNOWN"]) select [0, 14]
        ];
    };
    if (_line != _shown param [_i, ""]) then {_pod setObjectTexture [7 + _i, _line]};
    _lines pushBack _line;
};
_lines
