// Fills the log in the open dialog, newest first
private _display = uiNamespace getVariable ["STB73_TraitSelector_ActiveUI", displayNull];
if (isNull _display) exitWith {};

private _list = _display displayCtrl 1500;
lbClear _list;

private _logs = +(missionNamespace getVariable ["STB73_TraitSelector_Logs", []]);
reverse _logs;

if (_logs isEqualTo []) exitWith {
	_list lbAdd "No changes yet";
};

{
	_x params ["_name", "_trait", "_time"];
	private _age = (serverTime - _time) max 0;

	private _ageText = switch (true) do
	{
		case (_age < 60): {"now"};
		case (_age < 3600): {format ["%1 min", floor (_age / 60)]};
		default {format ["%1 h", floor (_age / 3600)]};
	};
	private _shortName = [_name, (_name select [0, 17]) + "..."] select (count _name > 20);

	private _index = _list lbAdd _shortName;
	_list lbSetTextRight [_index, format ["%1  %2", [_trait, "Removed"] select (_trait == "None"), _ageText]];
	_list lbSetTooltip [_index, format ["%1, %2 ago", _name, [_age, "HH:MM:SS"] call BIS_fnc_secondsToString]];
} forEach _logs;
