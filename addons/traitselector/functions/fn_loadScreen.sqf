// Runs when the dialog opens
params ["_display"];

uiNamespace setVariable ["STB73_TraitSelector_ActiveUI", _display];

// Without this the first card has the focus, and the space bar would pick it
ctrlSetFocus (_display displayCtrl 2200);

[] call STB73_fnc_updateScreen;
[] call STB73_fnc_updateLog;
