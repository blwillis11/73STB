// Drives the ammo counter screen on the AUG A7 Top Handle rifle: rounds left in the rifle and a compass arrow that points north.
// Called from onLoad of STB73_RscDisplayAUGCounter (drawn on the model through a "ui" texture).

params ["_display"];

uiNamespace setVariable ["STB73_RscDisplayAUGCounter", _display];

[
	{
		params ["_args", "_handle"];
		_args params ["_display", "_state"];

		if (isNull _display) exitWith {
			[_handle] call CBA_fnc_removePerFrameHandler;
		};

		private _unit = call CBA_fnc_currentUnit;

		// --- All rifles in view share this one screen, and only your own rounds are known.
		// --- Without such a rifle the screen on other players' rifles is switched off instead of showing old numbers
		private _weapon = primaryWeapon _unit;
		if ((_weapon find "STB73_arifle_AUGA7_TH") != 0) exitWith {
			if (_state isEqualTo [-1] || {isNull _unit}) exitWith {};
			_args set [1, [-1]];
			{(_display displayCtrl _x) ctrlShow false} forEach [1101, 1102, 1103];
			displayUpdate _display;
		};
		if (_state isEqualTo [-1]) then {
			{(_display displayCtrl _x) ctrlShow true} forEach [1101, 1102, 1103];
		};

		// --- Always the rifle's magazine, also while the launcher is selected
		private _ammo = (_unit ammo _weapon) max 0 min 99;
		private _vector = _unit weaponDirection _weapon;
		private _bearing = round ((_vector # 0) atan2 (_vector # 1));

		// --- Redraw on change, and twice a second so textures that were still loading show up
		if (_state isEqualTo [_ammo, _bearing] && {diag_tickTime < (_args # 2)}) exitWith {};
		_args set [1, [_ammo, _bearing]];
		_args set [2, diag_tickTime + 0.5];

		private _digit = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\counter_%1_ca.paa";
		(_display displayCtrl 1101) ctrlSetText format [_digit, floor (_ammo / 10)];
		(_display displayCtrl 1102) ctrlSetText format [_digit, _ammo mod 10];
		(_display displayCtrl 1103) ctrlSetAngle [-_bearing, 0.5, 0.5];

		displayUpdate _display;
	},
	0.05,
	[_display, [], 0]
] call CBA_fnc_addPerFrameHandler;
