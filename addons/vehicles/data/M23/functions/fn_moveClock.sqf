/*
 * How far our move has got, in seconds of the move. The mortar and the round are drawn by this, so they stay in the hands
 * even when Arma starts the move a moment late.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Seconds of the move there should have been by now, used when the soldier does not play our move <NUMBER>
 *
 * Return Value:
 * Seconds <NUMBER>
 */
params ["_unit", "_expected"];
if ((animationState _unit) find "stb73_m23_" == 0) then {
    private _played = moveTime _unit;
    if (abs (_played - _expected) < 0.5) then { _expected = _played; };
};
_expected - STB73_M23_lag
