class STB73_M23_Gurrier: Mortar_01_base_F {
    author = AUTHOR;
    editorCategory = "STB73_STB";
    editorSubcategory = "STB73_Artillery_EdSubCat";
    scope = 2;
    scopeCurator = 2;
    side = 1;
    faction = "BLU_F";
    crew = "B_Soldier_F";
    displayName = "[73] M23 Gurrier";
    model = "\z\73STB\addons\vehicles\data\M23\stb73_m23.p3d";
    availableForSupportTypes[] = {"Artillery"};
    hiddenSelections[] = {"camo"};
    hiddenSelectionsTextures[] = {"\z\73STB\addons\vehicles\data\M23\data\gurrier_co.paa"};
    class Damage {
        tex[] = {};
        mat[] = {"z\73STB\addons\vehicles\data\M23\data\gurrier.rvmat", "z\73STB\addons\vehicles\data\M23\data\gurrier_damage.rvmat", "z\73STB\addons\vehicles\data\M23\data\gurrier_destruct.rvmat"};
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
        magazineLocation = "_target selectionPosition 'muzzle_point'";
        disassembleWeapon = "STB73_M23_Gurrier_Carry";
        disassembleTurret = "";
        desiredAmmo = 1;
        ammoLoadTime = 3;
        ammoUnloadTime = 3;
        allowFireOnLoad = 1;
    };
    class AnimationSources {
        class fold_aim {
            source = "user";
            animPeriod = 1;
            initPhase = 0.697674;
        };
        class tube_recoil {
            source = "user";
            animPeriod = 0.7;
            initPhase = 0;
        };
        class fold {
            source = "user";
            animPeriod = 2.1;
            initPhase = 0;
        };
        class petals {
            source = "user";
            animPeriod = 0.6;
            initPhase = 0;
        };
        class round_drop {
            source = "user";
            animPeriod = 0.4;
            initPhase = 1;
        };
    };
    class Turrets: Turrets {
        class MainTurret: MainTurret {
            weapons[] = {"STB73_mortar_M23"};
            magazines[] = {"STB73_1Rnd_60mm_HE"};
            minElev = -30;
            maxElev = 13;
        };
    };
};
class STB73_M23_Gurrier_AmmoBox: Box_NATO_AmmoOrd_F {
    author = AUTHOR;
    editorCategory = "STB73_STB";
    editorSubcategory = "STB73_Crates_EdSubCat";
    displayName = "[73] M23 Gurrier Supplies";
    maximumLoad = 6000;
    class TransportMagazines {
        class _xx_HE {
            magazine = "STB73_1Rnd_60mm_HE";
            count = 40;
        };
        class _xx_Smoke {
            magazine = "STB73_1Rnd_60mm_Smoke";
            count = 16;
        };
        class _xx_Illum {
            magazine = "STB73_1Rnd_60mm_Illum";
            count = 16;
        };
    };
    class TransportWeapons {
        class _xx_Carry {
            weapon = "STB73_M23_Gurrier_Carry";
            count = 1;
        };
    };
    class TransportItems {};
    class TransportBackpacks {};
};
