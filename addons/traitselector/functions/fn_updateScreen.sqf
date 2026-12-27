// Marks the card the player has now. An optional text is shown at the bottom right and fades out
params [["_feedback", ""]];

private _display = uiNamespace getVariable ["STB73_TraitSelector_ActiveUI", displayNull];
if (isNull _display) exitWith {};

(call STB73_fnc_getTrait) params ["_current", "_text"];

{
	_x params ["_idc", "_trait"];
	private _card = _display displayCtrl _idc;
	private _active = _trait == _current;

	(_card controlsGroupCtrl 10) ctrlSetBackgroundColor ([[0.165,0.188,0.22,1], [0.831,0.686,0.216,1]] select _active);
	(_card controlsGroupCtrl 11) ctrlSetBackgroundColor ([[0.047,0.071,0.102,1], [0.137,0.141,0.114,1]] select _active);
	(_card controlsGroupCtrl 12) ctrlSetTextColor ([[0.91,0.925,0.945,1], [0.831,0.686,0.216,1]] select _active);
	(_card controlsGroupCtrl 13) ctrlSetText (["", "CURRENT"] select _active);
} forEach [[2210, "CLS"], [2211, "Doctor"], [2212, "Engineer"], [2213, "None"]];

(_display displayCtrl 2300) ctrlSetText toUpper _text;

private _ctrlFeedback = _display displayCtrl 2301;
_ctrlFeedback ctrlSetText _feedback;
_ctrlFeedback ctrlSetFade 0;
_ctrlFeedback ctrlCommit 0;
_ctrlFeedback ctrlSetFade 1;
_ctrlFeedback ctrlCommit 8;
