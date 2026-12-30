setDate [2035, 3, 21, 12, 0];
0 setOvercast 0; 0 setRain 0; 0 setFog 0; setWind [0, 0, true]; forceWeatherChange;
setTimeMultiplier 0.1;
waitUntil {!isNull player && {time > 0}};

private _wear = {
	params ["_unit", "_uniform", "_vest", "_helmet", "_cloak"];
	removeAllWeapons _unit; removeAllItems _unit; removeVest _unit; removeBackpack _unit; removeHeadgear _unit; removeGoggles _unit;
	_unit forceAddUniform _uniform;
	_unit addVest _vest;
	_unit addHeadgear _helmet;
	_unit addGoggles _cloak;
	_unit addWeapon "TCP_arifle_MA37";
	_unit selectWeapon "TCP_arifle_MA37";
};

private _light = (getLighting) select 2;
private _face = ((_light select 0) atan2 (_light select 1)) + 180 + 25;	// the line of soldiers looks towards the sun
private _look = _face + 180;
private _side = _look + 90;
private _start = getPosATL player;
_start set [2, 0];
player setPosATL _start;
player setDir _look;
[player, "STB73_U_B_FieldTop_Full_Olive", "STB73_M43D_ODST_4_Olive_Standard", "STB73_H_ECH55D_Trident_Olive_Black", "STB73_ReconCloak"] call _wear;
player addBackpack "TCP_B_Assaulter_2_Olive";
if (backpack player == "") then {player addBackpack "TCP_B_Assaulter_2_Black"};
private _mags = [primaryWeapon player] call CBA_fnc_compatibleMagazines;
if (_mags isNotEqualTo []) then {player addPrimaryWeaponItem (_mags select 0); player addMagazines [_mags select 0, 4]};

private _box = createVehicle ["B_supplyCrate_F", _start vectorAdd [2.6 * sin _look, 2.6 * cos _look, 0], [], 0, "CAN_COLLIDE"];
_box setDir _side;
_box allowDamage false;
clearItemCargo _box; clearWeaponCargo _box; clearMagazineCargo _box; clearBackpackCargo _box;
[_box, true] call ace_arsenal_fnc_initBox;
_box addAction ["<t color='#c9c58a' size='1.3'>Open the arsenal</t>", {[_this select 0, player, true] call ace_arsenal_fnc_openBox}, nil, 6, true, true, "", "true", 5];

STB73_labels = [[_box, "Arsenal: look here and scroll", 1.3]];
private _group = createGroup [west, true];
{
	_x params ["_label", "_color", "_vest", "_helmet", "_cloak"];
	private _off = (_forEachIndex - 3) * 1.8;
	private _pos = _start vectorAdd [7 * sin _look + _off * sin _side, 7 * cos _look + _off * cos _side, 0];
	private _unit = _group createUnit ["B_Soldier_F", _pos, [], 0, "CAN_COLLIDE"];
	_unit disableAI "ALL"; _unit allowDamage false; _unit setCaptive true;
	_unit setPosATL _pos; _unit setDir _face;
	[_unit, "STB73_U_B_FieldTop_Full_" + _color, _vest, _helmet, _cloak] call _wear;
	_unit switchMove "AmovPercMstpSlowWrflDnon";
	STB73_labels pushBack [_unit, _label, 2.35];
} forEach [
	["Olive, ODST vest", "Olive", "STB73_M43D_ODST_4_Olive_Standard", "STB73_H_ECH55D_Trident_Olive_Black", "STB73_ReconCloak"],
	["Woodland, light vest", "Woodland", "STB73_M43D_Light_Olive_Standard", "STB73_H_ECH55D_Trident_Olive_Black", "STB73_ReconCloak_Woodland"],
	["Arid, pads, Army helmet", "Arid", "TCP_V_M43A_Pads_2_Olive", "TCP_H_Helmet_CH43A_Black", "STB73_ReconCloak_Arid"],
	["Arctic, M43/A light vest", "Arctic", "TCP_V_M43A_Light_1_Black", "STB73_H_ECH55D_Trident_Olive_Black", "STB73_ReconCloak_Arctic"],
	["Urban, Sharpshooter vest", "Urban", "TCP_V_M43D_SHARPSHOOTER_1_Black", "STB73_H_ECH55D_Trident_Olive_Black", "STB73_ReconCloak_Urban"],
	["Black, Breacher vest, Army helmet", "Black", "TCP_V_M43D_BREACHER_1_Black", "TCP_H_Helmet_CH43A_Black", "STB73_ReconCloak_Black"],
	["Sand, Aviator vest", "Arid", "STB73_M43A_Aviator_Black", "STB73_H_ECH55D_Trident_Olive_Black", "STB73_ReconCloak_Sand"]
];
addMissionEventHandler ["Draw3D", {
	{
		_x params ["_thing", "_text", "_height"];
		if (player distance _thing < 40) then {
			private _up = [0.25, 0] select (_forEachIndex % 2);
			drawIcon3D ["", [0.95, 0.93, 0.75, 1], (_thing modelToWorldVisual [0, 0, 0]) vectorAdd [0, 0, _height + _up], 0, 0, 0, _text, 2, 0.032, "RobotoCondensedBold", "center"];
		};
	} forEach STB73_labels;
}];
sleep 3;
diag_log text format ["CLOAKPLAY|ready|player %1 %2 %3 %4|weapon %5|others %6", goggles player, vest player, headgear player, backpack player, primaryWeapon player, (units _group) apply {[goggles _x, vest _x, headgear _x, uniform _x]}];
hintSilent "Walk to the crate, scroll and pick Open the arsenal. The cloak is under facewear: [73] Recon Cloak.";
sleep 20;
hintSilent "";
