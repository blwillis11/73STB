class STB73_mortar_M22: mortar_82mm {
    author = AUTHOR;
    displayName = "M22 Hooligan";
    magazines[] = {"STB73_5Rnd_60mm_HE_Mounted", "STB73_5Rnd_60mm_Smoke_Mounted", "STB73_5Rnd_60mm_Illum_Mounted"};
    reloadTime = 1.6;
    magazineReloadTime = 0.5;
    reloadSound[] = {"", 1, 1};
    reloadMagazineSound[] = {"", 1, 1};
    class EventHandlers {
        fired = "_this call STB73_fnc_firedSounds";
    };
    class Single1: Single1 {
        reloadTime = 1.6;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_fire_ground.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Single2: Single2 {
        reloadTime = 1.6;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_fire_ground.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Single3: Single3 {
        reloadTime = 1.6;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_fire_ground.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Burst1: Burst1 {
        reloadTime = 1.6;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_fire_ground.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Burst2: Burst2 {
        reloadTime = 1.6;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_fire_ground.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
    class Burst3: Burst3 {
        reloadTime = 1.6;
        reloadSound[] = {"", 1, 1};
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_fire_ground.ogg", 1.2589254, 1, 800};
            soundBegin[] = {"begin1", 1};
        };
    };
};
class STB73_M22_Hooligan_Carry: Launcher_Base_F {
    author = AUTHOR;
    scope = 2;
    displayName = "[73] M22 Hooligan (Packed)";
    descriptionShort = "60 mm five-round drum mortar.<br/>Deploy with ACE self interaction.";
    model = "\z\73STB\addons\vehicles\data\M22\stb73_mortar60_carry.p3d";
    hiddenSelections[] = {"camo"};
    hiddenSelectionsTextures[] = {"\z\73STB\addons\vehicles\data\M22\data\hooligan_co.paa"};
    picture = "\A3\Static_f\Mortar_01\data\UI\Mortar_01_ca.paa";
    modes[] = {};
    magazines[] = {};
    magazineWell[] = {};
    class ace_csw {
        type = "mount";
        deploy = "STB73_M22_Hooligan";
        deployTime = 5;
        pickupTime = 4;
    };
    class WeaponSlotsInfo: WeaponSlotsInfo {
        mass = 300;
    };
};
class STB73_M22_Hooligan_Shoulder: STB73_M22_Hooligan_Carry {
    scope = 1;
    scopeArsenal = 0;
    displayName = "[73] M22 Hooligan (Shoulder)";
    descriptionShort = "60 mm five-round drum mortar, shoulder fired against all advice.";
    model = "\z\73STB\addons\vehicles\data\M22\stb73_mortar60_shoulder.p3d";
    magazines[] = {"STB73_5Rnd_60mm_HE", "STB73_5Rnd_60mm_Smoke", "STB73_5Rnd_60mm_Illum"};
    handAnim[] = {"OFP2_ManSkeleton", "\A3\Weapons_F_Exp\Launchers\RPG7\Data\Anim\RPG7V.rtm"};
    reloadAction = "STB73_GestureReloadM22";
    recoil = "recoil_rpg";
    initSpeed = 76;
    reloadTime = 1.6;
    magazineReloadTime = 4;
    canLock = 0;
    inertia = 1.2;
    dexterity = 0.9;
    aimTransitionSpeed = 0.5;
    dispersion = 0.006;
    modelOptics = "-";
    memoryPointCamera = "eye";
    cameraDir = "look";
    weaponInfoType = "RscWeaponZeroing";
    opticsZoomMin = 0.25;
    opticsZoomMax = 1.1;
    opticsZoomInit = 0.75;
    discreteDistance[] = {50, 100, 150, 200, 250, 300, 400, 500};
    discreteDistanceCameraPoint[] = {"eye_50", "eye_100", "eye_150", "eye_200", "eye_250", "eye_300", "eye_400", "eye_500"};
    discreteDistanceInitIndex = 1;
    maxZeroing = 500;
    ace_overpressure_range = 0;
    ace_overpressure_angle = 0;
    ace_overpressure_damage = 0;
    class GunParticles {
        class FirstEffect {
            effectName = "MortarFired";
            positionName = "usti hlavne";
            directionName = "konec hlavne";
        };
    };
    modes[] = {"Single"};
    class Single: Mode_SemiAuto {
        sounds[] = {"StandardSound"};
        class StandardSound {
            begin1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_fire_shoulder.ogg", 1.2589254, 1, 600};
            soundBegin[] = {"begin1", 1};
        };
        reloadTime = 1.6;
        recoil = "recoil_single_law";
        recoilProne = "recoil_single_law";
        aiRateOfFire = 6;
        aiRateOfFireDistance = 400;
        minRange = 60;
        minRangeProbab = 0.3;
        midRange = 200;
        midRangeProbab = 0.6;
        maxRange = 450;
        maxRangeProbab = 0.1;
    };
    drySound[] = {"A3\Sounds_F\arsenal\weapons\UGL\Dry_ugl", 0.56234133, 1, 10};
    reloadMagazineSound[] = {"", 1, 1};
    class EventHandlers {
        fired = "_this call STB73_fnc_firedSounds";
    };
};
