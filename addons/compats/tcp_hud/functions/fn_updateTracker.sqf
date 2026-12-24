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
};

// TCP hides its group when the tracker is turned off
_layer ctrlShow (STB73_tcpHud_trackFriendlies && ctrlShown _group);

// Centre a new layer and follow TCP's range zoom
private _offset = (_layer ctrlMapWorldToScreen [0, 0, 0]) distance2D (_map ctrlMapWorldToScreen [0, 0, 0]);
if (_offset > 0.001 || {abs (ctrlMapScale _layer - ctrlMapScale _map) > 0.00001}) then {
    _layer ctrlMapAnimAdd [0, ctrlMapScale _map, [0, 0, 0]];
    ctrlMapAnimCommit _layer;
};
