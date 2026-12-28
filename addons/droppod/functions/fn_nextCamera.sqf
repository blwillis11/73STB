/*
    Changes the picture on the right screen in the door: the team leader (0) or one of the four outside cameras (1 to 4).
    The outside cameras are the RenderTargets in CfgVehicles.hpp, the leader's comes from fn_leaderCamera.sqf.

    0: OBJECT - the pod
    1: NUMBER - which picture (Default: the next one)

    Only changes what this player sees.
*/
params ["_pod", ["_view", -1]];

if (_view < 0) then {
    _view = ((_pod getVariable ["STB73_DropPod_view", 1]) + 1) mod 5;
};
// No picture of the leader for the leader, or when the leader is dead or not in a pod
if (_view == 0 && {!(_pod getVariable ["STB73_DropPod_leaderLive", false])}) then {
    _view = 1;
};

_pod setVariable ["STB73_DropPod_view", _view];
private _target = ["stb73_droppod_leader", format ["stb73_droppod_out%1", _view]] select (_view > 0);
_pod setObjectTexture [2, format ["#(argb,1024,512,1)r2t(%1,1.78)", _target]];
_pod setObjectTexture [6, [[leader group player, objNull] select (_view > 0)] call STB73_DropPod_fnc_nameTag];
