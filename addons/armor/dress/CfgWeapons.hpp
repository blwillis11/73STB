class CfgWeapons {
    class ItemCore;
    class UniformItem;
    class HeadgearItem;

    class STB73_dress_enlisted: ItemCore {
        author = AUTHOR;
        scope = 2;
        scopeArsenal = 2;
        displayName = "[73] Dress Uniform";
        picture = "z\73STB\addons\armor\dress\data\icon_dress_uniform_ca.paa";
        model = "\A3\Characters_F\Common\Suitpacks\suitpack_universal_F.p3d";
        allowedSlots[] = {701, 801, 901};
        STB73_isDress = 1;    // fn_dressUpdate.sqf fills in name, rank and ribbons
        class ItemInfo: UniformItem {
            uniformModel = "-";
            uniformClass = "STB73_Dress_Soldier";
            containerClass = "Supply40";
            mass = 40;
        };
    };
    class STB73_dress_enlisted_cord: STB73_dress_enlisted {
        displayName = "[73] Dress Uniform (Cord)";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Soldier_cord";
        };
    };
    // Officers wear the same uniform, their rank decides where it shows. These two are hidden and only keep older loadouts working
    class STB73_dress_officer: STB73_dress_enlisted {
        scope = 1;
        scopeArsenal = 0;
        baseWeapon = "STB73_dress_enlisted";    // the ACE arsenal swaps this in when it loads an older loadout
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Officer";
        };
    };
    class STB73_dress_officer_cord: STB73_dress_officer {
        displayName = "[73] Dress Uniform (Cord)";
        baseWeapon = "STB73_dress_enlisted_cord";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Officer_cord";
        };
    };

    class STB73_dress_navy: STB73_dress_enlisted {
        displayName = "[73] Dress Uniform (Navy)";
        picture = "z\73STB\addons\armor\dress\data\icon_dress_navy_ca.paa";
        STB73_darkRank = 1;    // dark chevrons, white ones do not show on this jacket
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy";
        };
    };
    class STB73_dress_navy_white: STB73_dress_navy {
        displayName = "[73] Dress Uniform (Navy, White Trousers)";
        picture = "z\73STB\addons\armor\dress\data\icon_dress_navy_white_ca.paa";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy_white";
        };
    };
    class STB73_dress_navy_blue: STB73_dress_navy {
        displayName = "[73] Dress Uniform (Navy, Blue Trousers)";
        picture = "z\73STB\addons\armor\dress\data\icon_dress_navy_blue_ca.paa";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy_blue";
        };
    };

    class STB73_dress_cap: ItemCore {
        author = AUTHOR;
        scope = 2;
        scopeArsenal = 2;
        displayName = "[73] Dress Cap";    // the only cap in the arsenal, fn_dressCap.sqf swaps in the one below that fits the wearer's branch
        picture = "z\73STB\addons\armor\dress\data\icon_dress_cap_ca.paa";
        model = "z\73STB\addons\armor\dress\data\STB73_dress_cap.p3d";
        hiddenSelections[] = {"camo", "cap_badge"};
        hiddenSelectionsTextures[] = {"z\73STB\addons\armor\dress\data\dress_cap_co.paa", "z\73STB\addons\armor\dress\data\pins\pin_unsc_ca.paa"};
        class ItemInfo: HeadgearItem {
            mass = 6;
            uniformModel = "z\73STB\addons\armor\dress\data\STB73_dress_cap.p3d";
            allowedSlots[] = {801, 901, 701, 605};
            modelSides[] = {6};
            hiddenSelections[] = {"camo", "cap_badge"};
        };
    };
    // One cap for each branch, hidden because the branch in the settings picks it
    class STB73_dress_cap_marines: STB73_dress_cap {
        scope = 1;
        scopeArsenal = 0;
        baseWeapon = "STB73_dress_cap";    // what the ACE arsenal shows when it loads a loadout with this cap
        picture = "z\73STB\addons\armor\dress\data\icon_dress_cap_marines_ca.paa";
        hiddenSelectionsTextures[] = {"z\73STB\addons\armor\dress\data\dress_cap_co.paa", "z\73STB\addons\armor\dress\data\pins\pin_marines_ca.paa"};
    };
    class STB73_dress_cap_navy: STB73_dress_cap_marines {
        picture = "z\73STB\addons\armor\dress\data\icon_dress_cap_navy_ca.paa";
        hiddenSelectionsTextures[] = {"z\73STB\addons\armor\dress\data\dress_cap_co.paa", "z\73STB\addons\armor\dress\data\pins\pin_navy_ca.paa"};
    };
    class STB73_dress_cap_oni: STB73_dress_cap_marines {
        picture = "z\73STB\addons\armor\dress\data\icon_dress_cap_oni_ca.paa";
        hiddenSelectionsTextures[] = {"z\73STB\addons\armor\dress\data\dress_cap_co.paa", "z\73STB\addons\armor\dress\data\pins\pin_oni_ca.paa"};
    };
    class STB73_dress_cap_army: STB73_dress_cap_marines {
        picture = "z\73STB\addons\armor\dress\data\icon_dress_cap_army_ca.paa";
        hiddenSelectionsTextures[] = {"z\73STB\addons\armor\dress\data\dress_cap_co.paa", "z\73STB\addons\armor\dress\data\pins\pin_army_ca.paa"};
    };
    class STB73_dress_cap_airforce: STB73_dress_cap_marines {
        picture = "z\73STB\addons\armor\dress\data\icon_dress_cap_airforce_ca.paa";
        hiddenSelectionsTextures[] = {"z\73STB\addons\armor\dress\data\dress_cap_co.paa", "z\73STB\addons\armor\dress\data\pins\pin_airforce_ca.paa"};
    };
};
