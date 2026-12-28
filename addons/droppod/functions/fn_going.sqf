/*
    The pods of a console that would drop right now: those with someone in them, without the ones and the bays the players left out
    in the menu, and the empty ones they picked.

    0: OBJECT - the console that keeps everything, see fn_console.sqf

    Returns an array of pods.
*/
params ["_console"];
(_console getVariable ["STB73_DropPod_choice", [[], [], []]]) params ["_extra", "_skipped", ["_staying", []]];
(_console getVariable ["STB73_DropPod_pods", []]) select {
    !isNull _x
    && {!(_x getVariable ["STB73_DropPod_falling", false])}
    && {!((_x getVariable ["STB73_DropPod_bay", ""]) in _staying)}
    && {if (alive gunner _x) then {!(_x in _skipped)} else {_x in _extra}}
}
