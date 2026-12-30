// 73STB in-game checks, one case per ["name", {code}]. How to run them: tools/README.md.
// [true or false, "what is wrong"] call TK_check notes a problem, ["what", number] call TK_data sends a measurement.
waitUntil {!isNull player && {time > 0}};
player allowDamage false;

// Our own classes of one kind that players can get
STBT_classes = {
	params ["_root", ["_extra", "true"]];
	(format ["((toLower configName _x) select [0, 6] == 'stb73_' || {(toLower configName _x) select [0, 7] == '73_cop_'}) && {getNumber (_x >> 'scope') == 2} && {%1}", _extra]) configClasses (configFile >> _root)
};
// Fails with the first few of a list, so that the line stays short enough for Arma's log. All of them are in the log too
STBT_none = {
	params ["_list", "_what"];
	private _some = (_list select [0, 8]) joinString ", ";
	{diag_log text format ["%1: %2", _what, _x]} forEach _list;
	[_list isEqualTo [], format ["%1 %2: %3", count _list, _what, _some]] call TK_check;
};
// Whether a file of the config is there. Colors made by the engine, "#(...)", empty ones and "-", which means no model, are fine
STBT_isThere = {
	params ["_path", "_ending"];
	if (_path in ["", "-"] || {(_path select [0, 1]) isEqualTo "#"}) exitWith {true};
	// Arma adds a missing ending by itself
	fileExists _path || {fileExists (_path + _ending)}
};
STBT_naked = {
	removeAllWeapons player; removeAllItems player; removeAllAssignedItems player; removeUniform player;
	removeVest player; removeBackpack player; removeHeadgear player; removeGoggles player;
};

