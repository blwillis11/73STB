/*
	OPTRE_fnc_CS_PelicanAirAssault
	
	Author: Big_Wilk
	
	Description: Creates a pelican that will drop supply pods or vehicles at the requested location. Our module: Module_OPTRE_PelicanSupplyDrop also uses this script. 
	
	Command: call
	Return: array (of (objects) supply pods dropped by pelicans.)   
	Syntax: _spawnedPod = [Parameters] call OPTRE_fnc_CS_PelicanAirAssault;
	
	Parameters: 
	0: Position, STRING OR OBJECT: (Can be Object, World Position or Map Marker. Example, 1. Car1, 2. [0, 0, 0], 3. "MyMapMarker")
	1: Array: of ground units that will be spawned:
	[
	"OPTRE_M12_LRV_black", // className of a vehicle 
	"ODST", // Unit Faction Options Are: "ODST", "Army Arid", "Army Desert", "Army Snow", "Army Tropic", "Army Woodland", "Marines", "Eridanus Rebels", "United Rebel Front"
	["marker1", "marker2"] // waypoint to folow must be map markers. 
	]
	or 
	[
	OPTRE_M12_LRV_black, // className of a vehicle 
	["unit_className", "unit_className", "unit_className", "unit_className", "unit_className", "unit_className"], // do not add more than 6 units to this array or you will cause problems. 
	["marker1", "marker2"] // waypoints to follow must be map markers. 
	]
	2: Number: (The direction from the position defined in 0 that the pelican will spawn. default is: random 360)
	3: Number: (The distance in M that in the direction of 2 that the pelican will spawn. default is: 3000m)
	4: String: (How the pelican is painted options: "marine", "tan", "green", "black", "insurrection". Default is: "marine".)
	5: Number: (The Height the Pelican flys at. default is: 100) 
	5: side: (side the pelican is on options: west, east, civilian, independent. default is: west)
	6: Number: (The direction the pelican flys of to de-spawns after dropping its supplys. default is: default is Direciton of Aproach -180)
	7: String: (This string will be turned into code and call on each "EMPTY" drop pod or any vehicle spawned. Inside the script _THIS refers to the vehicle / pod been spawned. Example: "_this addMagazineCargoGlobal ['Laserbatteries', 2]; _this addWeaponCargoGlobal ['Laserdesignator', 1];". Default is: "")
	
	9: String: (What the squads do after the last map marker: "cycle", "garrison", "patrol" or "". "cycle" needs at least one marker. Default is: "")
	10: Number: (The direction the squads and the vehicle head after the landing. Each stops about 40 m from the Pelican and waits, unless there are markers to follow. Default is: -1, squads east and west, vehicle north or south)

	Demo Mission: None
	Media: None
	Notes: All parameters are optional apart from 0. Code entered into 7 will be run on server only, commands such as addMagazineCargoGlobal should be used (not addMagazineCargo) in 7. 
	
// Examples with Just Postions: 
	Example 1A:
	_podsDroped = [player] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: Pods dropped close to players location
	
	Example 1B:
	_podsDroped = ["NameOfMapMarker"] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: Pods dropped close to a map marker called "NameOfMapMarker" location
	
	Example 1C:
	_podsDroped = [[0, 0, 0]] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: Pods dropped close to position: [0, 0, 0]
	
// Examples with custom weapons pods
	Example 2A:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]]] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: 
	
	Example 2B:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", ["unit_className", "unit_className", "unit_className", "unit_className", "unit_className", "unit_className"], ["a1", "a2", "a3"]]] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: 
	
// More Examples
	Example3:
	_podsDroped = [MyCar, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 180] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: The pelican will spawn to the south the of MyCar. 
	
	Example4:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 0, 1000] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: The pelican will spawn 1000m to the north the of MyCar.
	
	Example5:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 0, 1000] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: The pelican will spawn 1000m to the north the of MyCar.
	
	Example6:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 0, 1000, "black"] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: The pelican spawned will be have a "black" paint job.
	
	Example7:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 0, 1000, "black", 125] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: The pelican flying height will 125m
	
	Example8:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 0, 1000, "black", 125, west] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: The pelican spawned is on side west.
	
	Example9:
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 0, 1000, "black", 125, west, 45] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: The pelican fly's out to east to despawn after droping its boxes.
	
	Example10: 
	_podsDroped = [player, ["OPTRE_M12_LRV_black", "ODST", ["a1", "a2", "a3"]], 0, 1000, "black", 125, west, 45, "_this addMagazineCargoGlobal ['Laserbatteries', 2]; _this addWeaponCargoGlobal ['Laserdesignator', 1];"] call OPTRE_fnc_CS_PelicanAirAssault;
	Result: the "empty" box(s) spawned has custom code executed on it. in this example 2 Laserbatteries and one 1 Laserdesignator ().
	
	MP: Server 
*/

