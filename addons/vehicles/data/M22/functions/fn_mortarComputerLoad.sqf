/*
 * Restyles the base game artillery computer while the player is in the M22 Hooligan.
 * Every engine control keeps its idc, position and job. Only colours change and decoration is added.
 *
 * Arguments:
 * 0: Artillery computer display <DISPLAY>
 */
params ["_display"];

private _mortar = vehicle (missionNamespace getVariable ["ACE_player", player]);
if !(_mortar isKindOf "STB73_M22_Hooligan") exitWith {};

private _colorPanel = [0.012, 0.045, 0.07, 1];
private _colorInset = [0.03, 0.12, 0.17, 0.9];
private _colorLine = [0.25, 0.72, 0.95, 0.85];
private _colorDim = [0.25, 0.72, 0.95, 0.3];
private _colorLabel = [0.42, 0.7, 0.82, 1];
private _colorValue = [0.82, 0.96, 1, 1];
private _colorAmber = [1, 0.6, 0.12, 1];

private _unit = (((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25;
private _panelW = 0.3;
private _panelX = safeZoneX + safeZoneW - _panelW;
private _innerX = _panelX + 0.015;
private _innerW = 0.27;
private _px = 1.5 * pixelW;
private _py = 1.5 * pixelH;

// Row number to screen height, matching the base layout
private _fnc_row = { safeZoneY + _unit * _this };

// Recolour the engine's own controls
{
    private _ctrl = _x;
    switch (ctrlClassName _ctrl) do {
        case "Mainback": { _ctrl ctrlSetTextColor _colorPanel; };
        case "IntelBack": { _ctrl ctrlSetTextColor _colorInset; _ctrl ctrlSetBackgroundColor _colorInset; };
        case "CA_Warning": { _ctrl ctrlSetTextColor _colorAmber; };
        case "CA_ButtonFire": {
            _ctrl ctrlSetBackgroundColor [0.75, 0.3, 0.03, 1];
            _ctrl ctrlSetTextColor [1, 0.95, 0.85, 1];
        };
        case "CA_ButtonContinue": {
            _ctrl ctrlSetBackgroundColor _colorInset;
            _ctrl ctrlSetTextColor _colorValue;
        };
        case "ArtilleryMode";
        case "ArtilleryType": {
            _ctrl ctrlSetBackgroundColor _colorInset;
            _ctrl ctrlSetTextColor _colorValue;
        };
        case "ArtilleryName": { _ctrl ctrlSetTextColor _colorValue; };
        default {
            if (ctrlIDC _ctrl >= 504 && {ctrlIDC _ctrl <= 515}) then {
                _ctrl ctrlSetTextColor _colorValue;
            } else {
                if ((ctrlClassName _ctrl) select [0, 9] == "Artillery") then { _ctrl ctrlSetTextColor _colorLabel; };
            };
        };
    };
} forEach allControls _display;

private _fnc_box = {
    params ["_x0", "_y0", "_w", "_h", "_color"];
    private _ctrl = _display ctrlCreate ["RscText", -1];
    _ctrl ctrlSetPosition [_x0, _y0, _w, _h];
    _ctrl ctrlSetBackgroundColor _color;
    _ctrl ctrlEnable false;
    _ctrl ctrlCommit 0;
    _ctrl
};
private _fnc_text = {
    params ["_x0", "_y0", "_w", "_size", "_text", "_color"];
    private _ctrl = _display ctrlCreate ["RscStructuredText", -1];
    _ctrl ctrlSetPosition [_x0, _y0, _w, _unit * _size * 1.4];
    _ctrl ctrlSetStructuredText parseText format ["<t shadow='0' size='%1' color='%2'>%3</t>", _size, _color call BIS_fnc_colorRGBAtoHTML, _text];
    _ctrl ctrlEnable false;
    _ctrl ctrlCommit 0;
    _ctrl
};

// Panel edge: bright line, amber tab
[_panelX, safeZoneY, 2 * _px, safeZoneH, _colorLine] call _fnc_box;
[_panelX - 3 * _px, 4 call _fnc_row, 5 * _px, 2 * _unit, _colorAmber] call _fnc_box;

// Section rules
{ [_innerX, _x call _fnc_row, _innerW, _py, _colorDim] call _fnc_box; } forEach [3.5, 11.6, 18.5];
{ [_innerX, _x call _fnc_row, 0.03, 2 * _py, _colorLine] call _fnc_box; } forEach [3.5, 11.6, 18.5];
[_innerX, 0.4 call _fnc_row, _innerW, 0.7, "UNSC // M22 HOOLIGAN", _colorLabel] call _fnc_text;

// Corner brackets over the map. They are disabled, so clicks reach the map.
private _mapX = safeZoneX;
private _mapW = safeZoneW - _panelW;
private _gap = 0.02;
private _len = 0.09;
{
    _x params ["_right", "_bottom"];
    private _cx = [_mapX + _gap, _mapX + _mapW - _gap] select _right;
    private _cy = [safeZoneY + _gap, safeZoneY + safeZoneH - _gap] select _bottom;
    [[_cx, _cx - _len] select _right, _cy, _len, 2 * _py, _colorLine] call _fnc_box;
    [_cx, [_cy, _cy - _len] select _bottom, 2 * _px, _len, _colorLine] call _fnc_box;
} forEach [[false, false], [true, false], [false, true], [true, true]];

// Drum readout: under the figures, or over the map when a very large interface leaves no room
private _drumX = _innerX;
private _drumY = 23.6 call _fnc_row;
if (_drumY + 3.6 * _unit > safeZoneY + safeZoneH - 0.0523) then {
    _drumX = _panelX - _innerW - 0.05;
    _drumY = safeZoneY + safeZoneH - 0.05 - 3.6 * _unit;
    [_drumX - 0.01, _drumY, _innerW + 0.02, 3.6 * _unit, _colorPanel] call _fnc_box;
};
[_drumX, _drumY, _innerW, _py, _colorDim] call _fnc_box;
[_drumX, _drumY, 0.03, 2 * _py, _colorLine] call _fnc_box;
[_drumX, _drumY + 0.2 * _unit, _innerW, 0.7, "DRUM STATUS", _colorLabel] call _fnc_text;

// Five chamber lamps for the drum
private _lamps = [];
private _lampGap = 0.008;
private _lampW = (_innerW - 4 * _lampGap) / 5;
for "_i" from 0 to 4 do {
    _lamps pushBack ([_drumX + _i * (_lampW + _lampGap), _drumY + 1.4 * _unit, _lampW, 0.8 * _unit, _colorInset] call _fnc_box);
};
private _drumText = [_drumX, _drumY + 2.4 * _unit, _innerW, 0.9, "", _colorValue] call _fnc_text;

_display setVariable ["STB73_lamps", _lamps];
_display setVariable ["STB73_drumText", _drumText];
_display setVariable ["STB73_mortar", _mortar];
_display setVariable ["STB73_drumState", []];

(_display displayCtrl 500) ctrlAddEventHandler ["Draw", { _this call STB73_fnc_mortarComputerDraw }];

// Sounds. The engine keeps handling every control, these only listen.
playSound "STB73_m22_computer_ready";
{ (_display displayCtrl _x) ctrlAddEventHandler ["LBSelChanged", { playSound "STB73_m22_computer_key"; }]; } forEach [510, 511];
(_display displayCtrl 501) ctrlAddEventHandler ["ButtonClick", { playSound "STB73_m22_computer_enter"; }];
(_display displayCtrl 500) ctrlAddEventHandler ["MouseButtonClick", {
    params ["_map", "_button"];
    if (_button != 0) exitWith {};
    // Give the engine a moment to work out the target, then say if it can be fired on
    [{
        params ["_display"];
        if (isNull _display) exitWith {};
        playSound (["STB73_m22_computer_error", "STB73_m22_computer_key"] select ctrlEnabled (_display displayCtrl 501));
    }, [ctrlParent _map], 0.1] call CBA_fnc_waitAndExecute;
}];
