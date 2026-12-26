/*
	VT-37X EW: switches the jammer pods on or off. Runs where the player is, for the pilot or the operator in the back seat.
	With the Electronic Warfare mod loaded the aircraft also becomes one of its drone jammers. Its radio jamming is left out on
	purpose: that jams every radio in range, our own included.

	_this select 0: OBJECT - aircraft
*/
params ["_vic"];
if (!alive _vic) exitWith {};
private _on = !(_vic getVariable ["STB73_Jammer", false]);
if (_on && {!isEngineOn _vic}) exitWith {hint "JAMMER NEEDS ENGINE POWER"};
_vic setVariable ["STB73_Jammer", _on, true];

if (isClass (configFile >> "CfgPatches" >> "crowsEW_main")) then {
	if (_vic getVariable ["STB73_JammerListed", false]) then {
		["crowsEW_main_toggleJammer", [netId _vic, _on]] call CBA_fnc_serverEvent;
	} else {
		_vic setVariable ["STB73_JammerListed", true, true];
		_vic setVariable ["crowsEW_main_hideActions", true, true];	// our own menu entries switch both
		["crowsEW_main_addJammer", [_vic, 500, 2000, _on, ["DroneJammer"]]] call CBA_fnc_serverEvent;
	};
};
hint (["JAMMER OFF", "JAMMER ON"] select _on);