// if !isServer exitWith {};

private ["_pos", "_crew", "_crewGroup", "_group1", "_group2"];
private _veh = objNull;
_crewGroup = grpNull;

// Variables 
_pos = switch (typeName (_this select 0)) do {
	case "ARRAY": {
		(_this select 0)
	};
	case "STRING": {
		(getMarkerPos (_this select 0))
	};
	case "OBJECT": {
		getPos (_this select 0)
	};
	default {
		[0, 0, 0]
	};
};
_posFinal = _pos;
_AssaultTroopsArray = [_this, 1, ["STB73_M12_LRV", "ODST", []]] call BIS_fnc_param;

_vehicleMagLiftedClassname = [_AssaultTroopsArray, 0, ""] call BIS_fnc_param;// _podArrayString select 0;
_squadsFactions =  [_AssaultTroopsArray, 1, "10th MEB"] call BIS_fnc_param;// _podArrayString select 1;
_waypointsMapMarkers = [_AssaultTroopsArray, 2, []] call BIS_fnc_param; // _podArrayString select 2;
_squadsFactions2 = [_AssaultTroopsArray, 3, _squadsFactions] call BIS_fnc_param; // second squad, same as the first when not given
if (_squadsFactions2 isEqualType 0) then {
	_squadsFactions2 = _squadsFactions; // the Eden module sends a squad size here
};
/*if (_groupOneNumberOf > 6) then {
		_groupOneNumberOf = 6;
	};
_groupSpeciality =  [_AssaultTroopsArray, 2, "AT"] call BIS_fnc_param// _groupSpeciality = _podArrayString select 3;*/
	
	_dir = [_this, 2, (random 360)] call BIS_fnc_param;
	_dis = [_this, 3, 3000] call BIS_fnc_param;
	_style = [_this, 4, "10th MEB"] call BIS_fnc_param;
	_flyInHeight = [_this, 5, 100] call BIS_fnc_param;
	_side = [_this, 6, west] call BIS_fnc_param;
	_exitDir = [_this, 7, (_dir - 180)] call BIS_fnc_param;
	_code = compile ([_this, 8, ""] call BIS_fnc_param);
	_endWaypoint = [_this, 9, ""] call BIS_fnc_param;
	private _moveOffDir = [_this, 10, -1] call BIS_fnc_param;

	// Everyone heads about 40 m out from the Pelican, each group its own way so that the vehicle doesn't cross a squad
	private _moveOffDistance = 40;
	private _squadBearings = if (_moveOffDir < 0) then {[270, 90]} else {[_moveOffDir - 60, _moveOffDir + 60]};
	
	_VehWPPosArray = [];
	
// spawn Pelican. 
	_className = switch _style do {
		case "73rd"; // the Eden module sends the short names
		case "73rd STB":  {
			"STB73_D77H_SOCOM_Pelican"
		};
		case "10th";
		case "10th MEB":  {
			"Splits_UNSC_D77_TC_Pelican"
		};
		default  {
			"Splits_D77_TC_Pelican"
		};
	};
	if !(isClass (configFile >> "CfgVehicles" >> _className)) then {
		_className = "STB73_D77H_SOCOM_Pelican"; // the Splits Pelicans come from another mod
	};
	
	_pelicanArray = [([[(_pos select 0), (_pos select 1), _flyInHeight], _dis, _dir] call STB73_fnc_OffsetPos), (_dir - 180), _className, _side] call BIS_fnc_spawnVehicle;
	_pelican = _pelicanArray select 0;
