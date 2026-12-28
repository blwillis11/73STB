/*
    Shows a blown door on its way, on one machine. In the air it tips forward by a right angle, so it comes down flat on its outside,
    slides a little and lies still. By then the server has put a door there for everyone, and this one goes. Called by fn_throwDoor.sqf.

    0: ARRAY  - the middle of the door at the start, world position as all of them
    1: ARRAY  - where it touches the ground
    2: ARRAY  - where it comes to rest
    3: NUMBER - the direction that it faces at the start
    4: NUMBER - the direction that it flies in
    5: ARRAY  - the slope of the ground there
    6: ARRAY  - the direction of flight along that slope
    7: NUMBER - seconds in the air
    8: NUMBER - m/s upward at the start
*/
#define SLIDES 0.4      // seconds
#define GRAVITY 9.81

if (!hasInterface) exitWith {};

private _door = createSimpleObject ["STB73_DropPod_Door", _this select 0, true];
[{
    params ["_args", "_handle"];
    _args params ["_door", "_started", "_way"];
    _way params ["_from", "_touch", "_rest", "_ahead", "_aim", "_normal", "_along", "_time", "_up"];
    private _now = time - _started;
    // Both doors lie in the same place for a moment: the one from the server can take a little to get here
    if (isNull _door || {_now > _time + 1.5}) exitWith {
        deleteVehicle _door;
        [_handle] call CBA_fnc_removePerFrameHandler;
    };

    private _part = (_now / _time) min 1;
    private _place = _from vectorAdd ((_touch vectorDiff _from) vectorMultiply _part);
    if (_part < 1) then {
        _place set [2, (_from select 2) + _up * _now - GRAVITY * _now * _now / 2];
    } else {
        private _left = (1 - (_now - _time) / SLIDES) max 0;
        _place = _rest vectorAdd ((_touch vectorDiff _rest) vectorMultiply (_left * _left));
    };

    // Turned to the side and tipped, and more and more like the slope of the ground
    private _angle = 90 * _part;
    private _side = _ahead + (_aim - _ahead) * _part;
    private _heading = [sin _side, cos _side, 0];
    private _facing = (_heading vectorMultiply cos _angle) vectorAdd [0, 0, -sin _angle];
    private _top = (_heading vectorMultiply sin _angle) vectorAdd [0, 0, cos _angle];
    _facing = _facing vectorAdd (([0, 0, 1] vectorDiff _normal) vectorMultiply _part);
    _top = _top vectorAdd ((_along vectorDiff [sin _aim, cos _aim, 0]) vectorMultiply _part);
    _door setPosWorld _place;
    _door setVectorDirAndUp [_facing, _top];
}, 0, [_door, time, _this]] call CBA_fnc_addPerFrameHandler;
