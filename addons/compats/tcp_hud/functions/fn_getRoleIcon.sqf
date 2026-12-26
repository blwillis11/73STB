/*
 * Picks the base game's map symbol for a unit's role. The role is worked out in the same
 * order as DUI Squad Radar, so it follows ACE roles and weapons as they change.
 *
 * Arguments: 0: Unit <OBJECT>
 * Return: Icon path <STRING>
 */
params ["_unit"];

private _icons = "\a3\ui_f\data\map\vehicleicons\";

// Role set by a mission maker for DUI
private _duiType = _unit getVariable ["dui_unitType", ""];
if (_duiType isNotEqualTo "") exitWith {
    _icons + (switch (_duiType) do {
        case "sql";
        case "ftl": {"iconManLeader_ca.paa"};
        case "medic": {"iconManMedic_ca.paa"};
        case "engineer": {"iconManEngineer_ca.paa"};
        case "explosive_specialist": {"iconManExplosive_ca.paa"};
        case "auto_rifleman": {"iconManMG_ca.paa"};
        case "at_gunner": {"iconManAT_ca.paa"};
        default {"iconMan_ca.paa"};
    })
};

if (leader _unit isEqualTo _unit) exitWith {_icons + "iconManLeader_ca.paa"};

private _weapons = configFile >> "CfgWeapons";
private _weaponIcon = "";
// Some machine guns, like TCP's M731, have no UIPicture, so check their class name too (but not SMGs)
if (getText (_weapons >> primaryWeapon _unit >> "UIPicture") == "\a3\weapons_f\data\ui\icon_mg_ca.paa"
    || {primaryWeapon _unit regexMatch "(.*_)?[lmhg]mg_.*/i"}) then {
    _weaponIcon = "iconManMG_ca.paa";
} else {
    if (getText (_weapons >> secondaryWeapon _unit >> "UIPicture") == "\a3\weapons_f\data\ui\icon_at_ca.paa") then {
        _weaponIcon = "iconManAT_ca.paa";
    };
};

// DUI has a setting that puts weapons ahead of the roles below
if (_weaponIcon != "" && {(missionNamespace getVariable ["diwako_dui_radar_icon_priority_setting", 1]) isEqualTo 0}) exitWith {
    _icons + _weaponIcon
};

private _medic = _unit getUnitTrait "medic";
if (missionNamespace getVariable ["diwako_dui_radar_ace_medic", true]) then {
    _medic = (_unit getVariable ["ace_medical_medicClass", parseNumber _medic]) > 0;
};
if (_medic) exitWith {_icons + "iconManMedic_ca.paa"};

// ACE stores these as true or false, or as a number
if !((_unit getVariable ["ACE_isEngineer", _unit getUnitTrait "engineer"]) in [0, false]) exitWith {
    _icons + "iconManEngineer_ca.paa"
};
if ((_unit getVariable ["ACE_isEOD", _unit getUnitTrait "explosiveSpecialist"]) in [1, true]) exitWith {
    _icons + "iconManExplosive_ca.paa"
};

if (_weaponIcon != "") exitWith {_icons + _weaponIcon};
_icons + "iconMan_ca.paa"
