/*
 * Checks if a unit can swap the Hooligan between packed and shoulder mode.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Swap to shoulder mode, false to pack it <BOOL>
 *
 * Return Value:
 * Can swap <BOOL>
 */
params ["_unit", "_toShoulder"];

private _from = ["STB73_M22_Hooligan_Shoulder", "STB73_M22_Hooligan_Carry"] select _toShoulder;

alive _unit
&& {isNull objectParent _unit}
&& {secondaryWeapon _unit == _from}
&& {!(_unit getVariable ["ace_csw_isDeploying", false])}
