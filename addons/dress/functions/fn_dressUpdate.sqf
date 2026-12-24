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

private _uniformCfg = configFile >> "CfgWeapons" >> uniform _unit;
private _rankSelection = getText (_uniformCfg >> "STB73_rankSelection");
if (_rankSelection isEqualTo "") exitWith {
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
private _affiliation = "None";
private _grade = "None";
if (_isPlayer) then {
	_affiliation = missionNamespace getVariable ["TCP_RANKS_AFFILIATION", "None"];
	_grade = missionNamespace getVariable [format ["TCP_RANKS_PAYGRADE_%1", _affiliation], "None"];
} else {
	private _faction = faction _unit;
	{
		if (configName _x in _faction) exitWith {_affiliation = configName _x};
	} forEach ("true" configClasses _ranksCfg);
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
private _rankTexture = getText (_ranksCfg >> _affiliation >> "Ranks" >> _grade >> "white");

// --- Roster entry, a Steam ID wins over a name
private _entry = configNull;
if (_isPlayer) then {
	private _uid = getPlayerUID _unit;
	private _roster = "true" configClasses (configFile >> "CfgSTB73Dress" >> "Roster");
	private _index = _roster findIf {private _id = getText (_x >> "uid"); _id isNotEqualTo "" && {_id isEqualTo _uid}};
	if (_index < 0 && {_name isNotEqualTo ""}) then {
		_index = _roster findIf {getText (_x >> "uid") isEqualTo "" && {toUpper getText (_x >> "name") isEqualTo _name}};
	};
	if (_index >= 0) then {_entry = _roster select _index};
};

private _font = missionNamespace getVariable ["TCP_RANKS_FONT", "Default"];
if (_font isEqualTo "Default") then {_font = "IndustryBold"};

// --- The loadout event also comes for every shot, only go on when something is different.
//     The container is part of it because a respawn or a new uniform starts with empty textures
private _state = [uniformContainer _unit, uniform _unit, _name, _font, _rankTexture, _entry];
if (_state isEqualTo (_unit getVariable ["STB73_dressState", []])) exitWith {};
_unit setVariable ["STB73_dressState", _state];

private _textures = createHashMap;

// --- Name plate, the text shrinks after 10 letters like on the TCP decals
private _plate = "";
private _text = "";
if (_name isNotEqualTo "") then {
	private _size = (0.2 - ((count toArray _name) max 10 - 10) * 0.01) max 0.1;
	_plate = "z\73STB\addons\dress\data\dress_uniform_co.paa";
	_text = format ["#(rgb,512,256,3)text(1,1,%1,%2,""#44444400"",""#C9C9C5FC"",""%3"")", _font, _size, _name];
};
_textures set ["nameplate", _plate];
_textures set ["nameplate_text", _text];

// --- Enlisted ranks go on the sleeves, officer ranks on the shoulder straps
_textures set ["rank_sleeve", ""];
_textures set ["rank_shoulder", ""];
_textures set [_rankSelection, _rankTexture];

// --- Ribbons, three in a row. The rack fills from the bottom row up, the highest award is at the top
for "_i" from 1 to 18 do {
	_textures set [format ["ribbon_%1%2", ["", "0"] select (_i < 10), _i], ""];
};
private _wanted = (getArray (_entry >> "awards")) apply {toLower _x};
private _awards = ("true" configClasses (configFile >> "CfgSTB73Dress" >> "Awards")) select {toLower configName _x in _wanted};
if (count _awards > 18) then {_awards resize 18};
private _count = count _awards;
private _rows = ceil (_count / 3);
private _top = _count - 3 * (_rows - 1);	// ribbons in the top row
{
	// a single ribbon on top sits in the middle
	private _place = if (_forEachIndex < _top) then {
		_forEachIndex + ([0, 1] select (_top == 1))
	} else {
		3 + _forEachIndex - _top
	};
	private _slot = (6 - _rows) * 3 + _place + 1;
	_textures set [format ["ribbon_%1%2", ["", "0"] select (_slot < 10), _slot], getText (_x >> "texture")];
} forEach _awards;

_textures set ["chest_badge", ["", "z\73STB\addons\dress\data\chest_badge_ca.paa"] select (getNumber (_entry >> "badge") > 0)];

private _selections = getArray (configFile >> "CfgVehicles" >> getText (_uniformCfg >> "ItemInfo" >> "uniformClass") >> "hiddenSelections");
{
	if (_x in _textures) then {
		_unit setObjectTextureGlobal [_forEachIndex, _textures get _x];
	};
} forEach _selections;
