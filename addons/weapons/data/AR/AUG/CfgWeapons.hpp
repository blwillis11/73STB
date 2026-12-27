// Items made for this rifle. They sit on its own rail positions, so they are only added to its slots.
#define AUG_SLOT_COWS class CowsSlot: asdg_OpticRail1913 { iconPosition[] = {0.0,0.45}; iconScale = 0.2; };
#define AUG_SLOT_MUZZLE class MuzzleSlot: asdg_MuzzleSlot_95 { iconPosition[] = {0.0,0.45}; iconScale = 0.2; class compatibleItems: compatibleItems { STB73_muzzle_AUGA7_snds = 1; }; };
#define AUG_SLOT_SIDE class PointerSlot: asdg_FrontSideRail { iconPosition[] = {0.0,0.45}; iconScale = 0.2; class compatibleItems: compatibleItems { STB73_acc_AUGA7_PEQ = 1; STB73_acc_AUGA7_PEQ_IR = 1; STB73_acc_AUGA7_PEQ_Light = 1; STB73_acc_AUGA7_Flashlight = 1; }; };
#define AUG_SLOT_UNDER class UnderBarrelSlot: asdg_UnderSlot { iconPosition[] = {0.0,0.45}; iconScale = 0.2; class compatibleItems: compatibleItems { STB73_bipod_AUGA7_VGrip = 1; STB73_bipod_AUGA7_Handle = 1; STB73_bipod_AUGA7_M301 = 1; STB73_bipod_AUGA7_SCQS = 1; }; };
#define AUG_HANDS(pose) handAnim[] = {"OFP2_ManSkeleton", QUOTE(z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_##pose##_HandAnim.rtm)}; reloadAction = QUOTE(GestureReloadAugA7_##pose)
// Suppressed shot on the normal sound class: for a rifle whose suppressor is part of the gun
#define AUG_SUPPRESSED class StandardSound: StandardSound { soundSetShot[] = {"TCP_VKSup_Shot_SoundSet", "TCP_VKSup_tail_SoundSet", "TCP_VKSup_InteriorTail_SoundSet"}; };
#define AUG_XTD(b) class XtdGearInfo { model = "STB73_ACE_AUGA7"; barrel = b; }

class CfgWeapons
{
    class Rifle_Base_F;
    class STB73_launch_M301;
    class TCP_sgun_CQS38;
    class STB73_arifle_AUGA7: Rifle_Base_F {
        displayName = "[73] AUG A7";
        baseWeapon 	= "STB73_arifle_AUGA7";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7.p3d";
        scope = 2;
        selectionFireAnim = "zasleh";
        hiddenSelectionsMaterials[] = {"z\73STB\addons\weapons\data\AR\AUG\camo\Aug7_01.rvmat"};
        hiddenSelections[] = {"camo"};
        hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\AR\AUG\camo\AugA7_CO.paa"};
        magazineReloadSwitchPhase = 0.34;
        magazineReloadSpeed = 1.8;
        handAnim[]=
        {
            "OFP2_ManSkeleton",
            "z\73STB\addons\weapons\data\AR\AUG\anim\AugA7HandAnim.rtm"
        };
        reloadAction = "GestureReloadAugA7";
        magazines[] = {"STB73_28Rnd_68x51_Mag"};
        magazineWell[] = {"STB73_28Rnd_68x51_MagWell"};

        ACE_barrelLength = BARREL_LENGTH;
		ACE_barrelTwist = BARREL_TWIST;

        cursor = "TCP_srifle_VK78";

        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_W_ca.paa";

        initSpeed = __EVAL(INITSPEED);

        canShootInWater = 1;

        modes[] =
        {
            "FullAuto",
            "FullAuto_Close_Optics",
            "Single",
            "Single_Close_Optics",
            "Single_Medium_Optics",
            "Single_Far_Optics"
        };

        drySound[] = {"tcp\sounds\arsenal\weapons\LongRangeRifles\VK78\VK78_Dry_01.ogg",0.56234133,1,10};
        reloadMagazineSound[] = {"tcp\sounds\arsenal\weapons\LongRangeRifles\VK78\VK78_Reload_01.ogg",1.0,1,10};
        changeFiremodeSound[] = {"tcp\sounds\arsenal\weapons\LongRangeRifles\VK78\VK78_Firemod_01.ogg",0.31622776,1,5};

