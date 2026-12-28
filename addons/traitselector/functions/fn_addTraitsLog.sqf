params ["_name", "_trait"];

// The server keeps the log, so two players choosing at once can't overwrite each other
["STB73_traitSelector_log", [_name, _trait]] call CBA_fnc_serverEvent;
