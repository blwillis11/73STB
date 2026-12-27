params ["_switch"];

closeDialog 2;
if (_switch == "Close") exitWith {};

createDialog "STB73_TraitSelector_UI";
