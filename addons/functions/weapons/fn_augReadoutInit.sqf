// Live data in the AUG A7 sights: rounds left, range to whatever the rifle points at, compass heading and a magazine bar.
// Called from onLoad of STB73_RscDisplayAUGReadout (drawn on the models through a "ui" texture).

params ["_display"];

[
	{
		params ["_args", "_handle"];
		_args params ["_display", "_state", "_next", "_shown"];

		if (isNull _display) exitWith {
			[_handle] call CBA_fnc_removePerFrameHandler;
		};

		// --- From the hip the numbers can't be read, so look for changes less often
		private _aiming = cameraView == "GUNNER";
		if (!_aiming && {diag_tickTime < _next}) exitWith {};

		private _unit = call CBA_fnc_currentUnit;

		// --- The display outlives the model, so only work while an AUG A7 sight is fitted or a launcher with its own sight is selected
		private _launcher = currentMuzzle _unit in ["M301", "SCQS"];
		if (!_launcher && {(((primaryWeaponItems _unit) param [2, ""]) find "STB73_optic_AUGA7") != 0}) exitWith {
			_args set [2, diag_tickTime + 0.5];
		};

		private _weapon = currentWeapon _unit;
		if (_weapon isEqualTo "") exitWith {};

		// --- Rounds in the muzzle that is selected, so the launcher shows its own
		private _ammo = (_unit ammo currentMuzzle _unit) max 0 min 99;
		private _capacity = getNumber (configFile >> "CfgMagazines" >> currentMagazine _unit >> "count") max 1;
		private _segments = ceil (14 * _ammo / _capacity) min 14;

		private _from = [eyePos _unit, AGLToASL positionCameraToWorld [0, 0, 0]] select _launcher;
		private _vector = _unit weaponDirection _weapon;
		private _bearing = (round ((_vector # 0) atan2 (_vector # 1)) + 360) mod 360;

		// --- -1 when there is nothing within 999 m
		private _range = -1;
		if (_aiming) then {
			// The launcher sight is tilted against the barrel by the selected range, so measure along the view instead
			private _aim = [_vector, screenToWorldDirection [0.5, 0.5]] select _launcher;
			private _hit = lineIntersectsSurfaces [_from, _from vectorAdd (_aim vectorMultiply 999), _unit, vehicle _unit, true, 1, "FIRE", "GEOM"];
			if (_hit isNotEqualTo []) then {_range = round (_from vectorDistance (_hit # 0 # 0))};
		};

		// --- Redraw on change, and twice a second so textures that were still loading show up
		private _new = [_ammo, _segments, _range, _bearing];
		private _changed = _state isNotEqualTo _new;
		if (!_changed && {diag_tickTime < _next}) exitWith {};
		_args set [1, _new];
		_args set [2, diag_tickTime + 0.5];

		if (_changed) then {
			// --- One character per control, fixed width and right aligned. Only the ones that differ are set
			private _point = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"] select ((round (_bearing / 45)) mod 8);
			{
				_x params ["_idc", "_text", "_length"];
				_text = _text select [count _text - _length];
				{
					private _key = _idc + _forEachIndex;
					if (_x isNotEqualTo (_shown getOrDefault [_key, ""])) then {
						_shown set [_key, _x];
						private _picture = switch (_x) do {
							case " ": {""};
							case "-": {"dash"};
							default {toLower _x};
						};
						if (_picture isNotEqualTo "") then {
							_picture = format ["\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\hud_%1_ca.paa", _picture];
						};
						(_display displayCtrl _key) ctrlSetText _picture;
					};
				} forEach (_text splitString "");
			} forEach [
				[1201, " " + str _ammo, 2],
				[1203, "  " + ([str _range, "-"] select (_range < 0)), 3],
				[1211, " " + _point, 2],
				[1213, "00" + str _bearing, 3]
			];

			// --- Magazine bar, empties from the top
			if (_segments isNotEqualTo (_state param [1, -1])) then {
				for "_i" from 0 to 13 do {
					(_display displayCtrl (1221 + _i)) ctrlSetTextColor [0.44, 0.77, 0.745, [0.18, 0.9] select (_i >= 14 - _segments)];
				};
			};
		};

		displayUpdate _display;
	},
	0.1,
	[_display, [], 0, createHashMap]
] call CBA_fnc_addPerFrameHandler;
