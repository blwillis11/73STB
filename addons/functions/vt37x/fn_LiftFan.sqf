/*
	VT-37X: turns the lift fan while the engine runs and the aircraft is in, or changing to, hover mode. Runs down when either stops.
	Started for every aircraft on every machine; only the machine that owns the aircraft drives the fan.

	_this select 0: OBJECT - aircraft
*/
params ["_vic"];
private _speed = 0;
private _sent = 0;
while {alive _vic} do {
	if (local _vic) then {
		private _want = parseNumber (isEngineOn _vic && {(_vic animationSourcePhase "thrustVector") > 0.12});
		if (_want != _speed || {_want == 1 && {time - _sent > 600}}) then {
			_sent = time;
			// about two seconds to run up, four to run down
			_speed = if (_want > _speed) then {(_speed + 0.125) min _want} else {(_speed - 0.0625) max _want};
			private _now = _vic animationSourcePhase "Fan_spin_source";
			if (_speed > 0) then {_vic animateSource ["Fan_spin_source", _now + 30000, _speed]} else {_vic animateSource ["Fan_spin_source", _now + 0.1, 0.05]};
		};
	} else {
		_speed = parseNumber ((_vic animationSourcePhase "thrustVector") > 0.12 && {isEngineOn _vic});	// ready to carry on if the aircraft changes owner
	};
	sleep ([1, 0.25] select (local _vic));
};
