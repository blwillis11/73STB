/*
 * Runs when a mortar appears on a player's machine.
 *
 * Arguments:
 * 0: Mortar <OBJECT>
 */
params ["_mortar"];

// It appears right in front of the soldier and inside the one our setup move draws. Without this, that bump can wreck it
if (local _mortar) then {
    { deleteVehicle _x; } forEach (missionNamespace getVariable ["STB73_drawnMortars", []]);
    STB73_drawnMortars = [];
    _mortar allowDamage false;
    if (!isNull player) then { _mortar disableCollisionWith player; };
    [{
        // ACE looks after its placing preview itself
        if (isNull _this || {_this isEqualTo (missionNamespace getVariable ["ace_csw_tripodPreviewObject", objNull])}) exitWith {};
        if (!isNull player) then { _this enableCollisionWith player; };
        _this allowDamage true;
    }, _mortar, 2] call CBA_fnc_waitAndExecute;
};

[{
    params ["_mortar"];
    if (isNull _mortar) exitWith {};


    // ACE's placing preview: remember where it is, so the setup animation can play in the same spot
    if (_mortar isEqualTo (missionNamespace getVariable ["ace_csw_tripodPreviewObject", objNull])) exitWith {
        // ACE holds it 1.5 m out. Our setup move reaches 0.8 m, so hold it there. Raising and turning still work as in ACE
        private _holder = attachedTo _mortar;
        if (!isNull _holder) then { _mortar attachTo [_holder, [0, 0.8, 1]]; };
        [{
            params ["_mortar", "_handle"];
            if (isNull _mortar) exitWith { _handle call CBA_fnc_removePerFrameHandler; };
            STB73_lastPreview = [getPosASL _mortar, vectorDir _mortar, vectorUp _mortar, CBA_missionTime];
        }, 0, _mortar] call CBA_fnc_addPerFrameHandler;
    };

    // The drum only shows while one is fitted. A spent drum stays on until it is unloaded. Looked after where the mortar is local
    [{
        params ["_args", "_handle"];
        _args params ["_mortar", "_new"];
        if (isNull _mortar) exitWith { _handle call CBA_fnc_removePerFrameHandler; };
        if (!local _mortar || {_mortar getVariable ["STB73_packing", false]}) exitWith {};
        // Set down by a soldier it comes with a drum that ACE takes out a moment later: keep that one hidden.
        // Not currentMagazineTurret, which is empty while nobody sits at the mortar
        private _off = parseNumber ((_mortar magazinesTurret [[0], true]) isEqualTo [] || {CBA_missionTime < _new});
        if (abs ((_mortar animationSourcePhase "drum_off") - _off) > 0.5) then { _mortar animateSource ["drum_off", _off, true]; };
    }, 0.2, [_mortar, CBA_missionTime + ([0, 4] select (_mortar getVariable ["ace_csw_assemblyMode", 3] isEqualTo 2))]] call CBA_fnc_addPerFrameHandler;
    if (!hasInterface) exitWith {};

    // Once per game: replace ACE's own pick up action with one that also folds the mortar. Same name, same place, same ACE function.
    if (missionNamespace getVariable ["STB73_packActionAdded", false]) exitWith {};
    STB73_packActionAdded = true;
    [{ "STB73_M22_Hooligan" in (missionNamespace getVariable ["ace_csw_initializedStaticTypes", []]) }, {
        private _path = ["ACE_MainActions", "ace_csw"];
        ["STB73_M22_Hooligan", 0, _path + ["ace_csw_disassemble"]] call ace_interact_menu_fnc_removeActionFromClass;
        private _action = [
            "STB73_packUp", localize "STR_ACE_CSW_DisassembleCSW_displayName", "",
            { _this call STB73_fnc_packUp }, { _this call ace_csw_fnc_assemble_canPickupWeapon }
        ] call ace_interact_menu_fnc_createAction;
        ["STB73_M22_Hooligan", 0, _path, _action] call ace_interact_menu_fnc_addActionToClass;

        // The same for loading and unloading: ACE's own entries and functions, with our moves started alongside
        ["STB73_M22_Hooligan", 0, ["ace_csw_magazine"]] call ace_interact_menu_fnc_removeActionFromClass;
        private _children = {
            private _load = call ace_csw_fnc_getLoadActions;
            private _unload = call ace_csw_fnc_getUnloadActions;
            { STB73_aceLoad = _x select 0 select 3; (_x select 0) set [3, { [_this, true] call STB73_fnc_drumWork }]; } forEach _load;
            { STB73_aceUnload = _x select 0 select 3; (_x select 0) set [3, { [_this, false] call STB73_fnc_drumWork }]; } forEach _unload;
            _load + _unload
        };
        private _canHandle = {
            if ((ace_csw_ammoHandling == 0) && {!([false, true, true, ace_csw_defaultAssemblyMode] select (_target getVariable ["ace_csw_assemblyMode", 3]))}) exitWith { false };
            [_player, _target, ["isNotSwimming", "isNotSitting"]] call ace_common_fnc_canInteractWith
        };
        private _drums = [
            "ace_csw_magazine", localize "STR_ACE_CSW_AmmoHandling_displayName", "", {}, _canHandle, _children, [],
            { _target selectionPosition "drum_point" }, 4
        ] call ace_interact_menu_fnc_createAction;
        private _drumPath = ["STB73_M22_Hooligan", 0, [], _drums] call ace_interact_menu_fnc_addActionToClass;
        if (["ace_reload"] call ace_common_fnc_isModLoaded) then {
            private _check = ["ace_csw_checkAmmo", localize "STR_ACE_Reload_checkAmmo", "", ace_reload_fnc_checkAmmo, ace_reload_fnc_canCheckAmmo] call ace_interact_menu_fnc_createAction;
            ["STB73_M22_Hooligan", 0, _drumPath, _check] call ace_interact_menu_fnc_addActionToClass;
        };
    }, [], 30, { STB73_packActionAdded = false; }] call CBA_fnc_waitUntilAndExecute;
}, [_mortar]] call CBA_fnc_execNextFrame;
