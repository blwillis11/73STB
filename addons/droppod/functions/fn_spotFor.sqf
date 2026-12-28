/*
    Where one pod of a drop should land: the first on the spot, up to eight others in a ring around it. More than that land in
    several rings, 6, 12, 18 and so on, so that they stay about as far apart as with a few.

    0: ARRAY  - the landing spot
    1: NUMBER - which pod, the first is 0
    2: NUMBER - how many pods land there
    3: NUMBER - how far apart, in meters

    Returns a position. fn_placeFor.sqf finds free ground near it. fn_menu.sqf draws a circle around all rings.
*/
params ["_center", "_index", "_count", "_spread"];
if (_index < 1) exitWith {_center};

private _ring = 1;
private _first = 1;     // the first pod in this ring
private _fits = [6, 8] select (_count <= 9);
while {_index >= _first + _fits} do {
    _first = _first + _fits;
    _ring = _ring + 1;
    _fits = 6 * _ring;
};
private _here = _fits min (_count - _first);
_center getPos [_spread * (_ring - 0.2 + random 0.4), 360 / _here * (_index - _first) + 30 * (_ring - 1) + random (15 / _ring)]
