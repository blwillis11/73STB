/*
 * Same colours, and the same fallback to MAIN, as ACE's own name tags.
 *
 * Arguments: 0: Unit <OBJECT>
 * Return: Colour <ARRAY>
 */
params ["_unit"];

switch ([assignedTeam _unit] param [0, "MAIN"]) do {
    case "RED": {missionNamespace getVariable ["ace_nametags_nametagColorRed", [1, 0.67, 0.67, 1]]};
    case "GREEN": {missionNamespace getVariable ["ace_nametags_nametagColorGreen", [0.67, 1, 0.67, 1]]};
    case "BLUE": {missionNamespace getVariable ["ace_nametags_nametagColorBlue", [0.67, 0.67, 1, 1]]};
    case "YELLOW": {missionNamespace getVariable ["ace_nametags_nametagColorYellow", [1, 1, 0.67, 1]]};
    default {missionNamespace getVariable ["ace_nametags_nametagColorMain", [1, 1, 1, 1]]};
}
