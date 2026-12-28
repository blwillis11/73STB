class STB73_mortar_M23: mortar_82mm {
    author = AUTHOR;
    displayName = "M23 Gurrier";
    magazines[] = {"STB73_1Rnd_60mm_HE", "STB73_1Rnd_60mm_Smoke", "STB73_1Rnd_60mm_Illum"};
    magazineWell[] = {};
    reloadTime = 0.8;
    magazineReloadTime = 0.6;
    reloadSound[] = {"", 1, 1};
    reloadMagazineSound[] = {"", 1, 1};
    modes[] = {"Single1", "Single2", "Single3", "Burst1", "Burst2", "Burst3"};
    class Single1: Single1 {
        burst = 1;
        reloadTime = 0.8;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M23\sounds\m23_fire.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Single2: Single2 {
        burst = 1;
        reloadTime = 0.8;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M23\sounds\m23_fire.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Single3: Single3 {
        burst = 1;
        reloadTime = 0.8;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M23\sounds\m23_fire.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Burst1: Burst1 {
        burst = 1;
        reloadTime = 0.8;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M23\sounds\m23_fire.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Burst2: Burst2 {
        burst = 1;
        reloadTime = 0.8;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M23\sounds\m23_fire.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Burst3: Burst3 {
        burst = 1;
        reloadTime = 0.8;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M23\sounds\m23_fire.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
};
class STB73_M23_Gurrier_Carry: Launcher_Base_F {
    author = AUTHOR;
    scope = 2;
    displayName = "[73] M23 Gurrier (Folded)";
    descriptionShort = "60 mm single-shot mortar.<br/>Deploy with ACE self interaction.";
    model = "\z\73STB\addons\vehicles\data\M23\stb73_m23_carry.p3d";
    hiddenSelections[] = {"camo"};
    hiddenSelectionsTextures[] = {"\z\73STB\addons\vehicles\data\M23\data\gurrier_co.paa"};
    picture = "\z\73STB\addons\vehicles\data\M23\data\gurrier_icon_ca.paa";
    modes[] = {};
    magazines[] = {};
    magazineWell[] = {};
    class ace_csw {
        type = "mount";
        deploy = "STB73_M23_Gurrier";
        deployTime = 5;
        pickupTime = 4;
    };
    class WeaponSlotsInfo: WeaponSlotsInfo {
        mass = 180;
    };
};
