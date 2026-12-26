/*
 * Keeps a clear layer for friendlies lined up over TCP's motion tracker.
 * It has to be its own control: of two Draw handlers on one control the older
 * runs last, so TCP's blips would cover the team colours of moving squad members.
 *
 * Arguments: 0: VISR display <DISPLAY>
 * Return: None
 */
disableSerialization;
params ["_display"];

private _group = _display displayCtrl 300;
private _map = _group controlsGroupCtrl 301;
private _layer = _display getVariable ["STB73_tcpHud_tracker", controlNull];
if (isNull _layer) then {
    _layer = _display ctrlCreate ["STB73_tcpHud_RscTracker", -1];
    _layer ctrlAddEventHandler ["Draw", {call STB73_tcpHud_fnc_drawFriendlies}];
    _display setVariable ["STB73_tcpHud_tracker", _layer];

    private _symbolGroup = _display ctrlCreate ["STB73_tcpHud_RscSymbolGroup", -1];
    _symbolGroup ctrlSetPosition ctrlPosition _layer;
    _symbolGroup ctrlCommit 0;
    _layer setVariable ["STB73_tcpHud_symbolGroup", _symbolGroup];
};

// TCP hides its group when the tracker is turned off
private _shown = STB73_tcpHud_trackFriendlies && ctrlShown _group;
_layer ctrlShow _shown;

// Each friendly needs a dark outline and a symbol: [control, scale]
private _symbolGroup = _layer getVariable ["STB73_tcpHud_symbolGroup", controlNull];
_symbolGroup ctrlShow _shown;
private _symbols = _symbolGroup getVariable ["STB73_tcpHud_symbols", []];
while {count _symbols < count STB73_tcpHud_nearby} do {
    _symbols pushBack ([1.2, 1] apply {
        private _picture = _display ctrlCreate ["STB73_tcpHud_RscSymbol", -1, _symbolGroup];
        _picture ctrlSetTextColor [0, 0.08, 0.1, 1];
        _picture ctrlShow false;
        [_picture, _x]
    });
};
_symbolGroup setVariable ["STB73_tcpHud_symbols", _symbols];

// Centre a new layer and follow TCP's range zoom
private _offset = (_layer ctrlMapWorldToScreen [0, 0, 0]) distance2D (_map ctrlMapWorldToScreen [0, 0, 0]);
if (_offset > 0.001 || {abs (ctrlMapScale _layer - ctrlMapScale _map) > 0.00001}) then {
    _layer ctrlMapAnimAdd [0, ctrlMapScale _map, [0, 0, 0]];
    ctrlMapAnimCommit _layer;
};