        // TCP_fnc_weaponTypeChange swaps the rifle to <baseWeapon>_<suffix> when one of these is fitted.
        // Underbarrel items move the left hand (and the launchers add their muzzle).
        class TCP_weaponTypes
        {
            // class CowsSlot
            // {
            //     //--- Suffix for asset
            //     class A7_Scope
            //     {
            //         //--- Items that will change weapon to alternative class
            //         class compatibleItems
            //         {
            //             STB73_optic_A7Scope = 1;
            //             STB73_optic_2D_A7Scope = 1;
            //         };
            //     };
            // };
            class UnderBarrelSlot
            {
                class VG
                {
                    class compatibleItems
                    {
                        STB73_bipod_AUGA7_VGrip = 1;
                    };
                };
                class UBH
                {
                    class compatibleItems
                    {
                        STB73_bipod_AUGA7_Handle = 1;
                    };
                };
                class M301
                {
                    class compatibleItems
                    {
                        STB73_bipod_AUGA7_M301 = 1;
                    };
                };
                class SCQS
                {
                    class compatibleItems
                    {
                        STB73_bipod_AUGA7_SCQS = 1;
                    };
                };
            };
        };

        AUG_XTD("Full");

        // Weapons attachments
        class WeaponSlotsInfo
        {
            allowedSlots[] = {901}; // 701 is vest, 801 is uniform, and 901 is backpack
            mass = EVAL_WEIGHT; // Pounds (lbs)
            AUG_SLOT_COWS
            AUG_SLOT_MUZZLE
            AUG_SLOT_SIDE
            AUG_SLOT_UNDER
        };

        class Single: Mode_SemiAuto
        {
            sounds[] = {"StandardSound","SilencedSound"};
            class BaseSoundModeType
            {
                weaponSoundEffect = "DefaultRifle";
                closure1[] = {};
                closure2[] = {};
                soundClosure[] = {"closure1",0.5,"closure2",0.5};
            };
            class StandardSound: BaseSoundModeType
            {
                soundSetShot[] =
                {
                    "TCP_VK78_Shot_SoundSet",
                    "TCP_VK78_tail_SoundSet",
                    "TCP_VK78_InteriorTail_SoundSet"
                };
            };
            class SilencedSound: BaseSoundModeType
            {
                soundSetShot[] =
                {
                    "TCP_VKSup_Shot_SoundSet",
                    "TCP_VKSup_tail_SoundSet",
                    "TCP_VKSup_InteriorTail_SoundSet"
                };
            };

            minRange = 2;
            minRangeProbab = 0.2;
            midRange = 250;
            midRangeProbab = 0.7;
            maxRange = 450;
            maxRangeProbab = 0.5;

            reloadTime = __EVAL(RELOADTIME);
            dispersion = __EVAL(DISPERSION);
        };
        class Single_Close_Optics: Single
        {
            showToPlayer = 0;

            aiRateOfFire = 2;
            aiRateOfFireDistance = 250;

            minRange = 2;
            minRangeProbab = 0.05;
            midRange = 250;
            midRangeProbab = 0.8;
            maxRange = 400;
            maxRangeProbab = 0.01;

            requiredOpticType = 1;
        };
        class Single_Medium_Optics: Single_Close_Optics
        {
            aiRateOfFire = 2;
            aiRateOfFireDistance = 450;

            minRange = 250;
            minRangeProbab = 0.05;
            midRange = 400;
            midRangeProbab = 0.7;
            maxRange = 600;
            maxRangeProbab = 0.05;

            requiredOpticType = 1;

        };
        class Single_Far_Optics: Single_Close_Optics
        {
            aiRateOfFire = 4;
            aiRateOfFireDistance = 600;

            minRange = 200;
            minRangeProbab = 0.05;
            midRange = 600;
            midRangeProbab = 0.5;
            maxRange = 800;
            maxRangeProbab = 0.05;

            requiredOpticType = 2;
        };
        class FullAuto: Mode_FullAuto
        {
            sounds[] = {"StandardSound","SilencedSound"};
            class BaseSoundModeType
            {
                weaponSoundEffect = "DefaultRifle";
                closure1[] = {};
                closure2[] = {};
                soundClosure[] = {"closure1",0.5,"closure2",0.5};
            };
            class StandardSound: BaseSoundModeType
            {
                soundSetShot[] =
                {
                    "TCP_VK78_Shot_SoundSet",
                    "TCP_VK78_tail_SoundSet",
                    "TCP_VK78_InteriorTail_SoundSet"
                };
            };
            class SilencedSound: BaseSoundModeType
            {
                soundSetShot[] =
                {
                    "TCP_VKSup_Shot_SoundSet",
                    "TCP_VKSup_tail_SoundSet",
                    "TCP_VKSup_InteriorTail_SoundSet"
                };
            };