// _pelicanCrewArray = _pelicanArray select 1;
	_pelicanGroup = _pelicanArray select 2;
// _everyThingSpawned = units _pelicanGroup + [_pelican]; 
	{
		_x setVariable ["OPTRE_AllSpawned", (units _pelicanGroup + [_pelican]), false]
	} forEach [_pelican, driver _pelican];
	_pelican flyInHeight _flyInHeight;
	_pelican setVehicleLock "LOCKEDPLAYER";
	
	
// End if Event Handlers Pelican. 
	{
		_x addEventHandler ["Killed", {
			if isServer then {
				_veh = ((_this select 0) getVariable ["OPTRE_CS_SupPods", objNull]);
				(_this select 0) setVariable ["OPTRE_CS_SupPods", objNull];
				if (!isNull _veh) then {
					detach _veh;
				}; 
				{
					(_this select 0) removeAllEventHandlers _x;
				} forEach ["GetOut", "HandleDamage", "Killed"];
				{
					_x addCuratorEditableObjects [(( (_this select 0) getVariable ["OPTRE_AllSpawned", []] ) + [_veh]), true];
				} forEach allCurators;
			};
		}];
	} forEach [_pelican, driver _pelican];
	_pelican addEventHandler ["GetOut", {
		if isServer then {
			if ((_this select 1) == "driver") then {
				if isServer then {
					_veh = ((_this select 0) getVariable ["OPTRE_CS_SupPods", objNull]);
					(_this select 0) setVariable ["OPTRE_CS_SupPods", objNull];
					if (!isNull _veh) then {
						detach _veh;
					};
					{
						(_this select 0) removeAllEventHandlers _x;
					} forEach ["GetOut", "HandleDamage", "Killed"];
					{
						_x addCuratorEditableObjects [(( (_this select 0) getVariable ["OPTRE_AllSpawned", []] ) + [_veh]), true];
					} forEach allCurators;
				};
			};
		};
	}];
	
	
// spawn group and vehicle in / attachTo Pelican 
	// The 10th MEB are Marines from TCP, every other faction name uses our own ODSTs
	private _getSquad = {
		if (_this isEqualType []) exitWith {_this};
		if (toLower _this in ["10th meb", "marines"]) exitWith {
			["TCP_B_UNSC_MC_Soldier_TL", "TCP_B_UNSC_MC_Soldier_Medic", "TCP_B_UNSC_MC_Soldier_AT", "TCP_B_UNSC_MC_Soldier", "TCP_B_UNSC_MC_Soldier_AR"]
		};
		["STB73_ODST_U_Soldier_TL", "STB73_ODST_U_Soldier_Medic", "STB73_ODST_U_Soldier_AT", "STB73_ODST_U_Soldier", "STB73_ODST_U_Soldier_AR"]
	};
	_squad = _squadsFactions call _getSquad;
	_squad2 = _squadsFactions2 call _getSquad;
	
	_isVehicleDrop = !(toLower _vehicleMagLiftedClassname in ["", "none"]);
	if _isVehicleDrop then {
		_veh = createVehicle [_vehicleMagLiftedClassname, [(_pos select 0), (_pos select 1), 10000], [], 0, "FLY"];
		_pelican setVariable ["OPTRE_CS_SupPods", _veh, false];
		_crewGroup = [[0, 0, 0], _side, [(_squad call BIS_fnc_selectRandom), (_squad call BIS_fnc_selectRandom)]] call BIS_fnc_spawnGroup;
		_crew = units _crewGroup;
		(_crew select 0) assignAsDriver _veh; 
		(_crew select 0) moveInDriver _veh;
		(_crew select 1) assignAsGunner _veh; 
		(_crew select 1) moveInGunner _veh;
		// no seat for them, such as in a crate or a vehicle without a gunner
		{
			deleteVehicle _x;
		} forEach (_crew select {isNull objectParent _x});
		_crew = _crew select {!isNull objectParent _x};
		_crewGroup addVehicle _veh;
		_veh call _code;
		_veh disableCollisionWith _pelican;
	// _veh enableSimulation false;
		[_veh, _pelican] call STB73_fnc_PelicanAttachToPoints;
} else {
	_pelican setVariable ["OPTRE_CS_SupPods", objNull, false];
};

