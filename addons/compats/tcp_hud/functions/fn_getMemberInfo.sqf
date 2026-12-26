/*
 * Reads everything the squad list shows about one squad member.
 *
 * Arguments: 0: Squad member <OBJECT>, 1: Viewing unit <OBJECT>, 2: HUD text colour <ARRAY>
 * Return: [name, team colour, icon, icon colour, detail text, detail colour] <ARRAY>
 */
params ["_member", "_viewer", "_hudColor"];

private _teamColor = [_member] call STB73_tcpHud_fnc_getTeamColor;
private _heartRate = round (_member getVariable ["ace_medical_heartRate", 80]);

// The HUD only knows that the heart has stopped, so the dead look the same as cardiac arrest
private _noPulse = !alive _member || {_member getVariable ["ace_medical_inCardiacArrest", false]};
if (_noPulse) then {_heartRate = 0};

// The role symbol gives way to a status icon when someone is down
private _statusIcon = "\z\73STB\addons\compats\tcp_hud\data\status_%1_ca.paa";
(switch (true) do {
    case (_noPulse): {[format [_statusIcon, "arrest"], [1, 0.15, 0.15, 1]]};
    case (_member getVariable ["ACE_isUnconscious", false]
        || {lifeState _member == "INCAPACITATED"}): {[format [_statusIcon, "unconscious"], [1, 0.5, 0, 1]]};
    default {[[_member] call STB73_tcpHud_fnc_getRoleIcon, _teamColor]};
}) params ["_icon", "_iconColor"];

private _distance = _viewer distance _member;
private _detail = if (_distance < 1000) then {
    format ["%1m", round _distance]
} else {
    format ["%1km", (_distance / 1000) toFixed 1]
};
if (STB73_tcpHud_showHeartRate) then {
    _detail = format ["%1  %2", _heartRate, _detail];
};

[
    [_member] call ace_common_fnc_getName,
    _teamColor,
    _icon,
    _iconColor,
    _detail,
    // Yellow for an abnormal heart rate. The symbol keeps the team colour, as there is a yellow team
    [_hudColor, [1, 0.9, 0.2, 1]] select (!_noPulse && {_heartRate < 50 || _heartRate > 120})
]
