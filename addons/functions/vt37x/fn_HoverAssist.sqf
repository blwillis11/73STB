/*
	Runs every frame for the VT-37X the local player is flying. In hover, the nose stops soon after the turn or pitch keys are let go,
	instead of swinging on, so the fixed gun can be put on a target and held there. Does nothing while a key or stick is moved.
*/
private _unit = [player, remoteControlled player] select (isRemoteControlling player);
private _vic = objectParent _unit;
if (isNull _vic || {!(_vic isKindOf "STB73_VT37X_Base")} || {!local _vic} || {currentPilot _vic != _unit}) exitWith {};
if ((_vic animationSourcePhase "thrustVector") < 0.7 || {isTouchingGround _vic} || {!isEngineOn _vic}) exitWith {};

private _pressed = {
	private _sum = 0;
	{_sum = _sum + inputAction _x} forEach _this;
	_sum > 0.03
};
private _spin = angularVelocityModelSpace _vic;
private _keepPitch = [exp (-3 * diag_deltaTime), 1] select (["HeliForward", "HeliBack", "HeliCyclicForward", "HeliCyclicBack"] call _pressed);
private _keepYaw = [exp (-9 * diag_deltaTime), 1] select (["HeliRudderLeft", "HeliRudderRight"] call _pressed);
if (_keepPitch == 1 && {_keepYaw == 1}) exitWith {};
_vic setAngularVelocityModelSpace [(_spin select 0) * _keepPitch, _spin select 1, (_spin select 2) * _keepYaw];
