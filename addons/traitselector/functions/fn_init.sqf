if (isServer) then {
	STB73_TraitSelector_Logs = [];
	publicVariable "STB73_TraitSelector_Logs";

	["STB73_traitSelector_log", {
		params ["_name", "_trait"];
		STB73_TraitSelector_Logs pushBack [_name, _trait, serverTime];
		publicVariable "STB73_TraitSelector_Logs";

		// The event handler below doesn't run on the machine that sends the variable
		if (hasInterface) then {call STB73_fnc_updateLog};
	}] call CBA_fnc_addEventHandler;
};

if (hasInterface) then {
	"STB73_TraitSelector_Logs" addPublicVariableEventHandler {call STB73_fnc_updateLog};
};
