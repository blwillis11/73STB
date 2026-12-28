class STB73_M22_Hooligan: Mortar_01_base_F {
    author = AUTHOR;
    editorCategory = "STB73_STB";
    editorSubcategory = "STB73_Artillery_EdSubCat";
    scope = 2;
    scopeCurator = 2;
    side = 1;
    faction = "BLU_F";
    crew = "B_Soldier_F";
    displayName = "[73] M22 Hooligan";
    model = "\z\73STB\addons\vehicles\data\M22\stb73_mortar60.p3d";
    availableForSupportTypes[] = {"Artillery"};
    hiddenSelections[] = {"camo"};
    hiddenSelectionsTextures[] = {"\z\73STB\addons\vehicles\data\M22\data\hooligan_co.paa"};
    class Damage {
        tex[] = {};
        mat[] = {"z\73STB\addons\vehicles\data\M22\data\hooligan.rvmat", "z\73STB\addons\vehicles\data\M22\data\hooligan_damage.rvmat", "z\73STB\addons\vehicles\data\M22\data\hooligan_destruct.rvmat"};
    };
    class SimpleObject {
        eden = 0;
        animate[] = {};
        hide[] = {};
        verticalOffset = 0;
        verticalOffsetWorld = 0;
        init = "''";
    };
    class assembleInfo {
        primary = 0;
        base = "";
        assembleTo = "";
        dissasembleTo[] = {};
        displayName = "";
    };
    class ace_csw: ace_csw {
        enabled = 1;
        proxyWeapon = "";
        magazineLocation = "_target selectionPosition 'drum_point'";
        disassembleWeapon = "STB73_M22_Hooligan_Carry";
        disassembleTurret = "";
        desiredAmmo = 5;
        allowFireOnLoad = 0;
        ammoLoadTime = 4;
        ammoUnloadTime = 3;
    };
    class AnimationSources {
        class drum_turn {
            source = "revolving";
            weapon = "STB73_mortar_M22";
        };
        class drum_rounds {
            source = "ammo";
            weapon = "STB73_mortar_M22";
        };
        class fold {
            source = "user";
            animPeriod = 2.2;
            initPhase = 0;
        };
        class screen {
            source = "user";
            animPeriod = 0.45;
            initPhase = 0;
        };
        class drum_off {
            source = "user";
            animPeriod = 0.01;
            initPhase = 0;
        };
        class tube_recoil {
            source = "reload";
            weapon = "STB73_mortar_M22";
        };
    };
    class Turrets: Turrets {
        class MainTurret: MainTurret {
            weapons[] = {"STB73_mortar_M22"};
            magazines[] = {"STB73_5Rnd_60mm_HE_Mounted"};
            minElev = -30;
            maxElev = 13;
        };
    };
};
class STB73_M22_Hooligan_AmmoBox: Box_NATO_AmmoOrd_F {
    author = AUTHOR;
    editorCategory = "STB73_STB";
    editorSubcategory = "STB73_Crates_EdSubCat";
    displayName = "[73] M22 Hooligan Supplies";
    maximumLoad = 6000;
    class TransportMagazines {
        class _xx_HE {
            magazine = "STB73_5Rnd_60mm_HE";
            count = 8;
        };
        class _xx_Smoke {
            magazine = "STB73_5Rnd_60mm_Smoke";
            count = 4;
        };
        class _xx_Illum {
            magazine = "STB73_5Rnd_60mm_Illum";
            count = 4;
        };
    };
    class TransportWeapons {
        class _xx_Carry {
            weapon = "STB73_M22_Hooligan_Carry";
            count = 1;
        };
    };
    class TransportItems {};
    class TransportBackpacks {};
};