[
	["all addons load", {
		private _want = ["STB73_Main", "STB73_armor", "STB73_Dress", "STB73_Weapons", "STB73_Objects", "STB73_Units", "STB73_Vehicles",
			"STB73_Functions", "STB73_TraitSelector", "STB73_Medical", "STB73_MainMenu", "73_COP"];
		// This one only loads next to Chemical Warfare PLUS
		if (isClass (configFile >> "CfgPatches" >> "CBRN_gear")) then {_want pushBack "STB73_compats_cwp"};
		[_want select {!isClass (configFile >> "CfgPatches" >> _x)}, "addons did not load"] call STBT_none;
	}],

	["all functions compile", {
		private _bad = [];
		private _count = 0;
		{
			private _tagClass = _x;
			private _tag = getText (_tagClass >> "tag");
			if (_tag isEqualTo "") then {_tag = configName _tagClass};
			{
				private _folder = _x;
				{
					private _file = [getText (_x >> "file"), getText (_folder >> "file")] select (getText (_x >> "file") isEqualTo "");
					if ("73stb" in toLower _file) then {
						_count = _count + 1;
						private _name = format ["%1_fnc_%2", _tag, configName _x];
						if (isNil _name) then {_bad pushBack _name};
						// Arma gives a function a name even when its script is missing. Without a file of its own it's fn_<name> in the folder
						private _ending = [getText (_x >> "ext"), ".sqf"] select (getText (_x >> "ext") isEqualTo "");
						private _script = [getText (_x >> "file"), format ["%1\fn_%2%3", _file, configName _x, _ending]] select (getText (_x >> "file") isEqualTo "");
						if !(fileExists _script) then {_bad pushBack format ["%1 (no %2)", _name, _script]};
					};
				} forEach ("true" configClasses _folder);
			} forEach ("true" configClasses _tagClass);
		} forEach ("true" configClasses (configFile >> "CfgFunctions"));
		["functions", _count] call TK_data;
		[_count > 0, "found no functions of ours"] call TK_check;
		[_bad, "functions are missing"] call STBT_none;
	}],

	["models, pictures and textures are there", {
		private _bad = [];
		private _count = 0;
		{
			{
				_count = _count + 1;
				private _class = _x;
				private _files = [[getText (_class >> "model"), ".p3d"], [getText (_class >> "ItemInfo" >> "uniformModel"), ".p3d"]];
				{_files pushBack [_x, ".paa"]} forEach ((getArray (_class >> "hiddenSelectionsTextures")) select {_x isEqualType ""});
				{
					if !(_x call STBT_isThere) then {_bad pushBackUnique format ["%1 in %2", _x select 0, configName _class]};
				} forEach _files;
			} forEach (_x call STBT_classes);
		} forEach [["CfgWeapons"], ["CfgVehicles"], ["CfgGlasses"], ["CfgMagazines"]];
		["classes", _count] call TK_data;
		[_count > 0, "found no classes of ours"] call TK_check;
		[_bad, "files are missing"] call STBT_none;
	}],

	["classes build on something", {
		// Without the mod a class builds on, Arma makes it from nothing: no error, but nothing to place or carry either
		private _bad = ((["CfgVehicles"] call STBT_classes) select {!((configName _x) isKindOf "All")})
			+ ((["CfgWeapons"] call STBT_classes) select {!isNumber (_x >> "type")})
			+ ((["CfgMagazines"] call STBT_classes) select {!isNumber (_x >> "mass") && {!isText (_x >> "ammo")}});
		[_bad apply {format ["%1 on %2", configName _x, configName inheritsFrom _x]}, "miss the class they build on"] call STBT_none;
	}],

	["units carry only things that exist", {
		private _bad = [];
		private _units = ["CfgVehicles", "getNumber (_x >> 'isMan') == 1 || {(configName _x) isKindOf 'CAManBase'}"] call STBT_classes;
		{
			private _unit = _x;
			{
				_x params ["_entry", "_roots"];
				{
					private _thing = _x;
					if ((_roots findIf {isClass (configFile >> _x >> _thing)}) < 0) then {_bad pushBackUnique format ["%1 of %2", _thing, configName _unit]};
				} forEach (getArray (_unit >> _entry));
			} forEach [["weapons", ["CfgWeapons"]], ["magazines", ["CfgMagazines"]], ["items", ["CfgWeapons", "CfgMagazines"]],
				["linkedItems", ["CfgWeapons", "CfgGlasses"]]];
			{
				_x params ["_entry", "_root"];
				private _thing = getText (_unit >> _entry);
				if (_thing isNotEqualTo "" && {!isClass (configFile >> _root >> _thing)}) then {_bad pushBackUnique format ["%1 of %2", _thing, configName _unit]};
			} forEach [["uniformClass", "CfgWeapons"], ["backpack", "CfgVehicles"]];
		} forEach _units;
		["units", count _units] call TK_data;
		[_units isNotEqualTo [], "found no units of ours"] call TK_check;
		[_bad, "things do not exist"] call STBT_none;
	}],

	["gear can be worn", {
		private _bad = [];
		private _seen = createHashMap;
		{
			private _model = toLower getText (_x >> "ItemInfo" >> "uniformModel");
			private _type = getNumber (_x >> "ItemInfo" >> "type");
			private _key = [_type, _model, getText (_x >> "ItemInfo" >> "uniformClass")];
			if (_type in [605, 701, 801] && {!(_key in _seen)}) then {       // helmet, vest, uniform: one of each model
				_seen set [_key, true];
				private _name = configName _x;
				call STBT_naked;
				private _worn = switch (_type) do {
					case 605: {player addHeadgear _name; headgear player};
					case 701: {player addVest _name; vest player};
					default {player forceAddUniform _name; uniform player};
				};
				if (_worn isNotEqualTo _name) then {_bad pushBack _name};
				uiSleep 0.02;
			};
		} forEach (["CfgWeapons"] call STBT_classes);
		call STBT_naked;
		["shapes tried", count _seen] call TK_data;
		[count _seen > 0, "found no gear of ours"] call TK_check;
		[_bad, "can not be worn"] call STBT_none;
	}],

	["vehicles stand undamaged", {
		private _bad = [];
		private _kinds = ["CfgVehicles", "(configName _x) isKindOf 'LandVehicle' || {(configName _x) isKindOf 'Air'} || {(configName _x) isKindOf 'Ship'}"] call STBT_classes;
		{
			private _name = configName _x;
			private _vehicle = createVehicle [_name, [3000, 3000, 0], [], 0, "NONE"];
			uiSleep 1.5;
			// no model: it builds on a class of a mod that isn't loaded
			if (isNull _vehicle || {!alive _vehicle} || {((getModelInfo _vehicle) select 0) isEqualTo ""}) then {_bad pushBack _name} else {["damage", damage _vehicle] call TK_data};
			deleteVehicle _vehicle;
			uiSleep 0.1;
		} forEach _kinds;
		["vehicles", count _kinds] call TK_data;
		[_kinds isNotEqualTo [], "found no vehicles of ours"] call TK_check;
		[_bad, "have no model or did not survive"] call STBT_none;
	}],

	["dress uniform shows the player's name", {
		private _uniforms = ["CfgWeapons", "getNumber (_x >> 'STB73_isDress') == 1"] call STBT_classes;
		[_uniforms isNotEqualTo [], "there is no dress uniform"] call TK_check;
		private _before = missionNamespace getVariable ["TCP_RANKS_NAME", ""];
		TCP_RANKS_NAME = "Tester";
		private _bad = [];
		{
			call STBT_naked;
			player forceAddUniform configName _x;
			[player] call STB73_fnc_dressUpdate;
			uiSleep 1;
			if (((getObjectTextures player) findIf {"tester" in toLower _x}) < 0) then {_bad pushBack configName _x};
		} forEach _uniforms;
		TCP_RANKS_NAME = _before;
		call STBT_naked;
		[_bad, "show no name"] call STBT_none;
	}],

	["recon cloak follows the vest", {
		private _shapes = [["STB73_M43D_ODST_1_Base", "ODST"], ["STB73_M43D_BREACHER_1_Base", "Breacher"], ["STB73_M43D_SHARPSHOOTER_1_Base", "Sharpshooter"]];
		{
			_x params ["_base", "_shape"];
			private _vests = ["CfgWeapons", format ["(configName _x) isKindOf ['%1', configFile >> 'CfgWeapons']", _base]] call STBT_classes;
			if (_vests isEqualTo []) then {[false, format ["no vest comes from %1", _base]] call TK_check} else {
				call STBT_naked;
				player addGoggles "STB73_ReconCloak";
				player addVest configName (_vests select 0);
				uiSleep 1;
				private _want = "STB73_ReconCloak_" + _shape;
				[goggles player isEqualTo _want, format ["with %1 the cloak is %2 and not %3", configName (_vests select 0), goggles player, _want]] call TK_check;
			};
		} forEach _shapes;
		call STBT_naked;
	}],
	["recon cloak hood goes down and up", {
		private _vests = ["CfgWeapons", "(configName _x) isKindOf ['STB73_M43D_ODST_1_Base', configFile >> 'CfgWeapons']"] call STBT_classes;
		private _army = "getNumber (_x >> 'scope') == 2 && {(configName _x) isKindOf ['TCP_H_Helmet_CH43A_Base', configFile >> 'CfgWeapons']}" configClasses (configFile >> "CfgWeapons");
		if (_vests isEqualTo [] || {_army isEqualTo []}) exitWith {[false, "no ODST vest or no CH43/A helmet"] call TK_check};
		{
			_x params ["_helmet", "_up"];
			call STBT_naked;
			player addVest configName (_vests select 0);
			if (_helmet != "") then {player addHeadgear _helmet};
			player linkItem "STB73_ReconCloak_Black";
			uiSleep 1;
			{
				[player] call STB73_cloak_hood;
				[goggles player isEqualTo _x, format ["with helmet '%1' the cloak is %2 at once and not %3", _helmet, goggles player, _x]] call TK_check;
				uiSleep 1;
				[goggles player isEqualTo _x, format ["with helmet '%1' the cloak is %2 a second later and not %3", _helmet, goggles player, _x]] call TK_check;
			} forEach ["STB73_ReconCloak_Black_Down_ODST", _up];
		} forEach [["", "STB73_ReconCloak_Black_ODST"], [configName (_army select 0), "STB73_ReconCloak_Black_ODST_Army"]];
		call STBT_naked;
	}]
] call TK_run;
