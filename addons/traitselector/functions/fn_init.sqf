if (hasInterface) then {
	["STB73_traitSelector_logChanged", {
		params ["_logs"];
		STB73_TraitSelector_Logs = _logs;
		[] call STB73_fnc_updateLog;
	}] call CBA_fnc_addEventHandler;
};

if (isServer) then {
	STB73_TraitSelector_Logs = [];
	publicVariable "STB73_TraitSelector_Logs";

	["STB73_traitSelector_log", {
		params ["_name", "_trait"];
		STB73_TraitSelector_Logs pushBack [_name, _trait, serverTime];

		// The variable is for players who join later, the event updates everyone who is here now
		publicVariable "STB73_TraitSelector_Logs";
		["STB73_traitSelector_logChanged", [STB73_TraitSelector_Logs]] call CBA_fnc_globalEvent;
	}] call CBA_fnc_addEventHandler;
};
