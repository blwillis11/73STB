/*
 * Fades the main menu background through RscDisplayMain >> STB73_menuPictures.
 * Runs from the onLoad of the front picture. The next picture loads on the control behind it,
 * then the front one fades out and takes over the same picture.
 *
 * Arguments:
 * 0: Front picture <CONTROL>
 */
#define IDC_PICTURE_NEXT 73001
#define IDC_PICTURE 73002
#define SHOW_TIME 8
#define LOAD_TIME 1
#define FADE_TIME 1.5

disableSerialization;
params ["_front"];

private _display = ctrlParent _front;
if (isNull _display) exitWith {};

private _pictures = getArray (configFile >> "RscDisplayMain" >> "STB73_menuPictures");
if (_pictures isEqualTo []) exitWith {};

_display setVariable ["STB73_menuPicturesScript", _thisScript];

// Loading a mission can stop this script while the menu stays open, so start it again when the player is back
if !(_display getVariable ["STB73_menuPicturesInit", false]) then {
    _display setVariable ["STB73_menuPicturesInit", true];
    {
        _display displayAddEventHandler [_x, {
            params ["_display"];
            if (scriptDone (_display getVariable ["STB73_menuPicturesScript", scriptNull])) then {
                private _script = [_display displayCtrl IDC_PICTURE] spawn compile preprocessFileLineNumbers "\z\73STB\addons\mainmenu\menuPictures.sqf";
                _display setVariable ["STB73_menuPicturesScript", _script];
            };
        }];
    } forEach ["ChildDestroyed", "MouseMoving"];
};

private _back = _display displayCtrl IDC_PICTURE_NEXT;
private _index = floor random count _pictures;

_front ctrlSetText (_pictures select _index);
_front ctrlSetFade 0;
_front ctrlCommit 0;

if (count _pictures < 2) exitWith {
    // Nothing to fade to. Wait here so the event handlers above don't keep restarting the script.
    waitUntil {uiSleep 60; isNull _display};
};

while {!isNull _display} do {
    uiSleep SHOW_TIME;
    _index = (_index + 1) mod count _pictures;
    _back ctrlSetText (_pictures select _index);
    uiSleep LOAD_TIME;

    _front ctrlSetFade 1;
    _front ctrlCommit FADE_TIME;
    uiSleep (FADE_TIME + 0.1);

    _front ctrlSetText (_pictures select _index);
    _front ctrlSetFade 0;
    _front ctrlCommit 0;
};
