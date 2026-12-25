/*
 * Finds TCP's VISR display.
 *
 * Arguments: None
 * Return: Display, displayNull while the VISR is off <DISPLAY>
 */
disableSerialization;

// TCP clears both of these when the VISR is switched off
if !(player getVariable ["TCP_VISR_ACTIVE", false]) exitWith {displayNull};
ctrlParent (uiNamespace getVariable ["TCP_VISR_HEALTHBAR_CTRLGROUP", controlNull])
