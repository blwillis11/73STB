/*
 * Swaps a 73rd dress cap for the one with the emblem of the wearer's branch.
 * Headgear textures cannot be changed on a unit, so every emblem has its own cap class.
 * The arsenal only lists the general UNSC cap, which players without a branch wear.
 * AI without a known branch keep the cap the mission gave them.
 *
 * Parameter(s):
 *  0: OBJECT - Unit, must be local
 *
 * Example:
 * [player] call STB73_fnc_dressCap;
 */

params [["_unit", objNull, [objNull]]];
if (isNull _unit || {!local _unit}) exitWith {};

private _worn = toLower headgear _unit;
if (_worn select [0, 15] isNotEqualTo "stb73_dress_cap") exitWith {};

([_unit] call STB73_fnc_dressBranch) params ["", "_key"];
if (_key isEqualTo "Default" && {!isPlayer _unit}) exitWith {};

private _cap = getText (configFile >> "CfgSTB73Dress" >> "BranchCaps" >> _key);
if (_cap isNotEqualTo "" && {toLower _cap isNotEqualTo _worn}) then {_unit addHeadgear _cap};
