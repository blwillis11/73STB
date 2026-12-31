// CBA settings for the TCP HUD / ACE compat

private _squad = ["73rd Aux Mod", "TCP HUD - Squad list"];
private _other = ["73rd Aux Mod", "TCP HUD - Tracker, health and DUI"];

STB73_tcpHud_layoutVersion = 0;
STB73_tcpHud_shownHealth = 1;
STB73_tcpHud_barMovedTime = 0;
STB73_tcpHud_nearby = [];
STB73_tcpHud_nearbyTime = -1;
STB73_tcpHud_duiHidden = false;

// The rows read their layout when built, so have them rebuilt on change
private _fnc_rebuild = {STB73_tcpHud_layoutVersion = STB73_tcpHud_layoutVersion + 1};

["STB73_tcpHud_enabled", "CHECKBOX",
    ["Show squad list", "Lists your squad on the VISR with ACE team colour, role symbol and distance. The symbol changes to a status icon when someone is down."],
    _squad, true, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_showHeartRate", "CHECKBOX",
    ["Show heart rate number", "Adds each member's ACE heart rate next to the distance. The numbers turn yellow when it is abnormal."],
    _squad, false, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_maxMembers", "SLIDER",
    ["Maximum members shown", "Your squad leader and then the rest in group order."],
    _squad, [1, 30, 20, 0], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_columnRows", "SLIDER",
    ["Members per column", "A new column starts after this many members."],
    _squad, [1, 20, 7, 0], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_offsetX", "SLIDER",
    ["Move sideways", "Moves the list from the top left corner, as a share of the screen width. Positive is right."],
    _squad, [-1, 1, 0, 2], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_offsetY", "SLIDER",
    ["Move up or down", "Moves the list from the top left corner, as a share of the screen height. Positive is down."],
    _squad, [-1, 1, 0, 2], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_scale", "SLIDER",
    ["Size", "Size of the list."],
    _squad, [0.5, 2, 1, 2], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_trackFriendlies", "CHECKBOX",
    ["Always track friendlies", "Shows squad members and units on your side on the motion tracker even when they stand still. Squad members use their ACE team colour. They are drawn like TCP's own blips."],
    _other, true, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_trackerRoles", "CHECKBOX",
    ["Role symbols on the tracker", "Shows each friendly's role symbol on the motion tracker in place of TCP's own icon. Needs TCP's Motion Tracker Icons."],
    _other, false, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_syncHealth", "CHECKBOX",
    ["Update health bar after treatment", "Keeps the VISR health bar in step with your ACE pain, not only when you are hit."],
    _other, true, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_hideDui", "CHECKBOX",
    ["Hide DUI Squad Radar", "Hides DUI while the squad list is on the VISR and brings it back when the VISR is off."],
    _other, true, 0] call CBA_fnc_addSetting;
