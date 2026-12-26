/*
	Feeds the VT-37X cockpit screens while the local player sits in the aircraft. Slot numbers match ui_live.py / VT37X_mfd.hpp.

	_this select 0: OBJECT - aircraft
*/
params ["_vic"];
if (!hasInterface || {_vic getVariable ["STB73_VT37X_Displays", false]}) exitWith {};
_vic setVariable ["STB73_VT37X_Displays", true];
_vic addEventHandler ["IncomingMissile", {(_this select 0) setVariable ["STB73_MissileTime", time]}];

[_vic] spawn {
	params ["_vic"];
	private _me = {[player, remoteControlled player] select (isRemoteControlling player)};
	private _u = {if ((_vals getOrDefault [_this select 0, ""]) isNotEqualTo (_this#1)) then {_vals set _this; _vic setUserMFDValue _this}};
	private _t = {if ((_txts getOrDefault [_this select 0, 0]) isNotEqualTo (_this#1)) then {_txts set _this; _vic setUserMFDText _this}};
	// the single-seat CAS version has no turret: its gun is fixed and belongs to the pilot
	private _fixed = allTurrets _vic isEqualTo [];
	// the CAP version's gun is fixed too, its back seat turns the search ball on the nose instead: that is what the camera and the angles follow
	private _cap = "STB73_VT37X_Gun20" in (_vic weaponsTurret [-1]);
	private _gunName = ["gatling_30mm_VTOL_02", "Gatling_30mm_Plane_CAS_01_F"] select _fixed;
	// world direction of the gun, or of the search ball: that one has no barrel, so it is read from two points on the model
	private _look = if (_cap) then {{
		params ["_vic"];
		(_vic modelToWorldVisualWorld (_vic selectionPosition ["Cannon_barrel_beg", "Memory"])) vectorFromTo (_vic modelToWorldVisualWorld (_vic selectionPosition ["Cannon_barrel_end", "Memory"]))
	}} else {{
		params ["_vic", "_gunName"];
		_vic weaponDirection _gunName
	}};
	// the EW version shows its jammers in the rows of the stores it does not carry
	private _ew = isClass ((configOf _vic) >> "UserActions" >> "STB73_VT37X_JammerOn");
	private _emp = "WNZ_EMP_DAGR" in (_vic weaponsTurret [-1]);
	private _stores = [["_30mm_", [500, 1000] select _fixed], [["80mm_rockets", "EMPDAGR"] select _emp, 38], ["scalpel", 8], ["AAA_missiles", 4], ["2Rnd_Bombs", 2], ["CMFlare", 168]];
	if (_cap) then {_stores = [["600Rnd_20mm", 600], ["6Rnd_LRM", 6], ["AAA_missiles", 4], ["-", 1], ["-", 1], ["CMFlare", 168]]};
	private _weapons = createHashMapFromArray [["STB73_VT37X_Gun20", [0, "CANNON 20 MM"]], ["STB73_VT37X_LRM", [1, "LONG-RANGE MISSILES"]], ["gatling_30mm_VTOL_02", [0, "CANNON 30 MM"]], ["Gatling_30mm_Plane_CAS_01_F", [0, "CANNON 30 MM"]], ["rockets_Skyfire", [1, "ROCKETS"]], ["WNZ_EMP_DAGR", [1, "EMP ROCKETS"]], ["missiles_SCALPEL", [2, "ANTI-TANK MISSILES"]], ["missiles_ASRAAM", [[3, "AIR-TO-AIR MISSILES"], [2, "SHORT-RANGE MISSILES"]] select _cap], ["STB73_VT37X_Bombs", [4, "GUIDED BOMBS"]], ["CMFlareLauncher", [5, "FLARES"]], ["Laserdesignator_mounted", [9, "LASER"]], ["Laserdesignator_pilotCamera", [9, "LASER"]]];

	while {!isNull _vic} do {
		waitUntil {sleep 0.5; isNull _vic || {alive _vic && {(call _me) in _vic}}};
		if (isNull _vic) exitWith {};
		private _vals = createHashMap;
		private _txts = createHashMap;
		// live thermal picture along the gun, only drawn while looking around the cockpit
		private _cam = "camera" camCreate [0, 0, 0];
		_cam camSetFov 0.2;
		_cam camCommit 0;
		private _camOn = false;
		// horizon and gun camera every frame, everything else ten times a second
		private _frame = addMissionEventHandler ["EachFrame", {
			_thisArgs params ["_vic", "_cam", "_gunName", "_look"];
			if (isNull _vic) exitWith {};
			private _gun = [_vic, _gunName] call _look;
			_cam setPosWorld ((_vic modelToWorldVisualWorld (_vic selectionPosition ["Cannon_pip_pos", "Memory"])) vectorAdd (_gun vectorMultiply 0.6));
			_cam setVectorDirAndUp [_gun, vectorNormalized ((_gun vectorCrossProduct vectorUpVisual _vic) vectorCrossProduct _gun)];
			private _up = vectorUpVisual _vic;
			private _side = (vectorDirVisual _vic) vectorCrossProduct _up;
			private _pitch = asin ((((vectorDirVisual _vic) select 2) max -1) min 1) / 60;
			private _bank = (-(_side select 2)) atan2 (_up select 2);
			_vic setUserMFDValue [47, ((_pitch * sin _bank) max -1) min 1];
			_vic setUserMFDValue [48, ((_pitch * cos _bank) max -1) min 1];
		}, [_vic, _cam, _gunName, _look]];
		// moving map on the pilot's GPS screen, drawn on this machine only
		private _gps = format ["stb73_gps_%1", floor random 1e6];
		private _pilot = (call _me) in [driver _vic];
		if (_pilot) then {_vic setObjectTexture [5, format ["#(rgb,1024,1024,1)ui(""STB73_VT37X_GPS"",""%1"")", _gps]]};
		private _slow = 0;
		private _burn = [time, fuel _vic, "-- MIN"];
		private _lastVel = velocity _vic;
		private _lastTime = time;
		private _g = 1;

		while {alive _vic && {(call _me) in _vic} && {_pilot isEqualTo ((call _me) in [driver _vic])}} do {
			if ((cameraView == "INTERNAL") isNotEqualTo _camOn) then {
				_camOn = !_camOn;
				if (_camOn) then {
					_cam cameraEffect ["INTERNAL", "BACK", "rendertarget0"];
					"rendertarget0" setPiPEffect [2];
				} else {
					_cam cameraEffect ["TERMINATE", "BACK", "rendertarget0"];
				};
			};
			private _speed = speed _vic;
			private _tilt = ((_vic animationSourcePhase "thrustVector") max 0) min 1;
			private _gear = 1 - (_vic animationSourcePhase "gear");
			private _agl = (getPosATL _vic select 2) min (getPosASL _vic select 2);
			private _vel = velocity _vic;
			private _dt = time - _lastTime;
			if (_dt > 0.05) then {
				private _acc = (_vel vectorDiff _lastVel) vectorMultiply (1 / _dt);
				_g = _g * 0.7 + 0.3 * ((((_acc vectorAdd [0, 0, 9.81]) vectorDotProduct vectorUp _vic)) / 9.81);
				_lastVel = _vel;
				_lastTime = time;
			};
			private _aim = _vic vectorWorldToModel ([_vic, _gunName] call _look);
			private _turn = (_aim select 0) atan2 (_aim select 1);
			private _elev = asin (((_aim select 2) max -1) min 1);
			private _boost = _vic getVariable ["STB73_VT37X_Boost", 0];
			if ((call _me) == currentPilot _vic) then {
				// in forward flight the brakes let go at 180 km/h, below that the wings stop carrying; in hover they work down to 50
				if (_vic getVariable ["STB73_Airbrakes_Active", false] && {_tilt < 0.5} && {_speed < 180} && {!isTouchingGround _vic}) then {
					_vic setVariable ["STB73_Airbrakes_Active", false];
					if (!isNil "STB73_ThrustersEH") then {
						removeMissionEventHandler ["EachFrame", STB73_ThrustersEH];
						STB73_ThrustersEH = nil;
					};
					hint "AIR BRAKES OFF, TOO SLOW FOR FORWARD FLIGHT";
				};
				// the thruster scripts only set their flags on the pilot's machine: share the result and move the brake panels
				private _new = switch (true) do {
					case (_vic getVariable ["STB73_Airbrakes_Active", false]): {3};
					case (_vic getVariable ["STB73_Afterburners_Engaged", false]): {2};
					case (_vic getVariable ["STB73_Thrusters_Engaged", false]): {1};
					default {0};
				};
				if (_new != _boost) then {
					_vic setVariable ["STB73_VT37X_Boost", _new, true];
					_vic animateSource ["Airbrake73_source", parseNumber (_new == 3)];
					_boost = _new;
				};
			};

			[4, (airplaneThrottle _vic max 0) min 1] call _u;
			[5, _tilt] call _u;
			[12, parseNumber (_tilt > 0.5)] call _u;
			[13, parseNumber !(isAutoHoverOn _vic)] call _u;
			[14, [0, _boost] select (_boost in [1, 2])] call _u;
			[15, parseNumber (_boost == 3)] call _u;
			[16, _gear] call _u;
			[17, parseNumber (isCollisionLightOn _vic || isLightOn _vic)] call _u;
			[18, parseNumber (isEngineOn _vic)] call _u;
			[58, _turn] call _u;
			[60, _elev] call _u;
			[0, switch (true) do {case (_vic getVariable ["STB73_VtolSwapping", false]): {"SWITCHING"}; case (_tilt > 0.95): {"HOVER"}; case (_tilt < 0.05): {"FORWARD"}; default {"TILTING"}}] call _t;
			[1, switch (true) do {case (_gear > 0.95): {"DOWN"}; case (_gear < 0.05): {"UP"}; default {"MOVING"}}] call _t;
			[2, ["OFF", "RUNNING"] select isEngineOn _vic] call _t;
			[5, ["CLOSED", "OPEN"] select (_tilt > 0.25)] call _t;
			[6, format ["%1 DEG", round (_tilt * 90)]] call _t;
			[8, ["OFF", "FORWARD THRUSTERS", "AFTERBURNERS", "AIR BRAKES"] select _boost] call _t;
			[25, (_g toFixed 1)] call _t;
			[26, if (_speed > 40) then {private _m = velocityModelSpace _vic; format ["%1", round (-(_m select 2) atan2 (_m select 1))]} else {"--"}] call _t;
			[27, str round abs _speed] call _t;
			[28, str round ([getPosASL _vic select 2, _agl] select (_agl < 500))] call _t;
			[29, ["SEA", "GROUND"] select (_agl < 500)] call _t;
			[24, format ["%1", round ((getDir _vic + _turn + 360) % 360)]] call _t;
			[30, format ["%1", round _turn]] call _t;
			[31, format ["%1", round _elev]] call _t;

			// contacts and waypoint, heading up
			private _contacts = (getSensorTargets _vic) select {!isNull (_x select 0)};
			if (count _contacts > 8) then {_contacts = ([_contacts, [], {_vic distance2D (_x select 0)}, "ASCEND"] call BIS_fnc_sortBy) select [0, 8]};
			// Arma only fills the sensor list for the pilot: share it with a player gunner once a second
			if (_pilot) then {
				if (_slow % 10 == 0 && {isPlayer [gunner _vic]}) then {
					private _share = _contacts apply {[_x select 0, "", _x select 2]};
					if (_share isNotEqualTo (_vic getVariable ["STB73_VT37X_Contacts", []])) then {_vic setVariable ["STB73_VT37X_Contacts", _share, true]};
				};
			} else {
				if (_contacts isEqualTo []) then {_contacts = (_vic getVariable ["STB73_VT37X_Contacts", []]) select {!isNull (_x select 0)}};
			};
			private _range = 1000;
			if (_pilot) then {
				_range = switch (true) do {case (_speed < 150): {1000}; case (_speed < 450): {2000}; default {[4000, 8000] select _cap}};
				private _map = (findDisplay _gps) displayCtrl 101;
				if (!isNull _map) then {
					_map ctrlMapAnimAdd [0, 2 * _range / worldSize, getPosVisual _vic];
					ctrlMapAnimCommit _map;
					if (_slow % 2 == 0) then {displayUpdate findDisplay _gps};
				};
			} else {
				private _far = 1500;
				{_far = _far max (_vic distance2D (_x select 0))} forEach _contacts;
				_range = switch (true) do {case (_far < 1950): {2000}; case (_far < 3900): {4000}; case (_far < 7800): {8000}; default {16000}};
			};
			// the GPS is north up like the map, the gunner's picture is nose up
			private _dir = [getDirVisual _vic, 0] select _pilot;
			private _plot = {
				params ["_pos", "_slot"];
				private _a = (_vic getDir _pos) - _dir;
				private _r = ((_vic distance2D _pos) / _range) min 1;
				[_slot, _r * sin _a] call _u;
				[_slot + 1, -_r * cos _a] call _u;
			};
			for "_i" from 0 to 7 do {
				if (_i < count _contacts) then {
					(_contacts select _i) params ["_obj", "", "_side"];
					[_obj, 20 + 2 * _i] call _plot;
					[36 + _i, switch (toLower _side) do {case "enemy": {1}; case "friendly": {2}; case "destroyed": {0}; default {3}}] call _u;
				} else {[36 + _i, 0] call _u};
			};
			[11, format ["RADIUS %1 KM", _range / 1000]] call _t;
			private _wp = customWaypointPosition;
			if (_wp isEqualTo [] && {currentWaypoint group (call _me) < count waypoints group (call _me)}) then {_wp = waypointPosition [group (call _me), currentWaypoint group (call _me)]};
			if (_wp isEqualTo [] || {_wp isEqualTo [0, 0, 0]}) then {
				[46, 0] call _u;
				[10, "NONE"] call _t;
			} else {
				[46, 1] call _u;
				[_wp, 44] call _plot;
				[10, format ["%1 KM  %2", ((_vic distance2D _wp) / 1000) toFixed 1, round (_vic getDir _wp)]] call _t;
			};

			// slower things, twice a second
			_slow = _slow + 1;
			if (_slow % 5 == 1) then {
				private _health = {
					private _d = _vic getHitPointDamage _this;
					1 - ([_d, 0] select (isNil "_d" || {_d < 0}))
				};
				private _hull = (1 - damage _vic) min ("HitHull" call _health);
				private _left = "HitEngine" call _health;
				private _right = "HitEngine2" call _health;
				{[_x select 0, _x select 1] call _u} forEach [[6, _left], [7, _right], [8, _hull], [9, "HitAvionics" call _health], [10, "HitFuel" call _health], [11, ("HitGlass1" call _health) min ("HitGlass2" call _health)], [19, fuel _vic]];
				private _mags = magazinesAllTurrets _vic;
				{
					_x params ["_name", "_max"];
					private _n = 0;
					{if (_name in (_x select 0)) then {_n = _n + (_x select 2)}} forEach _mags;
					[50 + _forEachIndex, (_n / _max) min 1] call _u;
					[12 + _forEachIndex, str _n] call _t;
				} forEach _stores;
				private _jam = _ew && {_vic getVariable ["STB73_Jammer", false]};
				if (_ew) then {
					private _drones = _jam && {!isNil "crowsEW_main_jamMap"} && {(crowsEW_main_jamMap getOrDefault [netId _vic, []]) param [3, false]};	// that mod only jams in multiplayer
					[52, parseNumber _jam] call _u;
					[14, ["OFF", "ON"] select _jam] call _t;
					[54, parseNumber _drones] call _u;
					[16, ["OFF", "ON"] select _drones] call _t;
				};
				if (_cap) then {
					// radar and number of contacts take the rows of the stores it does not carry
					private _radar = isVehicleRadarOn _vic;
					[53, parseNumber _radar] call _u;
					[15, ["OFF", "ON"] select _radar] call _t;
					[54, (count _contacts) / 8] call _u;
					[16, str count _contacts] call _t;
				};
				[22, ["GUN CAMERA", "SEARCH CAMERA"] select _cap] call _t;
				(_weapons getOrDefault [_vic currentWeaponTurret [-1], [9, "NONE"]]) params ["_i", "_name"];
				[56, _i] call _u;
				[18, _name] call _t;
				(_weapons getOrDefault [_vic currentWeaponTurret [0], [9, "NONE"]]) params ["_i", "_name"];
				[59, _i] call _u;
				[19, _name] call _t;
				private _locked = _vic getVariable ["STB73_SightLocked", false];		// sent by the gunner: the lock itself is only known on their machine
				[57, parseNumber _locked] call _u;
				[20, if (_fixed) then {"FIXED AHEAD"} else {["FREE", "LOCKED ON SPOT"] select _locked}] call _t;
				private _from = _vic modelToWorldWorld (_vic selectionPosition ["Cannon_pip_pos", "Memory"]);
				private _hit = lineIntersectsSurfaces [_from, _from vectorAdd (([_vic, _gunName] call _look) vectorMultiply 5000), _vic];
				[21, if (_hit isEqualTo []) then {"----"} else {format ["%1 M", round (_from vectorDistance (_hit select 0 select 0))]}] call _t;
				[3, [dayTime, "HH:MM:SS"] call BIS_fnc_timeToString] call _t;
				[9, mapGridPosition _vic] call _t;
				if (time - (_burn select 0) > 10) then {
					private _rate = ((_burn select 1) - fuel _vic) / (time - (_burn select 0));
					_burn = [time, fuel _vic, if (_rate > 0) then {format ["%1 MIN", round ((fuel _vic / _rate / 60) min 999)]} else {"-- MIN"}];
				};
				[7, _burn select 2] call _t;
				([
					[0, "ALL NORMAL"],
					[1, "LOW FUEL"],
					[1, "GEAR IS UP"],
					[1, "ENGINE DAMAGE"],
					[2, "HULL CRITICAL"],
					[2, "MISSILE INCOMING"],
					[0, "JAMMING"]
				] select (switch (true) do {
					case (time - (_vic getVariable ["STB73_MissileTime", -99]) < 6): {5};
					case (_hull < 0.4): {4};
					case (_left min _right < 0.7): {3};
					case (_gear < 0.05 && {_agl < 12} && {_speed < 150} && {_vel select 2 < -0.3}): {2};
					case (fuel _vic < 0.15): {1};
					case _jam: {6};
					default {0};
				})) params ["_level", "_warn"];
				[49, _level] call _u;
				[4, _warn] call _t;
				// colour and label on the gunner's sight
				{
					private _c = _x displayCtrl 73137;
					if (!isNull _c) then {
						(_x displayCtrl 170) ctrlShow (cameraView == "GUNNER");
						_c ctrlSetText (["", "LOCKED"] select _locked);
						private _colour = [[1, 1, 1, 0.8], [0.35, 1, 0.5, 0.9]] select _locked;
						{(ctrlParent _c displayCtrl _x) ctrlSetBackgroundColor _colour} forEach [73141, 73142, 73143, 73144, 73145];
					};
				} forEach ((uiNamespace getVariable ["IGUI_displays", []]) select {!isNull _x});
			};
			sleep 0.1;
		};
		removeMissionEventHandler ["EachFrame", _frame];
		_cam cameraEffect ["TERMINATE", "BACK", "rendertarget0"];
		camDestroy _cam;
		if (_pilot) then {_vic setObjectTexture [5, "#(argb,8,8,3)color(0.01,0.04,0.05,1,CO)"]};
	};
};
