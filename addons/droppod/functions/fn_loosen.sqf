/*
    Lets a landed pod go from its anchor in the ground while something on it moves, and ties it down again after that. The game moves
    the parts of an attached object only twice a second, so its doors and side pockets would jump instead of swing.
    Meanwhile every machine that owns the pod keeps it in place, or it slides down slopes. Call it before the animation. Server only.

    0: OBJECT - the pod. Nothing happens if it has no anchor, see fn_land.sqf
    1: NUMBER - for how many seconds. More calls make it longer, never shorter
*/
params ["_pod", "_seconds"];
private _anchor = _pod getVariable ["STB73_DropPod_anchor", objNull];
if (!isServer || {isNull _anchor}) exitWith {};

private _until = time + _seconds;
private _before = _pod getVariable ["STB73_DropPod_looseUntil", -1];
_pod setVariable ["STB73_DropPod_looseUntil", _until max _before];
if (_before > time) exitWith {};     // loose already, and it goes on for longer now

detach _pod;
_pod setVariable ["STB73_DropPod_loose", true, true];
[[_pod, getPosASL _anchor, vectorDir _anchor], {
    params ["_pod", "_place", "_direction"];
    [{
        params ["_args", "_handle"];
        _args params ["_pod", "_place", "_direction", "_started"];
        // The word that it is loose can arrive a little after this call
        if (isNull _pod || {time > _started + 1 && {!(_pod getVariable ["STB73_DropPod_loose", false])}} || {time > _started + 30}) exitWith {
            [_handle] call CBA_fnc_removePerFrameHandler;
        };
        if (!local _pod || {!isNull attachedTo _pod}) exitWith {};
        _pod setVelocity [0, 0, 0];
        _pod setPosASL _place;
        if ((vectorUp _pod) select 2 < 0.9999) then {_pod setVectorDirAndUp [_direction, [0, 0, 1]]};
    }, 0, [_pod, _place, _direction, time]] call CBA_fnc_addPerFrameHandler;
}] remoteExec ["call", 0];

[{
    params ["_pod"];
    isNull _pod || {time > _pod getVariable ["STB73_DropPod_looseUntil", 0]}
}, {
    params ["_pod", "_anchor"];
    if (isNull _pod || {isNull _anchor}) exitWith {};
    _pod setVariable ["STB73_DropPod_loose", false, true];
    _pod attachTo [_anchor, [0, 0, 0]];
}, [_pod, _anchor]] call CBA_fnc_waitUntilAndExecute;
