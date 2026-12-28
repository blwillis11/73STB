/*
 * Sets the name plate, rank and ribbons on a unit that wears the 73rd dress uniform.
 * Name and rank come from the TCP rank settings, ribbons and badge from roster.hpp.
 *
 * Parameter(s):
 *  0: OBJECT - Unit, must be local
 *
 * Example:
 * [player] call STB73_fnc_dressUpdate;
 */

params [["_unit", objNull, [objNull]]];
if (isNull _unit || {!local _unit}) exitWith {};

// --- The cap follows the branch too, with any uniform
[_unit] call STB73_fnc_dressCap;

private _uniformCfg = configFile >> "CfgWeapons" >> uniform _unit;
if (getNumber (_uniformCfg >> "STB73_isDress") != 1) exitWith {
	// another uniform, forget the last state so putting the dress uniform back on fills it again
	if (!isNil {_unit getVariable "STB73_dressState"}) then {_unit setVariable ["STB73_dressState", nil]};
};

private _isPlayer = isPlayer _unit;

// --- Name, same source as the TCP vest and helmet decals
private _name = if (_isPlayer) then {
	missionNamespace getVariable ["TCP_RANKS_NAME", ""]
} else {
	private _parts = (name _unit) splitString " ";
	if (_parts isEqualTo []) then {""} else {_parts select (count _parts - 1)}
};
_name = toUpper (((_name splitString """") joinString "") select [0, 20]);

// --- Branch and pay grade
private _ranksCfg = configFile >> "CfgTCPRanks";
([_unit] call STB73_fnc_dressBranch) params ["_affiliation", "_branchKey"];
private _grade = "None";
if (_isPlayer) then {
	_grade = missionNamespace getVariable [format ["TCP_RANKS_PAYGRADE_%1", _affiliation], "None"];
} else {
	_grade = switch (rank _unit) do {
		case "PRIVATE": {"E2"};
		case "CORPORAL": {"E4"};
		case "SERGEANT": {"E5"};
		case "LIEUTENANT": {"O2"};
		case "CAPTAIN": {"O3"};
		case "MAJOR": {"O4"};
		case "COLONEL": {"O6"};
		default {"None"};
	};
};

private _font = missionNamespace getVariable ["TCP_RANKS_FONT", "Default"];
if (_font isEqualTo "Default") then {_font = "IndustryBold"};

// --- The loadout event also comes for every shot, so stop here when nothing changed, before the roster is searched.
//     The container is part of it because a respawn or a new uniform starts with the textures from the config.
//     The other gear is part of it because Arma puts the config textures back a moment after the headgear changes
private _container = uniformContainer _unit;
private _state = [
	_container, uniform _unit, _name, _font, _affiliation, _grade, getPlayerUID _unit,
	headgear _unit, vest _unit, backpack _unit, goggles _unit, hmd _unit
];
private _plain = {
	private _path = toLower _this;
	if (_path select [0, 1] isEqualTo "\") then {_path select [1]} else {_path}
};
private _shown = (getObjectTextures _unit) apply {_x call _plain};
(_unit getVariable ["STB73_dressState", [[], [], []]]) params ["_lastState", "_lastKeys", "_lastShown"];
private _isSame = _state isEqualTo _lastState;
//     A difference that was already there last time is not sent again, so nothing can repeat with every shot
if (_isSame && {
	_shown isEqualTo _lastShown
	|| {(_lastKeys findIf {(_shown param [_x select 0, "?"]) isNotEqualTo (_x select 1)}) < 0}
}) exitWith {};

// --- The rank decides where it goes, not the uniform: officers on the shoulder straps, enlisted on the sleeves
private _isOfficer = (_grade select [0, 1]) in ["O", "W"];
//     Chevrons are dark on the white Navy jacket. Its officers have the Navy's shoulder boards instead of pins
private _dark = !_isOfficer && {getNumber (_uniformCfg >> "STB73_darkRank") == 1};
private _dressRanks = configFile >> "CfgSTB73Dress" >> (["Ranks", "RanksDark"] select _dark);
private _rankTexture = getText (_dressRanks >> ([_affiliation, "Officer"] select _isOfficer) >> _grade);
if (_rankTexture isEqualTo "") then {
	_rankTexture = getText (_ranksCfg >> _affiliation >> "Ranks" >> _grade >> (["white", "black"] select _dark));
};

// --- Roster entry, a Steam ID wins over a name
private _entry = configNull;
if (_isPlayer) then {
	private _uid = getPlayerUID _unit;
	private _roster = "true" configClasses (configFile >> "CfgSTB73Dress" >> "Roster");
	private _index = _roster findIf {private _id = getText (_x >> "uid"); _id isNotEqualTo "" && {_id isEqualTo _uid}};
	if (_index < 0 && {_name isNotEqualTo ""}) then {
		// "B. Smith" and "Bob Smith" both become ["B", "SMITH"], "Smith" becomes ["", "SMITH"]
		private _split = {
			private _words = (toUpper _this) splitString " .";
			private _last = _words param [((count _words) - 1) max 0, ""];
			[if (count _words > 1) then {(_words select 0) select [0, 1]} else {""}, _last]
		};
		(_name call _split) params ["_initial", "_last"];
		// Without an initial the last name is enough, unless the website has two people with it
		_index = _roster findIf {
			((getText (_x >> "name")) call _split) params ["_entryInitial", "_entryLast"];
			getText (_x >> "uid") isEqualTo ""
			&& {_entryLast isNotEqualTo "" && {_entryLast isEqualTo _last}}
			&& {_entryInitial isEqualTo _initial || {
				(_entryInitial isEqualTo "" || {_initial isEqualTo ""}) && {getNumber (_x >> "shared") == 0}
			}}
		};
	};
	if (_index >= 0) then {_entry = _roster select _index};
};

private _textures = createHashMap;

private _vehicleCfg = configFile >> "CfgVehicles" >> getText (_uniformCfg >> "ItemInfo" >> "uniformClass");

// --- Name plate, the text shrinks after 10 letters like on the TCP decals
private _plate = "";
private _text = "";
if (_name isNotEqualTo "") then {
	private _size = (0.2 - ((count toArray _name) max 10 - 10) * 0.01) max 0.1;
	_plate = getArray (_vehicleCfg >> "hiddenSelectionsTextures") select 0;
	_text = format ["#(rgb,1024,512,4)text(1,1,%1,%2,""#44444400"",""#C9C9C5FC"",""%3"")", _font, _size, _name];
};
_textures set ["nameplate", _plate];
_textures set ["nameplate_text", _text];

_textures set ["rank_sleeve", ""];
_textures set ["rank_shoulder", ""];
_textures set [["rank_sleeve", "rank_shoulder"] select _isOfficer, _rankTexture];
// The Navy jacket shows every rank on the collar as well, with the picture and the raised material of the TCP ranks.
// Officers have TCP's Navy set, gold and silver as on real pins. The unit's Navy branches list no officers, so it is
// read from TCP's own Navy class. Chevrons are black, white ones would not show on the white cloth.
// Chevrons fill the picture, so they have a plane of their own that fits the collar's height
private _collarCfg = _ranksCfg >> _affiliation >> "Ranks" >> _grade;
if (_isOfficer) then {
	private _classes = ["NAVCOM", _affiliation, "UNICOM"] apply {_ranksCfg >> _x >> "Ranks" >> _grade};
	_collarCfg = _classes select ((_classes findIf {isText (_x >> "white")}) max 0);
};
private _collar = getText (_collarCfg >> (["black", "white"] select _isOfficer));
_textures set ["rank_collar", ["", _collar] select _isOfficer];
_textures set ["rank_collar_enlisted", [_collar, ""] select _isOfficer];
private _materials = createHashMapFromArray [[["rank_collar_enlisted", "rank_collar"] select _isOfficer, getText (_collarCfg >> "material")]];
if (_isOfficer && {getNumber (_uniformCfg >> "STB73_darkRank") == 1}) then {
	_textures set ["rank_shoulder", getText (configFile >> "CfgSTB73Dress" >> "RanksBoard" >> _grade)];
};
// Sleeve stripes show the officer's rank, enlisted ranks have no entry and stay without
_textures set ["cuff_stripes", getText (configFile >> "CfgSTB73Dress" >> "CuffStripes" >> _grade)];

// --- Ribbons in rows of three, as on the website: the highest award is on top, a short row goes on top too and is centered.
//     ribbon_01 to 21 are the full rows from the top, ribbon_22 to 35 the places in between for a row of two, two for each row.
//     The last row always sits right above the name plate. star_01 to 35 lie on the ribbons with the same number
for "_i" from 1 to 35 do {
	private _place = format ["%1%2", ["", "0"] select (_i < 10), _i];
	_textures set ["ribbon_" + _place, ""];
	_textures set ["star_" + _place, ""];
};
private _wanted = (getArray (_entry >> "awards")) apply {toLower _x};
private _times = getArray (_entry >> "times");
private _awards = ("true" configClasses (configFile >> "CfgSTB73Dress" >> "Awards")) select {toLower configName _x in _wanted};
if (count _awards > 21) then {_awards resize 21};
private _short = (count _awards) % 3;
private _rows = ceil (count _awards / 3);
{
	// The row from the top of a full rack, and the place in it
	private _slot = (7 - _rows) * 3 + 1 + _forEachIndex;
	if (_short > 0) then {
		if (_forEachIndex < _short) then {
			_slot = [(7 - _rows) * 3 + 2, 22 + (7 - _rows) * 2 + _forEachIndex] select (_short - 1);
		} else {
			_slot = _slot + 3 - _short;
		};
	};
	private _place = format ["%1%2", ["", "0"] select (_slot < 10), _slot];
	_textures set ["ribbon_" + _place, getText (_x >> "texture")];

	// Repeat awards: a gold star for each extra time, a silver one for every five, four stars at most
	private _extra = ((_times param [_wanted find toLower configName _x, 1, [0]]) - 1) max 0;
	if (_extra > 0) then {
		private _silver = (floor (_extra / 5)) min 4;
		private _gold = (_extra % 5) min (4 - _silver);
		_textures set ["star_" + _place, format ["z\73STB\addons\armor\dress\data\ribbons\stars_%1_%2_ca.paa", _silver, _gold]];
	};
} forEach _awards;

// --- Silver chest pin of the wearer's branch, everyone wears it unless the roster says 0
private _pin = "";
if (!isNumber (_entry >> "badge") || {getNumber (_entry >> "badge") > 0}) then {
	_pin = getText (configFile >> "CfgSTB73Dress" >> "BranchPins" >> _branchKey);
};
_textures set ["chest_badge", _pin];

// --- Only send what is different from what the unit already shows. A new uniform starts with the config textures on
//     every machine, so there everything that is not from the config is sent as well.
//     setObjectTextureGlobal also reaches players who join later
private _isNew = _container isNotEqualTo (_lastState param [0, objNull]);
private _default = getArray (_vehicleCfg >> "hiddenSelectionsTextures");
private _keys = [];
{
	if (_x in _textures) then {
		private _texture = _textures get _x;
		private _key = _texture call _plain;
		_keys pushBack [_forEachIndex, _key];
		if (
			_key isNotEqualTo (_shown param [_forEachIndex, "?"])
			|| {_isNew && {_key isNotEqualTo ((_default param [_forEachIndex, ""]) call _plain)}}
		) then {
			_unit setObjectTextureGlobal [_forEachIndex, _texture];
			private _material = _materials getOrDefault [_x, ""];
			if (_material isNotEqualTo "") then {_unit setObjectMaterialGlobal [_forEachIndex, _material]};
		};
	};
} forEach getArray (_vehicleCfg >> "hiddenSelections");
_unit setVariable ["STB73_dressState", [_state, _keys, [[], _shown] select _isSame]];

// --- Look again after Arma has put the config textures back. Nothing is sent when they are still right
if (!_isSame) then {
	{[{_this call STB73_fnc_dressUpdate}, [_unit], _x] call CBA_fnc_waitAndExecute} forEach [0.5, 2];
};
