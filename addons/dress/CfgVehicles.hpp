class CfgVehicles {
    class B_Soldier_base_F;

    // The wearable model. An empty texture hides that part, fn_dressUpdate.sqf fills them in.
    class STB73_Dress_Soldier: B_Soldier_base_F {
        author = AUTHOR;
        scope = 1;
        displayName = "[73] Dress Uniform";
        model = "z\73STB\addons\dress\data\STB73_dress_uniform.p3d";
        uniformClass = "STB73_dress_enlisted";
        modelSides[] = {0, 1, 2, 3};
        hiddenSelections[] = {
            "camo",
            "cord",
            "nameplate",
            "nameplate_text",
            "rank_sleeve",
            "rank_shoulder",
            "patch_left",
            "patch_right",
            "chest_badge",
            "ribbon_01",
            "ribbon_02",
            "ribbon_03",
            "ribbon_04",
            "ribbon_05",
            "ribbon_06",
            "ribbon_07",
            "ribbon_08",
            "ribbon_09",
            "ribbon_10",
            "ribbon_11",
            "ribbon_12",
            "ribbon_13",
            "ribbon_14",
            "ribbon_15",
            "ribbon_16",
            "ribbon_17",
            "ribbon_18",
            "ribbon_19",
            "ribbon_20",
            "ribbon_21"
        };
        hiddenSelectionsTextures[] = {
            "z\73STB\addons\dress\data\dress_uniform_co.paa",
            "",
            "",
            "",
            "",
            "",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\dress\data\chest_badge_ca.paa",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            ""
        };
        hiddenSelectionsMaterials[] = {};
    };
    class STB73_Dress_Soldier_cord: STB73_Dress_Soldier {
        uniformClass = "STB73_dress_enlisted_cord";
        hiddenSelectionsTextures[] = {
            "z\73STB\addons\dress\data\dress_uniform_co.paa",
            "z\73STB\addons\dress\data\dress_uniform_co.paa",
            "",
            "",
            "",
            "",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\dress\data\chest_badge_ca.paa",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            ""
        };
    };
    class STB73_Dress_Officer: STB73_Dress_Soldier {
        uniformClass = "STB73_dress_officer";
    };
    class STB73_Dress_Officer_cord: STB73_Dress_Soldier_cord {
        uniformClass = "STB73_dress_officer_cord";
    };
    // White Navy jacket. The cuff bands are part of the jacket and the same for everyone.
    class STB73_Dress_Navy: STB73_Dress_Soldier {
        displayName = "[73] Dress Uniform (Navy)";
        model = "z\73STB\addons\dress\data\STB73_dress_navy.p3d";
        uniformClass = "STB73_dress_navy";
        hiddenSelections[] = {
            "camo",
            "cord",
            "nameplate",
            "nameplate_text",
            "rank_sleeve",
            "rank_shoulder",
            "patch_left",
            "patch_right",
            "chest_badge",
            "ribbon_01",
            "ribbon_02",
            "ribbon_03",
            "ribbon_04",
            "ribbon_05",
            "ribbon_06",
            "ribbon_07",
            "ribbon_08",
            "ribbon_09",
            "ribbon_10",
            "ribbon_11",
            "ribbon_12",
            "ribbon_13",
            "ribbon_14",
            "ribbon_15",
            "ribbon_16",
            "ribbon_17",
            "ribbon_18",
            "ribbon_19",
            "ribbon_20",
            "ribbon_21",
            "collar_pin"
        };
        hiddenSelectionsTextures[] = {
            "z\73STB\addons\dress\data\dress_navy_co.paa",
            "",
            "",
            "",
            "",
            "",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\dress\data\chest_badge_ca.paa",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "z\73STB\addons\dress\data\collar_pin_ca.paa"
        };
    };
    class STB73_Dress_Navy_cord: STB73_Dress_Navy {
        uniformClass = "STB73_dress_navy_cord";
        hiddenSelectionsTextures[] = {
            "z\73STB\addons\dress\data\dress_navy_co.paa",
            "z\73STB\addons\dress\data\dress_navy_co.paa",
            "",
            "",
            "",
            "",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\armor\data\insignia\73rd_stb_insignia_co.paa",
            "z\73STB\addons\dress\data\chest_badge_ca.paa",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "z\73STB\addons\dress\data\collar_pin_ca.paa"
        };
    };
};
