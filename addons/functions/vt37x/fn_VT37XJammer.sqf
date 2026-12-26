/*
	VT-37X EW: what the jammer pods do. Started for every EW aircraft on every machine; each machine looks after its own vehicles and missiles.
	While the jammer runs:
	- enemy radars between 500 m and 4 km from the aircraft go blind. Closer than that they burn through.
	- radar-guided missiles fired at our side within 2.5 km mostly lose their target. Heat and laser seekers are not affected.
	The small turbines on the pods turn in the airflow and while the jammer runs.

	_this select 0: OBJECT - aircraft
*/
params ["_vic"];
private _range = 4000;
private _burnThrough = 500;
private _chance = 0.75;
private _jammed = [];		// [vehicle, sensor name] switched off by this machine
private _seen = [];
private _next = 0;
private _spin = -1;
private _isRadar = createHashMap;

private _release = {
	params ["_radar", "_sensor"];
	if (!isNull _radar) then {_radar enableVehicleSensor [_sensor, true]};
};

while {alive _vic} do {
	private _on = _vic getVariable ["STB73_Jammer", false];
	if (local _vic) then {
		if (_on && {!isEngineOn _vic}) then {
			_on = false;
			_vic setVariable ["STB73_Jammer", false, true];
			if (_vic getVariable ["STB73_JammerListed", false]) then {["crowsEW_main_toggleJammer", [netId _vic, false]] call CBA_fnc_serverEvent};
		};
		private _want = parseNumber (_on || {speed _vic > 60});
		if (_want != _spin) then {
			_spin = _want;
			private _now = _vic animationSourcePhase "Ram_spin_source";
			_vic animateSource ["Ram_spin_source", _now + ([0.1, 30000] select _want), [0.05, 1] select _want];
		};
	} else {_spin = -1};

	if (_on) then {
		private _side = side group effectiveCommander _vic;
		private _enemy = {
			private _other = side group effectiveCommander _this;
			_other isNotEqualTo sideUnknown && {[_side, _other] call BIS_fnc_sideIsEnemy}
		};
		if (time >= _next) then {
			_next = time + 2;
			private _near = vehicles select {local _x && {alive _x} && {crew _x isNotEqualTo []} && {(_x distance _vic) < _range} && {(_x distance _vic) > _burnThrough} && {_x call _enemy}};
			_jammed = _jammed select {
				private _keep = (_x select 0) in _near;
				if (!_keep) then {_x call _release};
				_keep
			};
			{
				private _radar = _x;
				{
					_x params ["_sensor", "_type"];
					if (_type == "ActiveRadarSensorComponent" && {!([_radar, _sensor] in _jammed)} && {((_radar isVehicleSensorEnabled _sensor) param [0, ["", false]]) select 1}) then {
						_radar enableVehicleSensor [_sensor, false];
						_jammed pushBack [_radar, _sensor];
					};
				} forEach listVehicleSensors _radar;
			} forEach _near;
			_seen = _seen select {!isNull _x};
		};
		{
			private _missile = _x;
			private _target = missileTarget _missile;
			if (local _missile && {!isNull _target} && {!(_missile in _seen)}) then {
				private _type = typeOf _missile;
				if !(_type in _isRadar) then {
					private _seekers = configFile >> "CfgAmmo" >> _type >> "Components" >> "SensorsManagerComponent" >> "Components";
					_isRadar set [_type, isClass (_seekers >> "ActiveRadarSensorComponent")];
				};
				if ((_isRadar get _type) && {!(_target call _enemy)}) then {
					_seen pushBack _missile;
					if (random 1 < _chance) then {_missile setMissileTarget objNull};
				};
			};
		} forEach (_vic nearObjects ["MissileBase", 2500]);
	} else {
		if (_jammed isNotEqualTo []) then {
			{_x call _release} forEach _jammed;
			_jammed = [];
		};
	};
	sleep ([1, 0.25] select _on);
};
{_x call _release} forEach _jammed;
