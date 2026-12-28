/*
 * Puts the drawn drum in its place relative to the launcher in the soldier's hands.
 *
 * Arguments:
 * 0: Drawn drum <OBJECT>
 * 1: Soldier <OBJECT>
 * 2: Places from STB73_fnc_drumPath <ARRAY>
 * 3: How far along, 0 to 1 <NUMBER>
 */
params ["_drum", "_unit", "_path", "_part"];

// Which level of detail of this uniform has the launcher in it: looked up once for each body
private _cache = missionNamespace getVariable ["STB73_launcherLods", createHashMap];
missionNamespace setVariable ["STB73_launcherLods", _cache];
private _model = (getModelInfo _unit) select 1;
private _lod = _cache getOrDefaultCall [_model, {
    private _name = "proxy:\a3\characters_f\proxies\launcher.001";
    private _found = (allLODs _unit) select { selectionPosition [_unit, _name, _x select 0] isNotEqualTo [0, 0, 0] };
    if (_found isEqualTo []) then { [] } else { [_name, _found select 0 select 0, _found select 0 select 2] }
}, true];
if (_lod isEqualTo []) exitWith { _drum hideObject true; };
_lod params ["_name", "_index", "_resolution"];

private _origin = selectionPosition [_unit, _name, _index];
(_unit selectionVectorDirAndUp [_name, _resolution]) params ["_y", "_z"];
_y = _y vectorMultiply -1;      // it reads the launcher's direction from the back
private _x = _y vectorCrossProduct _z;
private _toUnit = { (_x vectorMultiply (_this select 0)) vectorAdd (_y vectorMultiply (_this select 1)) vectorAdd (_z vectorMultiply (_this select 2)) };

private _at = (_part max 0 min 1) * (count _path - 1);
private _from = floor _at;
private _rest = _at - _from;
(_path select _from) params ["_pos", "_dir", "_up"];
(_path select ((_from + 1) min (count _path - 1))) params ["_pos2", "_dir2", "_up2"];
_pos = _origin vectorAdd ((vectorLinearConversion [0, 1, _rest, _pos, _pos2]) call _toUnit);
_dir = (vectorLinearConversion [0, 1, _rest, _dir, _dir2]) call _toUnit;
_up = (vectorLinearConversion [0, 1, _rest, _up, _up2]) call _toUnit;

_drum setVectorDirAndUp [vectorNormalized (_unit vectorModelToWorldVisual _dir), vectorNormalized (_unit vectorModelToWorldVisual _up)];
_drum setPosWorld ((getPosWorld _drum) vectorAdd ((_unit modelToWorldVisualWorld _pos) vectorDiff (_drum modelToWorldWorld [0, 0, 0])));
