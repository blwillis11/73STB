/*
    Lets one pod go: from here on it falls by itself, see fn_fall.sqf and fn_land.sqf.

    0: OBJECT - the pod
    1: OBJECT - who sits in it, or objNull
    2: ARRAY  - where it lands, ASL
    3: ARRAY  - where it starts, ASL. Empty: where it is now
    4: BOOL   - reentry flames on the way down (Default: true)

    Server only.
*/
params ["_pod", "_soldier", "_place", ["_from", []], ["_burns", true]];
if (!isServer || {isNull _pod}) exitWith {};

_pod allowDamage false;
if (_from isNotEqualTo []) then {_pod setPosASL _from};
_pod setVariable ["STB73_DropPod_ground", _place, true];
if (!isNull _soldier) then {["watch", _place, side group _soldier] call STB73_DropPod_fnc_threat};
// Burns from 3000 to 2000 m like OPTRE's HEV pods, and lower on a drop from less than 4000 m
private _height = ((getPosASL _pod) select 2) - (_place select 2);
_pod setVariable ["STB73_DropPod_fire", [[], [3000 min (_height * 0.75), 2000 min (_height * 0.5)]] select _burns, true];
_pod setVariable ["STB73_DropPod_from", _height, true];     // for the screens inside, see fn_liveScreens.sqf
_pod setVariable ["STB73_DropPod_landed", false, true];
_pod setVariable ["STB73_DropPod_reported", false, true];
_pod setVariable ["STB73_DropPod_falling", true, true];
_pod setVariable ["STB73_DropPod_soldier", _soldier];
if (!isNull _soldier) then {[_soldier, false] remoteExecCall ["allowDamage", _soldier]};
[_pod, 2] remoteExecCall ["lock", _pod];
[_pod, _place] remoteExecCall ["STB73_DropPod_fnc_fall", 0];
