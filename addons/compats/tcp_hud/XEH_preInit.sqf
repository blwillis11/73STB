// CBA settings for the TCP HUD / ACE squad panel

private _category = ["73rd Aux Mod", "TCP HUD - Squad (ACE)"];

// Layout is only read when the rows are built, so rebuild them on change
private _fnc_rebuild = {
    if (hasInterface) then {"STB73_tcpHud" cutText ["", "PLAIN"]};
};

["STB73_tcpHud_enabled", "CHECKBOX",
    ["Show squad panel", "Lists your squad with ACE team colour, heart rate, consciousness and distance."],
    _category, true, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_requireVisr", "CHECKBOX",
    ["Only with a VISR helmet", "Show the panel only while wearing a helmet or mask that has the TCP VISR."],
    _category, true, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_showHeartRate", "CHECKBOX",
    ["Show heart rate", "Show each member's ACE heart rate. Consciousness is always shown."],
    _category, true, 0] call CBA_fnc_addSetting;

["STB73_tcpHud_maxRows", "SLIDER",
    ["Maximum members shown", "Your squad leader and then the rest in group order."],
    _category, [1, 20, 12, 0], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_posX", "SLIDER",
    ["Position X", "0 is the left edge of the screen, 1 the right edge."],
    _category, [0, 1, 0.01, 2], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_posY", "SLIDER",
    ["Position Y", "0 is the top edge of the screen, 1 the bottom edge."],
    _category, [0, 1, 0.3, 2], 0, _fnc_rebuild] call CBA_fnc_addSetting;

["STB73_tcpHud_scale", "SLIDER",
    ["Size", "Size of the panel."],
    _category, [0.5, 2, 1, 2], 0, _fnc_rebuild] call CBA_fnc_addSetting;
