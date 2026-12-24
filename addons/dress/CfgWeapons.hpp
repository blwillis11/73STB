class CfgWeapons {
    class ItemCore;
    class UniformItem;
    class HeadgearItem;

    class STB73_dress_enlisted: ItemCore {
        author = AUTHOR;
        scope = 2;
        scopeArsenal = 2;
        displayName = "[73] Dress Uniform (Enlisted)";
        picture = "z\73STB\addons\dress\data\icon_dress_uniform_ca.paa";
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
        displayName = "[73] Dress Uniform (Enlisted, Cord)";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Soldier_cord";
        };
    };
    class STB73_dress_officer: STB73_dress_enlisted {
        displayName = "[73] Dress Uniform (Officer)";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Officer";
        };
    };
    class STB73_dress_officer_cord: STB73_dress_officer {
        displayName = "[73] Dress Uniform (Officer, Cord)";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Officer_cord";
        };
    };

    class STB73_dress_navy: STB73_dress_enlisted {
        displayName = "[73] Dress Uniform (Navy)";
        picture = "z\73STB\addons\dress\data\icon_dress_navy_ca.paa";
        STB73_darkRank = 1;    // dark chevrons, white ones do not show on this jacket
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy";
        };
    };
    class STB73_dress_navy_cord: STB73_dress_navy {
        displayName = "[73] Dress Uniform (Navy, Cord)";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy_cord";
        };
    };
    class STB73_dress_navy_white: STB73_dress_navy {
        displayName = "[73] Dress Uniform (Navy, White Trousers)";
        picture = "z\73STB\addons\dress\data\icon_dress_navy_white_ca.paa";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy_white";
        };
    };
    class STB73_dress_navy_white_cord: STB73_dress_navy {
        displayName = "[73] Dress Uniform (Navy, White Trousers, Cord)";
        picture = "z\73STB\addons\dress\data\icon_dress_navy_white_ca.paa";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy_white_cord";
        };
    };
    class STB73_dress_navy_blue: STB73_dress_navy {
        displayName = "[73] Dress Uniform (Navy, Blue Trousers)";
        picture = "z\73STB\addons\dress\data\icon_dress_navy_blue_ca.paa";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy_blue";
        };
    };
    class STB73_dress_navy_blue_cord: STB73_dress_navy {
        displayName = "[73] Dress Uniform (Navy, Blue Trousers, Cord)";
        picture = "z\73STB\addons\dress\data\icon_dress_navy_blue_ca.paa";
        class ItemInfo: ItemInfo {
            uniformClass = "STB73_Dress_Navy_blue_cord";
        };
    };

    class STB73_dress_cap: ItemCore {
        author = AUTHOR;
        scope = 2;
        scopeArsenal = 2;
        displayName = "[73] Dress Cap";
        picture = "z\73STB\addons\dress\data\icon_dress_cap_ca.paa";
        model = "z\73STB\addons\dress\data\STB73_dress_cap.p3d";
        hiddenSelections[] = {"camo"};
        hiddenSelectionsTextures[] = {"z\73STB\addons\dress\data\dress_cap_co.paa"};
        class ItemInfo: HeadgearItem {
            mass = 6;
            uniformModel = "z\73STB\addons\dress\data\STB73_dress_cap.p3d";
            allowedSlots[] = {801, 901, 701, 605};
            modelSides[] = {6};
            hiddenSelections[] = {"camo"};
        };
    };
};
