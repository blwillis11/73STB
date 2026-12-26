/*
	One-press swap between hover and forward flight for VTOLs that use vanilla thrust vectoring.
	Pressing again part-way reverses it. Going forward, the engines tilt down as speed builds so the aircraft does not drop.

	_this select 0: OBJECT - aircraft, flown by the local player
	_this select 1: BOOL - (optional) true: go to hover and stay there, used at engine start on the ground
*/
params ["_vic", ["_forceHover", false]];
if (!alive _vic || {!local _vic}) exitWith {};

private _running = !scriptDone (_vic getVariable ["STB73_VtolSwapScript", scriptNull]);
private _hover = if (_running) then {!(_vic getVariable ["STB73_VtolHover", false])} else {(_vic animationSourcePhase "thrustVector") <= 0.5};
if (_forceHover) then {_hover = true};
_vic setVariable ["STB73_VtolHover", _hover, true];
hint (["FORWARD FLIGHT", "HOVER MODE"] select _hover);
if (_running) exitWith {};

_vic setVariable ["STB73_VtolSwapping", true, true];
private _script = [_vic] spawn {
	params ["_vic"];
	private _unit = currentPilot _vic;
	private _end = time + 40;
	private _settled = 0;
	// manual vectoring on: the up and down steps then move the engines instead of the flaps
	if (!isAutoHoverOn _vic) then {_unit action ["VTOLVectoring", _vic]; sleep 0.15};
	while {alive _vic && {currentPilot _vic == _unit} && {isAutoHoverOn _vic} && {time < _end} && {_settled < 4}} do {
		private _now = _vic animationSourcePhase "thrustVector";
		private _goal = [0, 1] select (_vic getVariable ["STB73_VtolHover", true]);
		private _want = _goal;
		if (_goal == 0 && {!isTouchingGround _vic}) then {_want = linearConversion [60, 230, speed _vic, 0.67, 0, true]};
		if (abs (_now - _want) > 0.09) then {
			_unit action [["VectoringDown", "VectoringUp"] select (_want > _now), _vic];
		};
		_settled = [0, _settled + 1] select (abs (_now - _goal) < 0.05);
		sleep 0.1;
	};
	_vic setVariable ["STB73_VtolSwapping", false, true];
};
_vic setVariable ["STB73_VtolSwapScript", _script];		// kept on this machine only: a pilot who disconnects cannot block the next one
