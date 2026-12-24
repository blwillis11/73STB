// Changes an optic to another item when its optics mode changes, e.g. swings the magnifier aside for the red dot.
// Attachments can't be animated, so the swing is a row of items (<steps>1, <steps>2, ...) shown one after another.
//
//   class <optic> { class STB73_modeItems { <optics mode> = "<optic to use in that mode>"; steps = "<class name without number>"; firstStep = 1; lastStep = 9; }; };
//   class <step> { STB73_restItem = "<optic to use if the swing was cut short>"; };

#define SWING_TIME 0.45

if !(hasInterface) exitWith {};

// --- CBA moves the handler along on respawn and when the player takes over another unit
["STB73_opticModeItem", "OpticsModeChanged", {
	params ["_unit", "_optic", "_mode"];
	if !(_optic isEqualType "" && {_mode isEqualType ""}) exitWith {};

	// --- Every step of the swing triggers this EH again
	if (diag_tickTime < (_unit getVariable ["STB73_opticSwinging", 0])) exitWith {};

	private _config = configFile >> "CfgWeapons" >> _optic >> "STB73_modeItems";
	private _new = getText (_config >> _mode);
	if (_new isEqualTo "") exitWith {};

	private _first = getNumber (_config >> "firstStep");
	private _last = getNumber (_config >> "lastStep");
	private _items = [_optic];
	if (_first > 0) then {
		private _steps = getText (_config >> "steps");
		for "_i" from _first to _last step ([1, -1] select (_last < _first)) do {
			_items pushBack (_steps + str _i);
		};
	};
	_items pushBack _new;

	// --- A time and not true/false: variables are kept on respawn, dying halfway must not block the next swing
	_unit setVariable ["STB73_opticSwinging", diag_tickTime + SWING_TIME + 1];

	// --- Runs from the next frame, the engine is still busy with the old optic here
	[{
		params ["_args", "_handle"];
		_args params ["_unit", "_items", "_mode", "_start", "_shown"];

		// --- Stop if the optic was changed or the weapon is gone. weaponTypeLoadout tidies up a sight left halfway
		if (!alive _unit || {!local _unit} || {!((_items # _shown) in primaryWeaponItems _unit)}) exitWith {
			[_handle] call CBA_fnc_removePerFrameHandler;
			_unit setVariable ["STB73_opticSwinging", nil];
		};

		// --- Slow start and end. Steps are skipped when the frame rate is low, so it always takes the same time
		private _time = ((diag_tickTime - _start) / SWING_TIME) min 1;
		private _end = count _items - 1;
		private _step = round (_end * _time * _time * (3 - 2 * _time)) max 1;
		if (_step <= _shown) exitWith {};
		_args set [4, _step];

		// --- Same slot and same kind of sight, weaponTypeChange has nothing to do
		_unit setVariable ["STB73_weaponTypeChanging", true];
		_unit addWeaponItem [primaryWeapon _unit, _items # _step, true];
		_unit setVariable ["STB73_weaponTypeChanging", nil];

		if (_step < _end) exitWith {};
		[_handle] call CBA_fnc_removePerFrameHandler;

		[{
			params ["_unit", "_mode"];
			if (_unit getOpticsMode 0 != _mode) then {
				_unit setOpticsMode _mode;
			};
			_unit setVariable ["STB73_opticSwinging", nil];
		}, [_unit, _mode]] call CBA_fnc_execNextFrame;
	}, 0, [_unit, _items, _mode, diag_tickTime, 0]] call CBA_fnc_addPerFrameHandler;
}] call CBA_fnc_addBISPlayerEventHandler;
