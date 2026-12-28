/*
 * Puts the drawn mortar where the soldier's hands have it.
 *
 * Arguments:
 * 0: Drawn mortar or round <OBJECT>
 * 1: Soldier <OBJECT>
 * 2: Places from STB73_M23_fnc_heldPath <ARRAY>
 * 3: How far along, 0 to 1 <NUMBER>
 * 4: Where the mortar stands on the ground: position ASL, direction, up <ARRAY>
 * 5: How much to go by the ground instead of the hands, 0 to 1 <NUMBER>
 */
params ["_shown", "_unit", "_path", "_part", "_ground", "_share"];
_ground params ["_groundPos", "_groundDir", "_groundUp"];

private _at = (_part max 0 min 1) * (count _path - 1);
private _from = floor _at;
private _rest = _at - _from;
(_path select _from) params ["_pos", "_dir", "_up"];
(_path select ((_from + 1) min (count _path - 1))) params ["_pos2", "_dir2", "_up2"];

// The hands' place in the world
_pos = _unit modelToWorldVisualWorld (vectorLinearConversion [0, 1, _rest, _pos, _pos2]);
_dir = _unit vectorModelToWorldVisual (vectorLinearConversion [0, 1, _rest, _dir, _dir2]);
_up = _unit vectorModelToWorldVisual (vectorLinearConversion [0, 1, _rest, _up, _up2]);

// On a slope, or if the player turned the mortar while placing it, ease over to where it really stands
_share = _share max 0 min 1;
_pos = vectorLinearConversion [0, 1, _share, _pos, _groundPos];
_dir = vectorLinearConversion [0, 1, _share, _dir, _groundDir];
_up = vectorLinearConversion [0, 1, _share, _up, _groundUp];

_shown setVectorDirAndUp [vectorNormalized _dir, vectorNormalized _up];
// put the model's own origin on the spot, whatever the engine uses as its centre
_shown setPosWorld ((getPosWorld _shown) vectorAdd (_pos vectorDiff (_shown modelToWorldWorld [0, 0, 0])));
