/*
	Moves a missile or bomb that was just released to the rack it is hanging on, so it leaves from the store that disappears.
	Arma launches every store of a weapon from the same two points; this uses the points store_agm_1, store_aam_1, store_gbu_1... in the model.

	Parameters: those of the "Fired" event
*/
params ["_vic", "_weapon", "", "", "", "_magazine", "_projectile"];
if (isNull _projectile || {!local _projectile}) exitWith {};

private _kind = switch (_weapon) do {
	case "missiles_SCALPEL": {["agm", 8]};
	case "missiles_ASRAAM": {["aam", 4]};
	case "STB73_VT37X_Bombs": {["gbu", 2]};
	case "STB73_VT37X_LRM": {["lrm", 6]};
	default {[]};
};
if (_kind isEqualTo []) exitWith {};
_kind params ["_name", "_count"];

private _left = 0;
{
	if ((_x select 0) == _magazine) then {_left = _left + (_x select 2)};
} forEach (magazinesAllTurrets _vic);
private _number = ((_count - _left) max 1) min _count;
private _point = _vic selectionPosition [format ["store_%1_%2", _name, _number], "Memory"];
if (_point isEqualTo [0,0,0]) exitWith {};
_projectile setPosWorld (_vic modelToWorldVisualWorld _point);