_group1 = [[0, 0, 0], _side, _squad] call BIS_fnc_spawnGroup;
{
	_x assignAsCargo _pelican;
	_x moveInCargo _pelican;
} forEach units _group1;

_group2 = [[0, 0, 0], _side, _squad2] call BIS_fnc_spawnGroup;
{
	_x assignAsCargo _pelican;
	_x moveInCargo _pelican;
} forEach units _group2;

{
	_x setUnitAbility (0.5 + (random 0.5));
} forEach (units _group2 + units _group1);

// Places to go on to after the first stop, without markers that don't exist
private _markerPositions = (_waypointsMapMarkers apply {getMarkerPos _x}) select {_x isNotEqualTo [0, 0, 0]};
if _isVehicleDrop then {
	_VehWPPosArray = _markerPositions apply {[_x, 100, 270] call STB73_fnc_OffsetPos};
};

// With no markers there is nothing to cycle through, so the squads stay where they stopped and wait for orders
if (_endWaypoint == "cycle" && {_markerPositions isEqualTo []}) then {
	_endWaypoint = "";
};

// Called once the squads are out. A waypoint given in the air counts as reached while they are still aboard
private _sendSquad = {
	params ["_group", "_pos", "_firstStop", "_markerPositions", "_markerBearing", "_endWaypoint"];

	private _wp = _group addWaypoint [_firstStop, 0];
	_wp setWaypointType "MOVE";
	_wp setWaypointFormation "LINE";
	_wp setWaypointBehaviour "AWARE"; // in COMBAT they creep from cover to cover, and the vehicle waits for them
	_wp setWaypointCombatMode "RED";
	_wp setWaypointSpeed "FULL";
	_wp setWaypointTimeout [20, 20, 20];
	_group setCurrentWaypoint _wp;

	{
		private _markerWp = _group addWaypoint [([_x, 50, _markerBearing] call STB73_fnc_OffsetPos), 0];
		_markerWp setWaypointBehaviour "COMBAT";
		_markerWp setWaypointCombatMode "RED";
	} forEach _markerPositions;

	private _lastPos = if (_markerPositions isEqualTo []) then {_pos} else {_markerPositions select (count _markerPositions - 1)};
	switch (_endWaypoint) do {
		case "cycle": {
			private _endWp = _group addWaypoint [_pos, 0];
			_endWp setWaypointType "CYCLE";
		};
		case "garrison": {
			private _endWp = _group addWaypoint [_lastPos, 0];
			_endWp setWaypointType "MOVE";
			_endWp setWaypointStatements ["true", "0 = [(group this), (getPos this), 100, 2, true] call CBA_fnc_taskDefend"];
		};
		case "patrol": {
			private _endWp = _group addWaypoint [_lastPos, 0];
			_endWp setWaypointType "MOVE";
			_endWp setWaypointStatements ["true", "[(group this), (getPos this), 300, 7, 'MOVE', 'AWARE', 'YELLOW', 'LIMITED', 'STAG COLUMN', 'this spawn CBA_fnc_searchNearby', [3, 6, 9]] call CBA_fnc_taskPatrol;
			"];
		};
	};
};

// The markers are followed 50 m apart: the first squad to the east of them, the second to the west
private _squadOrders = [
	[_group1, _pos, ([_pos, _moveOffDistance, _squadBearings select 0] call STB73_fnc_OffsetPos), _markerPositions, 90, _endWaypoint],
	[_group2, _pos, ([_pos, _moveOffDistance, _squadBearings select 1] call STB73_fnc_OffsetPos), _markerPositions, 270, _endWaypoint]
];
private _squadWaypointCounts = [count waypoints _group1, count waypoints _group2];
private _crewWaypointCount = count waypoints _crewGroup;

// Add all groups to curator 
_allUnits = if _isVehicleDrop then {
	[_veh] + _crew + units _group1 + units _group2
} else {
	units _group1 + units _group2
};
{
	_x addCuratorEditableObjects [_allUnits, true];
} forEach allCurators;

// Give Pelican waypoints
_wpDropAproach = _pelicanGroup addWaypoint [([_pos, 1000, _dir] call STB73_fnc_OffsetPos), 0];
_wpDropAproach setWaypointStatements ["true", "if isServer then {
	_pelican = vehicle this;
	_pelican flyInHeight 12;
	_pelican animate ['cargodoor_1', 1];
	_pelican animate ['cargodoor_2', 1];
};
"];
_wpDropAproach setWaypointType "MOVE";
_wpDropAproach setWaypointBehaviour "CARELESS";
_wpDropAproach setWaypointCombatMode "RED";

_wpUnLoad = _pelicanGroup addWaypoint [_posFinal, 1];
_wpUnLoad setWaypointStatements ["true", "if isServer then {
	(vehicle this) setVariable ['STB73_CS_AtLandingZone', true];
};
"];
_wpUnLoad setWaypointType "MOVE";
_wpUnLoad setWaypointBehaviour "CARELESS";
_wpUnLoad setWaypointCombatMode "RED";
_wpUnLoad setWaypointSpeed "NORMAL"; // SlowApproach sets the speed. LIMITED made it brake hard at 1000 m

// Its own landing pad. Without one the Pelican goes to the nearest pad, which can belong to another flight or a base
private _pad = createVehicle ["Land_HelipadEmpty_F", [_posFinal select 0, _posFinal select 1, 0], [], 0, "CAN_COLLIDE"];

[_pelican, _posFinal] spawn STB73_fnc_SlowApproach;

// The rest of the flight. The way out is only added once everyone is off, so the Pelican has no reason to leave early
[
	_pelican,
	_pad,
	units _group1 + units _group2,
	_veh,
	_crewGroup,
	_VehWPPosArray,
	([_pos, _dis, _exitDir] call STB73_fnc_OffsetPos),
	_flyInHeight,
	_moveOffDir,
	_moveOffDistance,
	_sendSquad,
	_squadOrders,
	_squadWaypointCounts,
	_crewWaypointCount
] spawn {
	params ["_pelican", "_pad", "_squads", "_veh", "_crewGroup", "_vehPositions", "_exitPos", "_flyInHeight", "_moveOffDir", "_moveOffDistance", "_sendSquad", "_squadOrders", "_squadWaypointCounts", "_crewWaypointCount"];

	private _isLost = {!alive _pelican || {!alive driver _pelican}};
	private _getAboard = {_squads select {alive _x && {_x in _pelican}}};

	waitUntil {
		sleep 0.5;
		call _isLost || {_pelican getVariable ["STB73_CS_AtLandingZone", false]}
	};

	// Keeps the Pelican down and facing the same way until STB73_CS_HoldDown is false, whatever its pilot wants.
	// From the time in STB73_CS_LiftOff on it goes straight up instead
	private _holdDown = {
		params ["_pelican"];
		_pelican setVariable ["STB73_CS_HoldDown", true];
		[{
			params ["_args", "_handle"];
			_args params ["_pelican", "_heading"];
			if (!alive _pelican || {!alive driver _pelican} || {!(_pelican getVariable ["STB73_CS_HoldDown", false])}) exitWith {
				[_handle] call CBA_fnc_removePerFrameHandler;
			};
			private _sinking = (velocity _pelican) select 2;
			// slow down to 1 m/s from higher up, near the ground only stop it from climbing
			private _liftOff = _pelican getVariable ["STB73_CS_LiftOff", -1];
			_sinking = switch (true) do {
				case (_liftOff >= 0): {(3 * (time - _liftOff)) min 6};
				case ((getPos _pelican) select 2 > 2): {(_sinking + 10 * diag_deltaTime) min -1};
				default {(_sinking min 0) max -1};
			};

			// It rests on air more than on its gear, so nothing else stops the pilot from turning it around
			private _spin = angularVelocityModelSpace _pelican;
			_pelican setAngularVelocityModelSpace [_spin select 0, _spin select 1, 0];
			private _turned = (getDir _pelican) - _heading;
			if (abs (sin _turned) > 0.005 || {cos _turned < 0}) then {
				private _up = vectorUp _pelican;
				private _front = [sin _heading, cos _heading, 0];
				_front = vectorNormalized (_front vectorDiff (_up vectorMultiply (_front vectorDotProduct _up)));
				_pelican setVectorDirAndUp [_front, _up];
			};
			_pelican setVelocity [0, 0, _sinking]; // last, because turning an object can stop it
		}, 0, [_pelican, getDir _pelican]] call CBA_fnc_addPerFrameHandler;
	};

	private _arrived = time;
	private _lastOrder = -100;
	private _landed = -1; // when it first came down low enough, -1 before that

	waitUntil {
		sleep ([0.5, 0.1] select (_landed < 0)); // it can sink several meters in half a second
		if (call _isLost) exitWith {true};

		private _height = (getPos _pelican) select 2;

		if (_landed < 0) then {
			// Let go of the vehicle before the Pelican is on the ground, or it gets stuck under the tail
			private _isDown = isTouchingGround _pelican || {_height < 6};

			if (_isDown && {abs (speed _pelican) < 10}) then {
				_landed = time;
				[_pelican] call _holdDown;

				if (!isNull _veh && {_veh in attachedObjects _pelican}) then {
					_pelican setVariable ["OPTRE_CS_SupPods", objNull, false];
					[_veh] spawn STB73_fnc_LowerCargo;
				};
			} else {
				// repeat the order until it is down, but not after that: it can make the Pelican go around
				if (time - _lastOrder > 8) then {
					_lastOrder = time;
					if !(_pelican landAt [_pad, "GET OUT"]) then {
						_pelican land "GET OUT";
					};
				};
			};
		} else {
			private _ordered = (call _getAboard) select {(_x getVariable ["STB73_CS_OrderedOut", -1]) >= 0};

			if (isTouchingGround _pelican || {_height < 3}) then {
				// one man at a time, so that few are on their way out if it does lift off
				private _waiting = (call _getAboard) - _ordered;
				if (_waiting isNotEqualTo []) then {
					private _man = _waiting select 0;
					_man setVariable ["STB73_CS_OrderedOut", time];
					unassignVehicle _man;
					commandGetOut _man;
				};
				// anyone who hasn't followed the order by now
				{
					if (time - (_x getVariable ["STB73_CS_OrderedOut", time]) > 15) then {
						moveOut _x;
					};
				} forEach _ordered;
			} else {
				// too high to step out: stay in until it is down again
				{
					_x setVariable ["STB73_CS_OrderedOut", nil];
					_x assignAsCargo _pelican;
					[_x] orderGetIn true;
				} forEach _ordered;
			};
		};

		// Give up after three minutes without landing, or a minute on the ground. Whoever is still aboard flies out with the Pelican
		if (_landed < 0) then {
			time - _arrived > 180
		} else {
			(call _getAboard) isEqualTo [] || {time - _landed > 60}
		};
	};

	private _landingPos = getPosATL _pad;
	deleteVehicle _pad;

	{
		private _group = _x select 0;
		private _firstOrder = _squadWaypointCounts select _forEachIndex;
		// not if they are still aboard
		if (units _group findIf {alive _x && {!(_x in _pelican)}} >= 0) then {
			if (count waypoints _group > _firstOrder) then {
				// Zeus sent them somewhere during the flight. That can count as reached already, so start it again
				_group setCurrentWaypoint [_group, _firstOrder];
			} else {
				_x call _sendSquad;
			};
		};
		// The order to get out leaves each man standing on his own until he is told to follow again
		{
			_x doFollow leader _group;
		} forEach (units _group select {alive _x && {!(_x in _pelican)}});
	} forEach _squadOrders;

	if (!isNull _veh && {!(_veh in attachedObjects _pelican)}) then {
		[_veh, _pelican, _crewGroup, _crewWaypointCount, _squads, _vehPositions, _landingPos, _moveOffDir, _moveOffDistance] spawn {
			params ["_veh", "_pelican", "_crewGroup", "_waypointCount", "_squads", "_vehPositions", "_landingPos", "_moveOffDir", "_moveOffDistance"];

			// Without waypoints it stays put. Wait until the squads are clear of it, so it doesn't drive through them,
			// and until the Pelican is gone: LowerCargo holds it in place up to then
			private _timeout = time + 60;
			private _hasOrders = {count waypoints _crewGroup > _waypointCount};
			waitUntil {
				sleep 1;
				!alive _veh || {time > _timeout} || {
					_pelican distance _veh > 15
					&& {call _hasOrders || {_squads findIf {alive _x && {_x distance _veh < 25}} < 0}}
				}
			};
			if (!alive _veh) exitWith {};

			// Between the two squads when a direction was picked. Otherwise they went east and west, so it goes
			// north or south, whichever is closer to straight ahead
			private _bearing = if (_moveOffDir < 0) then {[180, 0] select (cos (getDir _veh) > 0)} else {_moveOffDir};
			private _stopPos = _landingPos getPos [_moveOffDistance, _bearing];
			private _firstStop = -1;
			if (call _hasOrders) then {
				// Zeus has sent it somewhere already. That can count as reached while it was held, so start it again
				_vehPositions = [];
				_firstStop = _waypointCount;
				_stopPos = waypointPosition [_crewGroup, _firstStop];
			} else {
				_vehPositions = [_stopPos] + _vehPositions;
			};

			{
				private _wp = _crewGroup addWaypoint [_x, 0];
				if (_forEachIndex == 0) then {
					_firstStop = _wp select 1;
				};
				_wp setWaypointType "MOVE";
				_wp setWaypointFormation "COLUMN";
				_wp setWaypointBehaviour (["COMBAT", "AWARE"] select (_forEachIndex == 0));
				_wp setWaypointCombatMode "RED";
				_wp setWaypointSpeed (["NORMAL", "LIMITED"] select (_forEachIndex == 0)); // slow until it is clear
			} forEach _vehPositions;

			// The driver sometimes doesn't set off, so repeat the order until it moves. Stop when it has arrived,
			// gone on to its next waypoint or been given other orders
			_waypointCount = count waypoints _crewGroup;
			_crewGroup setCurrentWaypoint [_crewGroup, _firstStop];
			_timeout = time + 90;
			waitUntil {
				sleep 10;
				private _isDone = !alive _veh || {!alive driver _veh} || {time > _timeout}
					|| {count waypoints _crewGroup != _waypointCount}
					|| {currentWaypoint _crewGroup != _firstStop}
					|| {_veh distance2D _stopPos < 10};
				if (!_isDone && {abs (speed _veh) < 1}) then {
					_veh awake true;
					_veh engineOn true;
					(driver _veh) doMove (waypointPosition [_crewGroup, _firstStop]);
				};
				_isDone
			};
		};
	};

	if (call _isLost) exitWith {};

	sleep 3; // let the last ones step clear
	_pelican animate ["cargodoor_1", 0];
	_pelican animate ["cargodoor_2", 0];
	_pelican land "NONE";
	_pelican flyInHeight _flyInHeight;

	// Straight up first. If it turns right away, its tail swings into the vehicle it brought
	private _liftOff = time;
	_pelican setVariable ["STB73_CS_LiftOff", _liftOff];
	waitUntil {
		sleep 0.2;
		call _isLost || {(getPos _pelican) select 2 > 18} || {time - _liftOff > 15}
	};
	_pelican setVariable ["STB73_CS_HoldDown", false];
	_pelican setVariable ["STB73_CS_IsLeaving", true];
	if (call _isLost) exitWith {};

	private _wpFinal = (group driver _pelican) addWaypoint [_exitPos, 0];
	_wpFinal setWaypointStatements ["true", "if isServer then {
		_veh = vehicle this;
		{
			deleteVehicleCrew _x;
			deleteVehicle _x;
		} forEach (attachedObjects _veh) + [_veh];
	};
	"];
	_wpFinal setWaypointType "MOVE";
	_wpFinal setWaypointBehaviour "CARELESS";
	_wpFinal setWaypointCombatMode "RED";
	_wpFinal setWaypointSpeed "FULL";
};

// Return
_return = if _isVehicleDrop then {
	[_crewGroup, _group1, _group2]
} else {
	[_group1, _group2]
};
_return
