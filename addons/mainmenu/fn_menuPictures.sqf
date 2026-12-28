/*
 * Fades the main menu background through RscDisplayMain >> STB73_menuPictures.
 * Called every frame by the menu's onMouseMoving and onMouseHolding, because scripts started with spawn
 * are stopped when the menu's background world loads.
 *
 * The next picture loads on the control behind, the front one fades out and then takes over the same picture.
 *
 * Arguments:
 * 0: Main menu <DISPLAY>
 */
#define IDC_PICTURE_NEXT 73001
#define IDC_PICTURE 73002
#define SHOW_TIME 8
#define LOAD_TIME 1
#define FADE_TIME 1.5

#define STEP_SHOW 0
#define STEP_LOAD 1
#define STEP_FADE 2

params ["_display"];

if (diag_tickTime < (_display getVariable ["STB73_pictureTime", 0])) exitWith {};

private _front = _display displayCtrl IDC_PICTURE;
if (!ctrlShown _front) exitWith {}; // TCP's menu is on

private _pictures = getArray (configFile >> "RscDisplayMain" >> "STB73_menuPictures");
if (_pictures isEqualTo []) exitWith {};

private _index = _display getVariable ["STB73_pictureIndex", -1];

// First call: start on a random picture
if (_index < 0) exitWith {
    _index = floor random count _pictures;
    _front ctrlSetText (_pictures select _index);
    _display setVariable ["STB73_pictureIndex", _index];
    _display setVariable ["STB73_pictureTime", diag_tickTime + SHOW_TIME];
};

switch (_display getVariable ["STB73_pictureStep", STEP_SHOW]) do {
    case STEP_SHOW: {
        _index = (_index + 1) mod count _pictures;
        (_display displayCtrl IDC_PICTURE_NEXT) ctrlSetText (_pictures select _index);
        _display setVariable ["STB73_pictureIndex", _index];
        _display setVariable ["STB73_pictureStep", STEP_LOAD];
        _display setVariable ["STB73_pictureTime", diag_tickTime + LOAD_TIME];
    };
    case STEP_LOAD: {
        _front ctrlSetFade 1;
        _front ctrlCommit FADE_TIME;
        _display setVariable ["STB73_pictureStep", STEP_FADE];
        _display setVariable ["STB73_pictureTime", diag_tickTime + FADE_TIME + 0.1];
    };
    case STEP_FADE: {
        _front ctrlSetText (_pictures select _index);
        _front ctrlSetFade 0;
        _front ctrlCommit 0;
        _display setVariable ["STB73_pictureStep", STEP_SHOW];
        _display setVariable ["STB73_pictureTime", diag_tickTime + SHOW_TIME];
    };
};
