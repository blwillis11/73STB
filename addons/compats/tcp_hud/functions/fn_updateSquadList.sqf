/*
 * Refreshes the squad list on the VISR. The list sits in the top left corner,
 * lined up with TCP's motion tracker below. Each column is as wide as its
 * longest entry, and a new one starts when a column is full.
 *
 * Arguments: 0: VISR display <DISPLAY>
 * Return: None
 */
disableSerialization;
params ["_display"];

private _unit = player;
private _members = [];
if (STB73_tcpHud_enabled && STB73_tcpHud_visible && {!(_unit getVariable ["ACE_isUnconscious", false])}) then {
    // Leader first, then group order
    private _leader = leader _unit;
    _members = units _unit - [_unit];
    if (_leader in _members) then {_members = [_leader] + (_members - [_leader])};
    _members = _members select [0, round STB73_tcpHud_maxMembers];
};

private _layout = [_members, STB73_tcpHud_layoutVersion, STB73_tcpHud_showHeartRate];
private _rows = _display getVariable ["STB73_tcpHud_rows", []];
if (_layout isNotEqualTo (_display getVariable ["STB73_tcpHud_layout", []])) then {
    _rows = [_display, count _members] call STB73_tcpHud_fnc_createRows;
    _display setVariable ["STB73_tcpHud_layout", _layout];
};
if (_members isEqualTo []) exitWith {};

// TCP sizes its VISR against 16:9, so ultrawide screens do not stretch it
private _visrWidth = safeZoneW min (safeZoneH * sqrt (16 / 9));
private _visrHeight = safeZoneH min (safeZoneW / sqrt (16 / 9));
private _fullHeight = 0.0211 * _visrHeight * STB73_tcpHud_scale; // gives TCP's weapon name text size

private _perColumn = round STB73_tcpHud_columnRows;
private _columnWidths = _display getVariable ["STB73_tcpHud_columnWidths", []]; // at full size
private _hudColor = ctrlTextColor ((_display displayCtrl 300) controlsGroupCtrl 304); // as TCP's own text

{
    (_rows select _forEachIndex) params ["_iconControl", "_nameControl", "_detailControl"];
    ([_x, _unit, _hudColor] call STB73_tcpHud_fnc_getMemberInfo) params ["_name", "_teamColor", "_icon", "_iconColor", "_detail", "_detailColor"];

    _iconControl ctrlSetText _icon;
    _iconControl ctrlSetTextColor _iconColor;
    _nameControl ctrlSetFontHeight (_fullHeight * 0.9);
    _nameControl ctrlSetText _name;
    _nameControl ctrlSetTextColor _teamColor;
    _detailControl ctrlSetFontHeight (_fullHeight * 0.9);
    _detailControl ctrlSetText _detail;
    _detailControl ctrlSetTextColor _detailColor;

    // Measured at full size, as text does not shrink evenly. Columns only grow, so they do not wobble as distances change
    private _column = floor (_forEachIndex / _perColumn);
    private _width = _fullHeight * 1.1 + ctrlTextWidth _nameControl + ctrlTextWidth _detailControl;
    _columnWidths set [_column, _width max (_columnWidths param [_column, 0])];
} forEach _members;

private _totalWidth = 0;
{_totalWidth = _totalWidth + _x} forEach _columnWidths;

// Free space around each VISR's upper line: the top of the list and how far right it may reach,
// in pixels of a 1920x1080 VISR
private _spot = switch (uiNamespace getVariable ["TCP_VISR_CLASS", ""]) do {
    case "RscTCPVisrAirAssault": {[40, 580]};
    case "RscTCPVisrECH43": {[205, 740]}; // its line runs through the corner
    case "RscTCPVisrGlasses": {[62, 490]};
    default {[40, 415]};
};
private _fnc_fit = {
    // The line stays centred, so ultrawide screens have more room beside it
    (((_this select 1) - 40) / 1920 * _visrWidth + (safeZoneW - _visrWidth) / 2) / _totalWidth * 0.95 // small text runs slightly wide
};

// Names are never cut: a list that is too wide for its spot gets slightly smaller text, or moves below the line
if (_spot call _fnc_fit < 0.8) then {_spot = [205, 740]};
private _shrink = 0.5 max (_spot call _fnc_fit) min 1;
_display setVariable ["STB73_tcpHud_columnWidths", _columnWidths];

private _height = _fullHeight * _shrink;
private _iconWidth = _height * 0.75; // square on screen
private _x0 = safeZoneX + _visrWidth / 48 + STB73_tcpHud_offsetX * safeZoneW;
private _columnEnd = _x0;
private _top = safeZoneY + (_spot select 0) / 1080 * _visrHeight + STB73_tcpHud_offsetY * safeZoneH;
{
    _x params ["_iconControl", "_nameControl", "_detailControl"];
    private _row = _forEachIndex % _perColumn;
    if (_row == 0 && {_forEachIndex > 0}) then {
        _x0 = _columnEnd max (_x0 + (_columnWidths select (_forEachIndex / _perColumn - 1)) * _shrink);
    };
    private _y0 = _top + _row * _height;

    _nameControl ctrlSetFontHeight (_height * 0.9);
    _detailControl ctrlSetFontHeight (_height * 0.9);
    private _nameWidth = ctrlTextWidth _nameControl;
    private _detailX = _x0 + _iconWidth + _nameWidth - _height * 0.2; // both widths include empty margins

    private _detailWidth = ctrlTextWidth _detailControl;
    _columnEnd = _columnEnd max (_detailX + _detailWidth + _height * 0.3);

    // The base game's role symbols have empty space around them, so draw them larger than the status icons
    private _grow = [0, 0.15] select ("vehicleicons" in ctrlText _iconControl);
    _iconControl ctrlSetPosition [
        _x0 - _iconWidth * _grow, _y0 - _height * _grow,
        _iconWidth * (1 + 2 * _grow), _height * (1 + 2 * _grow)
    ];
    _nameControl ctrlSetPosition [_x0 + _iconWidth, _y0, _nameWidth, _height];
    _detailControl ctrlSetPosition [_detailX, _y0, _detailWidth, _height];
    {_x ctrlCommit 0} forEach _x;
} forEach _rows;
