/*
 * Builds the row controls and stores them on the display.
 *
 * Arguments: 0: Squad panel display <DISPLAY>
 * Return: Rows, each [background, colour bar, name, status, distance] <ARRAY>
 */
disableSerialization;
params ["_display"];

private _height = 0.022 * safezoneH * STB73_tcpHud_scale;
private _width = 0.17 * safezoneW * STB73_tcpHud_scale;
private _panelX = safezoneX + STB73_tcpHud_posX * safezoneW;
private _y = safezoneY + STB73_tcpHud_posY * safezoneH;

private _rows = [];
for "_i" from 0 to (round STB73_tcpHud_maxRows - 1) do {
    private _rowY = _y + _i * _height * 1.1;
    // Class, x offset and width, as fractions of the panel width
    private _controls = [
        ["STB73_tcpHud_RscText", 0, 1],
        ["STB73_tcpHud_RscText", 0, 0.02],
        ["STB73_tcpHud_RscText", 0.02, 0.48],
        ["STB73_tcpHud_RscTextRight", 0.48, 0.28],
        ["STB73_tcpHud_RscTextRight", 0.76, 0.24]
    ] apply {
        _x params ["_class", "_offset", "_fraction"];
        private _control = _display ctrlCreate [_class, -1];
        _control ctrlSetPosition [_panelX + _offset * _width, _rowY, _fraction * _width, _height];
        _control ctrlSetFontHeight (_height * 0.9);
        _control ctrlShow false;
        _control ctrlCommit 0;
        _control
    };
    (_controls select 0) ctrlSetBackgroundColor [0, 0, 0, 0.35];
    _rows pushBack _controls;
};

_display setVariable ["STB73_tcpHud_rows", _rows];
_rows
