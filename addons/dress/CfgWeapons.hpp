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
        STB73_rankSelection = "rank_sleeve";    // where fn_dressUpdate.sqf puts the rank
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
        STB73_rankSelection = "rank_shoulder";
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
