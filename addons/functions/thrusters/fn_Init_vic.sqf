#include "\a3\ui_f\hpp\defineDIKCodes.inc"
private ["_configs", "_vehicle", "_type", "_icon", "_liveriesData", "_data", "_types", "_liveries", "_className"];

if (isDedicated) exitWith {};

STB73_ThrusterMultiplier = 20;
addMissionEventHandler ["EachFrame", {call STB73_fnc_HoverAssist}];

["73rd Vehicles", "STB73_Vehicles_ThrustersUp", ["Thrusters Up", "Thrusters go up a tier (none > forward > afterburners)"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (_vic == _unit) exitWith {};
	if (!(_vic getVariable ["STB73_Thrusters_Usable", false])) exitWith {};
	if ((_unit != driver _vic) or !(alive _vic) or !(isEngineOn _vic) or (((getPosATL _vic) select 2) < 1)) exitWith {};
	if (!(_vic getVariable ["STB73_Afterburners_Usable", false]) && (_vic getVariable ["STB73_Thrusters_Engaged", false])) exitWith {};
	[_vic] call STB73_fnc_increaseThrusterLevel;
}, {}, [nil, [false, false, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_ThrustersDown", ["Thrusters Down", "Thrusters go down a tier (afterburners > forward > none)"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (!(_vic getVariable ["STB73_Thrusters_Usable", false])) exitWith {};
	[_vic] call STB73_fnc_decreaseThrusterLevel;
}, {}, [nil, [false, false, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_AirBrakes", ["Air Brakes", "Airbrake button when over 50km"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (_unit == _vic or _unit != driver _vic || !(alive _vic)) exitWith {};
	if ((speed _vic) < 50 or !(_vic getVariable ["STB73_Thrusters_Usable", false])) exitWith {};
	[_vic] call STB73_fnc_engageAirbrakes;
}, {}, [nil, [false, false, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_Unload", ["Unload Vehicle/Pods", "Unloads whatever cargo is maglocked"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (_vic == _unit) exitWith {};
	if ((_unit != driver _vic) or !(alive _vic) or !(isEngineOn _vic) or (((getPosATL _vic) select 2) < 1) && ((count (_vic getVariable ["OPTRE_Pelican_AttachedToVehiclesEffect", []])) < 1)) exitWith {};
	[_vic] call STB73_fnc_PelicanUnLoadValidate;
}, {}, [nil, [false, false, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_ManualFireToggle", ["Manual Fire (Toggle)", "Swap to either manual fire or not"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (_vic == _unit) exitWith {};
	if (isManualFire _vic) then {
		_unit action ["MANUALFIRECANCEL", _vic];
		hint "MANUAL FIRE CANCELLED";
	} else {
		_unit action ["MANUALFIRE", _vic];
		hint "MANUAL FIRE ACTIVATED";
	};
}, {}, [nil, [false, false, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_VtolSwap", ["VTOL Mode Swap", "Swaps between hover and forward flight with one press"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (_vic == _unit or _unit != currentPilot _vic or !(_vic getVariable ["STB73_VtolSwap_Usable", false])) exitWith {};
	[_vic] call STB73_fnc_VtolModeSwap;
}, {}, [DIK_V, [false, false, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_SightLock", ["Gunner Sight Lock", "Holds the gunner sight on the spot you are aiming at, press again to free it"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	private _turret = _vic unitTurret _unit;
	if (_vic == _unit or !(_turret isEqualTo [0]) or !(_vic getVariable ["STB73_VtolSwap_Usable", false])) exitWith {};
	[_vic, _turret] call STB73_fnc_SightLock;
}, {}, [DIK_V, [false, false, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_VT37X_Jammer", ["FV-37E Jackdaw Jammer", "Switches the jammer pods on or off, from either seat"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (_vic == _unit or !(isClass ((configOf _vic) >> "UserActions" >> "STB73_VT37X_JammerOn")) or !(_unit in [currentPilot _vic, gunner _vic])) exitWith {};
	[_vic] call STB73_fnc_VT37XJammerToggle;
}, {}, [DIK_J, [false, true, false]]] call CBA_fnc_addKeybind;

["73rd Vehicles", "STB73_Vehicles_VT37X_Eject", ["FV-37 Jackdaw Eject", "Blows the canopy and fires the seats. In the seat: opens the parachute early"], {
	private _unit = [player, remoteControlled player] select (isRemoteControlling player);
	private _vic = (vehicle _unit);
	if (_vic isKindOf "STB73_VT37X_EjectionSeat") exitWith {_vic setVariable ["STB73_Release", true]};
	if (_vic == _unit or !(_vic isKindOf "STB73_VT37X_Base") or {((getPos _vic) select 2) < 2 and {abs (speed _vic) < 15}}) exitWith {};
	[_vic] call STB73_fnc_VT37XEject;
}, {}, [DIK_V, [false, true, false]]] call CBA_fnc_addKeybind;
