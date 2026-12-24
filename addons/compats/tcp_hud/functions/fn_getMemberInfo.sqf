/*
 * Reads everything the panel shows about one squad member.
 *
 * Arguments: 0: Squad member <OBJECT>, 1: Viewing unit <OBJECT>
 * Return: [name, team colour, status text, status colour, distance text] <ARRAY>
 */
params ["_member", "_viewer"];

// Same colours, and the same fallback to MAIN, as ACE's own name tags
private _team = [assignedTeam _member] param [0, "MAIN"];
private _teamColor = switch (_team) do {
    case "RED": {missionNamespace getVariable ["ace_nametags_nametagColorRed", [1, 0.67, 0.67, 1]]};
    case "GREEN": {missionNamespace getVariable ["ace_nametags_nametagColorGreen", [0.67, 1, 0.67, 1]]};
    case "BLUE": {missionNamespace getVariable ["ace_nametags_nametagColorBlue", [0.67, 0.67, 1, 1]]};
    case "YELLOW": {missionNamespace getVariable ["ace_nametags_nametagColorYellow", [1, 1, 0.67, 1]]};
    default {missionNamespace getVariable ["ace_nametags_nametagColorMain", [1, 1, 1, 1]]};
};

private _heartRate = round (_member getVariable ["ace_medical_heartRate", 80]);
private _bpm = ["", format [" %1", _heartRate]] select STB73_tcpHud_showHeartRate;

private _status = "";
private _statusColor = [1, 1, 1, 1];
switch (true) do {
    case (!alive _member): {
        _status = "KIA";
        _statusColor = [0.6, 0.6, 0.6, 1];
    };
    case (_member getVariable ["ace_medical_inCardiacArrest", false]): {
        _status = "ARREST";
        _statusColor = [1, 0.15, 0.15, 1];
    };
    case (_member getVariable ["ACE_isUnconscious", false] || {lifeState _member == "INCAPACITATED"}): {
        _status = "UNCON" + _bpm;
        _statusColor = [1, 0.5, 0, 1];
    };
    default {
        _status = ["OK", "HR" + _bpm] select STB73_tcpHud_showHeartRate;
        if (STB73_tcpHud_showHeartRate && {_heartRate < 50 || _heartRate > 120}) then {
            _statusColor = [1, 0.9, 0.2, 1];
        };
    };
};

private _distance = _viewer distance _member;
private _distanceText = if (_distance < 1000) then {
    format ["%1 m", round _distance]
} else {
    format ["%1 km", (_distance / 1000) toFixed 1]
};

[[_member] call ace_common_fnc_getName, _teamColor, _status, _statusColor, _distanceText]
