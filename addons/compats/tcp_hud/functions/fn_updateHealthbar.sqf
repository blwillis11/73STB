/*
 * TCP's ACE compat sets the VISR health bar from ACE pain, but only when the
 * player is hit. This also updates it as pain falls after treatment.
 *
 * Arguments: None
 * Return: None
 */
private _unit = player;
if (!alive _unit || {_unit getVariable ["ACE_isUnconscious", false]}) exitWith {};

// Read what the bar really shows, as TCP also moves it on hits, on waking and when the VISR starts
private _bar = uiNamespace getVariable ["TCP_VISR_HEALTHBAR_CTRLGROUP", controlNull];
private _fullWidth = ctrlPosition _bar select 2;
if (_fullWidth <= 0) exitWith {};
private _shown = (ctrlPosition (_bar controlsGroupCtrl 501) select 2) / _fullWidth;

// Leave TCP's fill animation to finish first. It moves the bar once per TCP refresh rate, so wait longer than that
if (_shown != STB73_tcpHud_shownHealth) exitWith {
    STB73_tcpHud_shownHealth = _shown;
    STB73_tcpHud_barMovedTime = time;
};
if (time < STB73_tcpHud_barMovedTime + TCP_VISR_REFRESHRATE + 0.2) exitWith {};

// Pain the player feels, so painkillers count as treatment
private _pain = (_unit getVariable ["ace_medical_pain", 0]) - (_unit getVariable ["ace_medical_painSuppress", 0]);
private _health = 1 - (0 max _pain min 1);

// Skip tiny steps, but always reach a full bar
private _change = abs (_health - _shown);
if (_change < 0.02 && {_change < 0.001 || {_health < 1}}) exitWith {};

[_unit, _health] call TCP_fnc_visrHealthbarUpdate;
