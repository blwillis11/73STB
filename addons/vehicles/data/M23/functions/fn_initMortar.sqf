/*
 * Runs on every machine when a mortar appears.
 *
 * Arguments:
 * 0: Mortar <OBJECT>
 */
params ["_mortar"];

// It appears right against the soldier who sets it up, where our move drew it. Without this, that bump can wreck it
if (local _mortar) then {
    { deleteVehicle _x; } forEach (missionNamespace getVariable ["STB73_M23_drawn", []]);
    STB73_M23_drawn = [];
    _mortar allowDamage false;
    if (!isNull player) then { _mortar disableCollisionWith player; };
    [{
        // ACE looks after its placing preview itself
        if (isNull _this || {_this isEqualTo (missionNamespace getVariable ["ace_csw_tripodPreviewObject", objNull])}) exitWith {};
        if (!isNull player) then { _this enableCollisionWith player; };
        _this allowDamage true;
    }, _mortar, 2] call CBA_fnc_waitAndExecute;
};

// Kick back at once, then slide forward
_mortar addEventHandler ["Fired", {
    params ["_mortar"];
    if !(_mortar turretLocal [0]) exitWith {};
    _mortar animateSource ["tube_recoil", 1, true];
    [{ if (alive _this) then { _this animateSource ["tube_recoil", 0]; }; }, _mortar] call CBA_fnc_execNextFrame;
}];

[{
    params ["_mortar"];
    if (isNull _mortar) exitWith {};

    // ACE's placing preview: remember where it stands, so our set-up move can play in the same spot
    if (_mortar isEqualTo (missionNamespace getVariable ["ace_csw_tripodPreviewObject", objNull])) exitWith {
        // ACE holds it 1.5 m out. Our move reaches 0.8 m, so hold it there. Raising and turning still work as in ACE
        private _holder = attachedTo _mortar;
        if (!isNull _holder) then { _mortar attachTo [_holder, [0, 0.8, 1]]; };
        [{
            params ["_mortar", "_handle"];
            if (isNull _mortar) exitWith { _handle call CBA_fnc_removePerFrameHandler; };
            STB73_M23_lastPreview = [getPosASL _mortar, vectorDir _mortar, vectorUp _mortar, CBA_missionTime];
        }, 0, _mortar] call CBA_fnc_addPerFrameHandler;
    };

    // Once per game: ACE's own pick up action, same name and place, that also folds the mortar while the bar runs
    if (!hasInterface || {missionNamespace getVariable ["STB73_M23_actionAdded", false]}) exitWith {};
    STB73_M23_actionAdded = true;
    [{ "STB73_M23_Gurrier" in (missionNamespace getVariable ["ace_csw_initializedStaticTypes", []]) }, {
        private _path = ["ACE_MainActions", "ace_csw"];
        ["STB73_M23_Gurrier", 0, _path + ["ace_csw_disassemble"]] call ace_interact_menu_fnc_removeActionFromClass;
        private _action = [
            "STB73_M23_packUp", localize "STR_ACE_CSW_DisassembleCSW_displayName", "",
            { _this call STB73_M23_fnc_packUp }, { _this call ace_csw_fnc_assemble_canPickupWeapon }
        ] call ace_interact_menu_fnc_createAction;
        ["STB73_M23_Gurrier", 0, _path, _action] call ace_interact_menu_fnc_addActionToClass;

        // The same for loading and unloading: ACE's own entries and functions, with our moves started alongside
        ["STB73_M23_Gurrier", 0, ["ace_csw_magazine"]] call ace_interact_menu_fnc_removeActionFromClass;
        private _children = {
            private _load = call ace_csw_fnc_getLoadActions;
            private _unload = call ace_csw_fnc_getUnloadActions;
            { STB73_M23_aceLoad = _x select 0 select 3; (_x select 0) set [3, { [_this, true] call STB73_M23_fnc_loadWork }]; } forEach _load;
            { STB73_M23_aceUnload = _x select 0 select 3; (_x select 0) set [3, { [_this, false] call STB73_M23_fnc_loadWork }]; } forEach _unload;
            _load + _unload
        };
        private _canHandle = {
            if ((ace_csw_ammoHandling == 0) && {!([false, true, true, ace_csw_defaultAssemblyMode] select (_target getVariable ["ace_csw_assemblyMode", 3]))}) exitWith { false };
            [_player, _target, ["isNotSwimming", "isNotSitting"]] call ace_common_fnc_canInteractWith
        };
        private _rounds = [
            "ace_csw_magazine", localize "STR_ACE_CSW_AmmoHandling_displayName", "", {}, _canHandle, _children, [],
            { _target selectionPosition "muzzle_point" }, 4
        ] call ace_interact_menu_fnc_createAction;
        private _roundPath = ["STB73_M23_Gurrier", 0, [], _rounds] call ace_interact_menu_fnc_addActionToClass;
        if (["ace_reload"] call ace_common_fnc_isModLoaded) then {
            private _check = ["ace_csw_checkAmmo", localize "STR_ACE_Reload_checkAmmo", "", ace_reload_fnc_checkAmmo, ace_reload_fnc_canCheckAmmo] call ace_interact_menu_fnc_createAction;
            ["STB73_M23_Gurrier", 0, _roundPath, _check] call ace_interact_menu_fnc_addActionToClass;
        };
    }, [], 30, { STB73_M23_actionAdded = false; }] call CBA_fnc_waitUntilAndExecute;
}, [_mortar]] call CBA_fnc_execNextFrame;