            minRange = 0;
            minRangeProbab = 0.9;
            midRange = 15;
            midRangeProbab = 0.7;
            maxRange = 30;
            maxRangeProbab = 0.05;


            reloadTime = __EVAL(RELOADTIME);
            dispersion = __EVAL(DISPERSION);
        };
        class FullAuto_Close_Optics: FullAuto
        {
            showToPlayer = 0;

            aiBurstTerminable = 1;
            burst = 3;

            minRange = 2;
            minRangeProbab = 0.5;
            midRange = 50;
            midRangeProbab = 0.7;
            maxRange = 100;
            maxRangeProbab = 0.05;

            requiredOpticType = 1;
        };
    };
    // ---- Variants ----
    class STB73_arifle_AUGA7_VG: STB73_arifle_AUGA7 // same rifle, left hand on the vertical grip
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7";
        AUG_HANDS(VG);
    };
    class STB73_arifle_AUGA7_UBH: STB73_arifle_AUGA7 // same rifle, left hand on the underbarrel handle
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7";
        AUG_HANDS(UB);
        class FlashLight // lamp in the nose of the underbarrel handle
        {
            ambient[] = {0.9, 0.9, 0.9};
            color[] = {180, 172, 160};
            coneFadeCoef = 8;
            dayLight = 0;
            direction = "ubh flash";
            position = "ubh flash dir";
            flareMaxDistance = 100;
            flareSize = 1.4;
            innerAngle = 5;
            outerAngle = 100;
            intensity = 100;
            scale[] = {1, 1, 1};
            size = 1;
            useFlare = 1;
            volumeShape = "a3\data_f\VolumeLightFlashlight.p3d";
            class Attenuation
            {
                constant = 0.5;
                hardLimitEnd = 34;
                hardLimitStart = 27;
                linear = 0.1;
                quadratic = 0.2;
                start = 0;
            };
        };
    };
    class STB73_arifle_AUGA7_SB: STB73_arifle_AUGA7 // suppressor built into the gun: always quiet, no flash, no muzzle slot
    {
        scope = 2;
        displayName = "[73] AUG A7 SB";
        descriptionShort = "Assault rifle with integral suppressor<br/>Caliber: 6.8x51 mm";
        baseWeapon = "STB73_arifle_AUGA7_SB";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7_SB.p3d";
        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_SB_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_SB_w_ca.paa";
        hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\AR\AUG\camo\AugA7_SB_CO.paa"};
        hiddenSelectionsMaterials[] = {"z\73STB\addons\weapons\data\AR\AUG\camo\AUG7_SB_01.rvmat"};
        AUG_HANDS(SB);
        class TCP_weaponTypes {};
        AUG_XTD("Short");

        // 140 mm shorter barrel: slower round, 0.8 MOA
        ACE_barrelLength = 368;
        initSpeed = __EVAL(-1 * (853 / DEFAULT_VELOCITY));
        dexterity = 1.9;
        inertia = 0.45;
        selectionFireAnim = "";
        fireLightDuration = 0;
        fireLightIntensity = 0;
        class WeaponSlotsInfo
        {
            allowedSlots[] = {901};
            mass = __EVAL(7 * 10);
            AUG_SLOT_COWS
        };
        class Single: Single { AUG_SUPPRESSED dispersion = __EVAL(MOA(0.8)); };
        class Single_Close_Optics: Single_Close_Optics { AUG_SUPPRESSED dispersion = __EVAL(MOA(0.8)); };
        class Single_Medium_Optics: Single_Medium_Optics { AUG_SUPPRESSED dispersion = __EVAL(MOA(0.8)); };
        class Single_Far_Optics: Single_Far_Optics { AUG_SUPPRESSED dispersion = __EVAL(MOA(0.8)); };
        class FullAuto: FullAuto { AUG_SUPPRESSED dispersion = __EVAL(MOA(0.8)); };
        class FullAuto_Close_Optics: FullAuto_Close_Optics { AUG_SUPPRESSED dispersion = __EVAL(MOA(0.8)); };
    };
    class STB73_smg_AUGA7: STB73_arifle_AUGA7 // short barrel in 5x23 mm: M7 ammunition in an AUG magazine
    {
        displayName = "[73] AUG A7 SMG";
        descriptionShort = "Submachine gun<br/>Caliber: 5x23 mm Caseless";
        baseWeapon = "STB73_smg_AUGA7";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7_SMG.p3d";
        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_SMG_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_SMG_w_ca.paa";
        hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\AR\AUG\camo\AugA7_SB_CO.paa"};
        hiddenSelectionsMaterials[] = {"z\73STB\addons\weapons\data\AR\AUG\camo\AUG7_SB_01.rvmat"};
        handAnim[] = {"OFP2_ManSkeleton", "z\73STB\addons\weapons\data\AR\AUG\anim\AugA7_SB_HandAnim.rtm"};
        class TCP_weaponTypes {};
        ACE_barrelLength = 368;
        reloadAction = "GestureReloadAugA7_SMG"; // short barrel hold, magazine runs straight down out of the well adapter
        magazines[] = {"STB73_60Rnd_5x23_AUG_Mag"};
        magazineWell[] = {"STB73_60Rnd_5x23_AUG_MagWell"};
        AUG_XTD("SMG");

        // sounds, rate of fire, recoil and AI ranges as the M7. Steadier than the M7 thanks to the longer barrel and the stock
        initSpeed = -1;
        recoil = "recoil_smg_05";
        dexterity = 2;
        inertia = 0.4;

        class WeaponSlotsInfo
        {
            allowedSlots[] = {901};
            mass = __EVAL(6.3 * 10);
            AUG_SLOT_COWS
            AUG_SLOT_MUZZLE
        };
        class Single: Single
        {
            class StandardSound: StandardSound { soundSetShot[] = {"TCP_M7_Shot_SoundSet", "TCP_M7_tail_SoundSet", "TCP_M7_InteriorTail_SoundSet"}; };
            class SilencedSound: SilencedSound { soundSetShot[] = {"TCP_SMGSup_Shot_SoundSet", "TCP_SMGSup_tail_SoundSet", "TCP_SMGSup_InteriorTail_SoundSet"}; };
            reloadTime = __EVAL(60 / 900);
            dispersion = __EVAL(DISPERSION * 4);
            minRange = 2;
            minRangeProbab = 0.5;
            midRange = 150;
            midRangeProbab = 0.7;
            maxRange = 250;
            maxRangeProbab = 0.2;
        };
        class Single_Close_Optics: Single
        {
            showToPlayer = 0;
            requiredOpticType = 1;
            aiRateOfFire = 5;
            aiRateOfFireDistance = 500;
            minRange = 5;
            minRangeProbab = 0.2;
            midRange = 200;
            midRangeProbab = 0.7;
            maxRange = 300;
            maxRangeProbab = 0.3;
        };
        class FullAuto: FullAuto
        {
            class StandardSound: StandardSound { soundSetShot[] = {"TCP_M7_Shot_SoundSet", "TCP_M7_tail_SoundSet", "TCP_M7_InteriorTail_SoundSet"}; };
            class SilencedSound: SilencedSound { soundSetShot[] = {"TCP_SMGSup_Shot_SoundSet", "TCP_SMGSup_tail_SoundSet", "TCP_SMGSup_InteriorTail_SoundSet"}; };
            reloadTime = __EVAL(60 / 900);
            dispersion = __EVAL(DISPERSION * 4);
            minRange = 2;
            minRangeProbab = 0.9;
            midRange = 15;
            midRangeProbab = 0.7;
            maxRange = 30;
            maxRangeProbab = 0.05;
        };
        class FullAuto_Close_Optics: FullAuto
        {
            showToPlayer = 0;
            requiredOpticType = 1;
            aiBurstTerminable = 1;
            burst = 3;
            minRange = 2;
            minRangeProbab = 0.5;
            midRange = 75;
            midRangeProbab = 0.7;
            maxRange = 100;
            maxRangeProbab = 0.05;
        };
        modes[] = {"FullAuto", "FullAuto_Close_Optics", "Single", "Single_Close_Optics"};
    };
    class STB73_arifle_AUGA7_M301: STB73_arifle_AUGA7 // M301 grenade launcher fitted
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7";
        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_M301_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_M301_w_ca.paa";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7_GL.p3d";
        AUG_HANDS(M301);
        muzzles[] = {"this", "M301"};
        class M301: STB73_launch_M301
        {
            muzzlePos = "usti granatometu";
            muzzleEnd = "konec granatometu";
            useModelOptics = 0;
            useExternalOptic = 0;
            cameraDir = "op_look";
            // Glass sight in a yoke on the left of the launcher. Its head tilts with the selected range (model.cfg gl_head) so it faces the camera point of that range
            discreteDistance[] = {50, 75, 100, 150, 200, 250, 300, 350, 400};
            discreteDistanceCameraPoint[] = {"op_eye_50", "op_eye_75", "op_eye_100", "op_eye_150", "op_eye_200", "op_eye_250", "op_eye_300", "op_eye_350", "op_eye_400"};
            discreteDistanceInitIndex = 2;
            class GunParticles
            {
                class FirstEffect
                {
                    effectName = "GrenadeLauncherCloud";
                    positionName = "usti granatometu";
                    directionName = "konec granatometu";
                };
            };
            reloadAction = "GestureReloadAugA7_M301_UGL";
            reloadMagazineSound[] = {"tcp\sounds\arsenal\weapons\Launchers\M301\M301_Reload.ogg", 1, 1, 10};
            magazineReloadSwitchPhase = 0.36;
        };
    };
    class STB73_arifle_AUGA7_SCQS: STB73_arifle_AUGA7 // S-CQS shotgun fitted
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7";
        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_SCQS_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_SCQS_w_ca.paa";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7_SG.p3d";
        AUG_HANDS(SCQS);
        muzzles[] = {"this", "SCQS"};
        class SCQS: TCP_sgun_CQS38
        {
            displayName = "S-CQS 12 Gauge";
            memoryPointCamera = "sg_eye"; // reflex sight on the left of the shotgun
            cameraDir = "sg_look";
            // slugs meet the dot at 50 m (the parent class would use the 400 m zero of its own launcher sight)
            distanceZoomMin = 50;
            distanceZoomMax = 50;
            discreteDistance[] = {50};
            discreteDistanceCameraPoint[] = {"sg_eye"};
            discreteDistanceInitIndex = 0;
            muzzlePos = "usti brokovnice";
            muzzleEnd = "konec brokovnice";
            useModelOptics = 0;
            useExternalOptic = 0;
            magazines[] = {"STB73_6Rnd_12Gauge_Pellets", "STB73_6Rnd_12Gauge_Slugs", "STB73_6Rnd_12Gauge_Smoke"};
            magazineWell[] = {"STB73_6Rnd_12Gauge_MagWell"};
            type = 0; // the parent is flagged as a vehicle weapon, which reloads without a hand animation
            autoReload = 0;
            class GunParticles
            {
                class FirstEffect
                {
                    effectName = "RifleAssaultCloud";
                    positionName = "usti brokovnice";
                    directionName = "konec brokovnice";
                };
            };
            reloadAction = "GestureReloadAugA7_SCQS_UGL";
            reloadMagazineSound[] = {"tcp\sounds\arsenal\weapons\Machineguns\M731\M731_Reload_01.ogg", 1, 1, 10};
            magazineReloadSwitchPhase = 0.42;
        };
    };
    class STB73_arifle_AUGA7_TH: STB73_arifle_AUGA7 // top handle built in: ammo counter, raised iron sights, optics sit on the handle's rail
    {
        scope = 2;
        displayName = "[73] AUG A7 Top Handle";
        baseWeapon = "STB73_arifle_AUGA7_TH";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7_TH.p3d";
        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_TH_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_TH_w_ca.paa";
        AUG_XTD("Handle");
        class WeaponSlotsInfo: WeaponSlotsInfo
        {
            mass = __EVAL(8.6 * 10);
        };
    };
    class STB73_arifle_AUGA7_TH_VG: STB73_arifle_AUGA7_TH // same rifle, left hand on the vertical grip
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7_TH";
        AUG_HANDS(VG);
    };
    class STB73_arifle_AUGA7_TH_UBH: STB73_arifle_AUGA7_TH // same rifle, left hand on the underbarrel handle
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7_TH";
        AUG_HANDS(UB);
        class FlashLight // lamp in the nose of the underbarrel handle
        {
            ambient[] = {0.9, 0.9, 0.9};
            color[] = {180, 172, 160};
            coneFadeCoef = 8;
            dayLight = 0;
            direction = "ubh flash";
            position = "ubh flash dir";
            flareMaxDistance = 100;
            flareSize = 1.4;
            innerAngle = 5;
            outerAngle = 100;
            intensity = 100;
            scale[] = {1, 1, 1};
            size = 1;
            useFlare = 1;
            volumeShape = "a3\data_f\VolumeLightFlashlight.p3d";
            class Attenuation
            {
                constant = 0.5;
                hardLimitEnd = 34;
                hardLimitStart = 27;
                linear = 0.1;
                quadratic = 0.2;
                start = 0;
            };
        };
    };
    class STB73_arifle_AUGA7_TH_M301: STB73_arifle_AUGA7_TH // M301 grenade launcher fitted
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7_TH";
        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_TH_M301_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_TH_M301_w_ca.paa";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7_TH_GL.p3d";
        AUG_HANDS(M301);
        muzzles[] = {"this", "M301"};
        class M301: STB73_launch_M301
        {
            muzzlePos = "usti granatometu";
            muzzleEnd = "konec granatometu";
            useModelOptics = 0;
            useExternalOptic = 0;
            cameraDir = "op_look";
            // Glass sight in a yoke on the left of the launcher. Its head tilts with the selected range (model.cfg gl_head) so it faces the camera point of that range
            discreteDistance[] = {50, 75, 100, 150, 200, 250, 300, 350, 400};
            discreteDistanceCameraPoint[] = {"op_eye_50", "op_eye_75", "op_eye_100", "op_eye_150", "op_eye_200", "op_eye_250", "op_eye_300", "op_eye_350", "op_eye_400"};
            discreteDistanceInitIndex = 2;
            class GunParticles
            {
                class FirstEffect
                {
                    effectName = "GrenadeLauncherCloud";
                    positionName = "usti granatometu";
                    directionName = "konec granatometu";
                };
            };
            reloadAction = "GestureReloadAugA7_M301_UGL";
            reloadMagazineSound[] = {"tcp\sounds\arsenal\weapons\Launchers\M301\M301_Reload.ogg", 1, 1, 10};
            magazineReloadSwitchPhase = 0.36;
        };
    };
    class STB73_arifle_AUGA7_TH_SCQS: STB73_arifle_AUGA7_TH // S-CQS shotgun fitted
    {
        scope = 1;
        baseWeapon = "STB73_arifle_AUGA7_TH";
        picture = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_TH_SCQS_ca.paa";
        pictureWire = "\z\73STB\addons\weapons\data\AR\AUG\ui\icon_AUGA7_TH_SCQS_w_ca.paa";
        model = "z\73STB\addons\weapons\data\AR\AUG\AugA7_TH_SG.p3d";
        AUG_HANDS(SCQS);
        muzzles[] = {"this", "SCQS"};
        class SCQS: TCP_sgun_CQS38
        {
            displayName = "S-CQS 12 Gauge";
            memoryPointCamera = "sg_eye"; // reflex sight on the left of the shotgun
            cameraDir = "sg_look";
            // slugs meet the dot at 50 m (the parent class would use the 400 m zero of its own launcher sight)
            distanceZoomMin = 50;
            distanceZoomMax = 50;
            discreteDistance[] = {50};
            discreteDistanceCameraPoint[] = {"sg_eye"};
            discreteDistanceInitIndex = 0;
            muzzlePos = "usti brokovnice";
            muzzleEnd = "konec brokovnice";
            useModelOptics = 0;
            useExternalOptic = 0;
            magazines[] = {"STB73_6Rnd_12Gauge_Pellets", "STB73_6Rnd_12Gauge_Slugs", "STB73_6Rnd_12Gauge_Smoke"};
            magazineWell[] = {"STB73_6Rnd_12Gauge_MagWell"};
            type = 0; // the parent is flagged as a vehicle weapon, which reloads without a hand animation
            autoReload = 0;
            class GunParticles
            {
                class FirstEffect
                {
                    effectName = "RifleAssaultCloud";
                    positionName = "usti brokovnice";
                    directionName = "konec brokovnice";
                };
            };
            reloadAction = "GestureReloadAugA7_SCQS_UGL";
            reloadMagazineSound[] = {"tcp\sounds\arsenal\weapons\Machineguns\M731\M731_Reload_01.ogg", 1, 1, 10};
            magazineReloadSwitchPhase = 0.42;
        };
    };

    // class STB73_arifle_AUGA7_A7_Scope: STB73_arifle_AUGA7 {
    //     model = "z\73STB\addons\weapons\data\AR\AUG\AugA7Scope.p3d";

    // };
};
