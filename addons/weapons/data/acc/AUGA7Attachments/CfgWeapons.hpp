#define MAGNIFICATION(var) __EVAL(0.25 / var)

class CfgWeapons
{
	class ItemCore;
	class InventoryOpticsItem_Base_F;
	class InventoryFlashLightItem_Base_F;
	class InventoryUnderItem_Base_F;
	class TCP_muzzle_snds_base;

	class STB73_optic_AUGA7_RDSV3: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] RDS V3";
		descriptionShort = "Open red dot sight";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_v3.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_rds_v3_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_rds_v3_CO.paa"};

		weaponInfoType = "RscWeaponZeroing";

		class ItemInfo: InventoryOpticsItem_Base_F
		{
			mass = 5;
			opticType = 1;
			optics = 1;
			modelOptics = "\A3\Weapons_F\empty";
			class OpticsModes
			{
				class RDS
				{
					opticsID = 1;
					useModelOptics = 0;
					opticsPPEffects[] = {"Default"};
					opticsZoomMin = 0.25;
					opticsZoomMax = 1.25;
					opticsZoomInit = 0.75;
					memoryPointCamera = "eye";
					opticsFlare = 0;
					opticsDisablePeripherialVision = 0;
					distanceZoomMin = 200;
					distanceZoomMax = 200;
					cameraDir = "";
					visionMode[] = {};
				};
			};
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Optics";
			sight = "RDSV3";
		};
	};
	class STB73_optic_AUGA7_RDSCQB: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] RDS CQB";
		descriptionShort = "Enclosed red dot sight";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_cqb.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_rds_cqb_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_rds_cqb_CO.paa"};

		weaponInfoType = "RscWeaponZeroing";

		class ItemInfo: InventoryOpticsItem_Base_F
		{
			mass = 7;
			opticType = 1;
			optics = 1;
			modelOptics = "\A3\Weapons_F\empty";
			class OpticsModes
			{
				class RDS
				{
					opticsID = 1;
					useModelOptics = 0;
					opticsPPEffects[] = {"Default"};
					opticsZoomMin = 0.25;
					opticsZoomMax = 1.25;
					opticsZoomInit = 0.75;
					memoryPointCamera = "eye";
					opticsFlare = 0;
					opticsDisablePeripherialVision = 0;
					distanceZoomMin = 200;
					distanceZoomMax = 200;
					cameraDir = "";
					visionMode[] = {};
				};
			};
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Optics";
			sight = "RDSCQB";
		};
	};
	class STB73_optic_AUGA7_RDSV3_X2: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] RDS V3 + X2 Magnifier";
		descriptionShort = "Red dot sight with a x2 magnifier behind it";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_rds_mag_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_rds_mag_CO.paa"};

		weaponInfoType = "RscWeaponZeroing";

		class STB73_modeItems
		{
			RDS = "STB73_optic_AUGA7_RDSV3_X2_Side";
			steps = "STB73_optic_AUGA7_RDSV3_X2_P";
			firstStep = 1;
			lastStep = 9;
		};

		class ItemInfo: InventoryOpticsItem_Base_F
		{
			mass = 10;
			opticType = 1;
			optics = 1;
			modelOptics = "\A3\Weapons_F\empty";
			class OpticsModes
			{
				class Magnifier
				{
					opticsID = 1;
					useModelOptics = 1;
					opticsPPEffects[] = {"OpticsCHAbera1", "OpticsBlur1"};
					opticsZoomMin = MAGNIFICATION(2);
					opticsZoomMax = MAGNIFICATION(2);
					opticsZoomInit = MAGNIFICATION(2);
					discreteFOV[] = {MAGNIFICATION(2)};
					discreteInitIndex = 0;
					modelOptics[] = {"\z\73STB\addons\weapons\data\acc\AUGA7Attachments\reticles\AugA7_reticle_x2_2x.p3d"};
					discreteDistance[] = {100, 200, 300, 400, 500};
					discreteDistanceInitIndex = 1;
					distanceZoomMin = 100;
					distanceZoomMax = 500;
					memoryPointCamera = "opticView";
					visionMode[] = {"Normal"};
					opticsFlare = 1;
					opticsDisablePeripherialVision = 1;
					cameraDir = "";
				};
				class RDS
				{
					opticsID = 2;
					useModelOptics = 0;
					opticsPPEffects[] = {"Default"};
					opticsZoomMin = 0.25;
					opticsZoomMax = 1.25;
					opticsZoomInit = 0.75;
					memoryPointCamera = "eye";
					opticsFlare = 0;
					opticsDisablePeripherialVision = 0;
					distanceZoomMin = 200;
					distanceZoomMax = 200;
					cameraDir = "";
					visionMode[] = {};
				};
			};
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Optics";
			sight = "RDSV3X2";
		};
	};
	class STB73_optic_AUGA7_RDSV3_X2_Side: STB73_optic_AUGA7_RDSV3_X2
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;
		scopeArsenal = 0;
		baseWeapon = "STB73_optic_AUGA7_RDSV3_X2";

		displayName = "[73] RDS V3 + X2 Magnifier";
		descriptionShort = "Magnifier swung aside";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_side.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_rds_mag_ca.paa";

		weaponInfoType = "RscWeaponZeroing";

		class STB73_modeItems
		{
			Magnifier = "STB73_optic_AUGA7_RDSV3_X2";
			steps = "STB73_optic_AUGA7_RDSV3_X2_P";
			firstStep = 9;
			lastStep = 1;
		};

		class ItemInfo: InventoryOpticsItem_Base_F
		{
			mass = 10;
			opticType = 1;
			optics = 1;
			modelOptics = "\A3\Weapons_F\empty";
			class OpticsModes
			{
				class RDS
				{
					opticsID = 2;
					useModelOptics = 0;
					opticsPPEffects[] = {"Default"};
					opticsZoomMin = 0.25;
					opticsZoomMax = 1.25;
					opticsZoomInit = 0.75;
					memoryPointCamera = "eye";
					opticsFlare = 0;
					opticsDisablePeripherialVision = 0;
					distanceZoomMin = 200;
					distanceZoomMax = 200;
					cameraDir = "";
					visionMode[] = {};
				};
				class Magnifier
				{
					opticsID = 1;
					useModelOptics = 1;
					opticsPPEffects[] = {"OpticsCHAbera1", "OpticsBlur1"};
					opticsZoomMin = MAGNIFICATION(2);
					opticsZoomMax = MAGNIFICATION(2);
					opticsZoomInit = MAGNIFICATION(2);
					discreteFOV[] = {MAGNIFICATION(2)};
					discreteInitIndex = 0;
					modelOptics[] = {"\z\73STB\addons\weapons\data\acc\AUGA7Attachments\reticles\AugA7_reticle_x2_2x.p3d"};
					discreteDistance[] = {100, 200, 300, 400, 500};
					discreteDistanceInitIndex = 1;
					distanceZoomMin = 100;
					distanceZoomMax = 500;
					memoryPointCamera = "opticView";
					visionMode[] = {"Normal"};
					opticsFlare = 1;
					opticsDisablePeripherialVision = 1;
					cameraDir = "";
				};
			};
		};


	};
	class STB73_optic_AUGA7_RDSV3_X2_P1: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p1.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P2: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p2.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P3: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p3.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P4: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p4.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P5: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p5.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P6: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p6.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P7: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p7.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P8: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p8.p3d"; };
	class STB73_optic_AUGA7_RDSV3_X2_P9: STB73_optic_AUGA7_RDSV3_X2_Side { STB73_restItem = "STB73_optic_AUGA7_RDSV3_X2_Side"; model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_rds_mag_p9.p3d"; };
	class STB73_optic_AUGA7_EVOSB: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] EVOS-B X2";
		descriptionShort = "Combat optic, x1-x2";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_evos_b.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_evos_b_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_evos_b_CO.paa"};

		weaponInfoType = "RscWeaponZeroing";

		class ItemInfo: InventoryOpticsItem_Base_F
		{
			mass = 10;
			opticType = 1;
			optics = 1;
			modelOptics = "\A3\Weapons_F\empty";
			class OpticsModes
			{
				class EVOSB
				{
					opticsID = 1;
					useModelOptics = 1;
					opticsPPEffects[] = {"OpticsCHAbera1", "OpticsBlur1"};
					opticsZoomMin = MAGNIFICATION(2);
					opticsZoomMax = MAGNIFICATION(1);
					opticsZoomInit = MAGNIFICATION(1);
					discreteFOV[] = {MAGNIFICATION(1), MAGNIFICATION(2)};
					discreteInitIndex = 0;
					modelOptics[] = {"\z\73STB\addons\weapons\data\acc\AUGA7Attachments\reticles\AugA7_reticle_evosb_1x.p3d", "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\reticles\AugA7_reticle_evosb_2x.p3d"};
					discreteDistance[] = {100, 200, 300, 400, 500, 600};
					discreteDistanceInitIndex = 1;
					distanceZoomMin = 100;
					distanceZoomMax = 600;
					memoryPointCamera = "opticView";
					visionMode[] = {"Normal"};
					opticsFlare = 1;
					opticsDisablePeripherialVision = 1;
					cameraDir = "";
				};
			};
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Optics";
			sight = "EVOSB";
		};
	};
	class STB73_optic_AUGA7_EVOSD: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] EVOS-D X3";
		descriptionShort = "Combat optic, x1-x3";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_evos_d.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_evos_d_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_evos_d_CO.paa"};

		weaponInfoType = "RscWeaponZeroing";

		class ItemInfo: InventoryOpticsItem_Base_F
		{
			mass = 10;
			opticType = 2;
			optics = 1;
			modelOptics = "\A3\Weapons_F\empty";
			class OpticsModes
			{
				class EVOSD
				{
					opticsID = 1;
					useModelOptics = 1;
					opticsPPEffects[] = {"OpticsCHAbera1", "OpticsBlur1"};
					opticsZoomMin = MAGNIFICATION(3);
					opticsZoomMax = MAGNIFICATION(1);
					opticsZoomInit = MAGNIFICATION(1);
					discreteFOV[] = {MAGNIFICATION(1), MAGNIFICATION(2), MAGNIFICATION(3)};
					discreteInitIndex = 0;
					modelOptics[] = {"\z\73STB\addons\weapons\data\acc\AUGA7Attachments\reticles\AugA7_reticle_evosd_1x.p3d", "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\reticles\AugA7_reticle_evosd_2x.p3d", "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\reticles\AugA7_reticle_evosd_3x.p3d"};
					discreteDistance[] = {100, 200, 300, 400, 500, 600, 700, 800, 900, 1000};
					discreteDistanceInitIndex = 1;
					distanceZoomMin = 100;
					distanceZoomMax = 1000;
					memoryPointCamera = "opticView";
					visionMode[] = {"Normal"};
					opticsFlare = 1;
					opticsDisablePeripherialVision = 1;
					cameraDir = "";
				};
			};
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Optics";
			sight = "EVOSD";
		};
	};
	class STB73_acc_AUGA7_PEQ: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;
		baseWeapon = "STB73_acc_AUGA7_PEQ";

		displayName = "[73] AN/PEQ";
		descriptionShort = "Visible laser, IR laser and light";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_peq.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_peq_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_peq_CO.paa"};

		class ItemInfo: InventoryFlashLightItem_Base_F
		{
			mass = 5;
			class Pointer
			{
				irLaserPos = "laser pos";
				irLaserEnd = "laser dir";
				beamColor[] = {10, 0, 0};
				dotColor[] = {1000, 0, 0};
				dotSize = 1;
				beamThickness = 0.1;
				beamMaxLength = 100;
				isIR = 0;
			};
		};

		MRT_switchItemHintText = "Laser";
		MRT_switchItemNextClass = "STB73_acc_AUGA7_PEQ_IR";
		MRT_switchItemPrevClass = "STB73_acc_AUGA7_PEQ_Light";

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Side";
			device = "PEQ";
		};
	};
	class STB73_acc_AUGA7_PEQ_IR: STB73_acc_AUGA7_PEQ
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;
		scopeArsenal = 0;
		baseWeapon = "STB73_acc_AUGA7_PEQ";

		displayName = "[73] AN/PEQ (IR)";
		descriptionShort = "Visible laser, IR laser and light";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_peq.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_peq_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_peq_CO.paa"};

		class ItemInfo: InventoryFlashLightItem_Base_F
		{
			mass = 5;
			class Pointer
			{
				irLaserPos = "laser pos";
				irLaserEnd = "laser dir";
				beamColor[] = {10, 0, 0};
				dotColor[] = {1000, 0, 0};
				dotSize = 1;
				beamThickness = 0.1;
				beamMaxLength = 100;
				isIR = 1;
			};
		};

		MRT_switchItemHintText = "IR Laser";
		MRT_switchItemNextClass = "STB73_acc_AUGA7_PEQ_Light";
		MRT_switchItemPrevClass = "STB73_acc_AUGA7_PEQ";


	};
	class STB73_acc_AUGA7_PEQ_Light: STB73_acc_AUGA7_PEQ
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;
		scopeArsenal = 0;
		baseWeapon = "STB73_acc_AUGA7_PEQ";

		displayName = "[73] AN/PEQ (Light)";
		descriptionShort = "Visible laser, IR laser and light";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_peq.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_peq_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_peq_CO.paa"};

		class ItemInfo: InventoryFlashLightItem_Base_F
		{
			mass = 5;
			class FlashLight
			{
				color[] = {180, 172, 150};
				ambient[] = {0.9, 0.81, 0.7};
				intensity = 90;
				size = 1;
				innerAngle = 20;
				outerAngle = 90;
				coneFadeCoef = 6;
				position = "flash dir";
				direction = "flash";
				useFlare = 1;
				flareSize = 1.4;
				flareMaxDistance = 100;
				dayLight = 0;
				class Attenuation
				{
					start = 0;
					constant = 0.5;
					linear = 0.1;
					quadratic = 0.2;
					hardLimitStart = 40;
					hardLimitEnd = 60;
				};
				scale[] = {0};
			};
		};

		MRT_switchItemHintText = "Light";
		MRT_switchItemNextClass = "STB73_acc_AUGA7_PEQ";
		MRT_switchItemPrevClass = "STB73_acc_AUGA7_PEQ_IR";


	};
	class STB73_acc_AUGA7_Flashlight: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] AUG A7 Flashlight";
		descriptionShort = "Rail flashlight";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_flashlight.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_flashlight_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_flashlight_CO.paa"};

		class ItemInfo: InventoryFlashLightItem_Base_F
		{
			mass = 4;
			class FlashLight
			{
				color[] = {180, 172, 150};
				ambient[] = {0.9, 0.81, 0.7};
				intensity = 150;
				size = 1;
				innerAngle = 15;
				outerAngle = 80;
				coneFadeCoef = 5;
				position = "flash dir";
				direction = "flash";
				useFlare = 1;
				flareSize = 1.4;
				flareMaxDistance = 100;
				dayLight = 0;
				class Attenuation
				{
					start = 0;
					constant = 0.5;
					linear = 0.1;
					quadratic = 0.2;
					hardLimitStart = 60;
					hardLimitEnd = 90;
				};
				scale[] = {0};
			};
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Side";
			device = "Flashlight";
		};
	};
	class STB73_bipod_AUGA7_VGrip: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] AUG A7 Vertical Grip";
		descriptionShort = "Vertical foregrip";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_vgrip.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_vgrip_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_vgrip_CO.paa"};

		class ItemInfo: InventoryUnderItem_Base_F
		{
			mass = 4;
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Under";
			grip = "VGrip";
		};
	};
	class STB73_bipod_AUGA7_Handle: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] AUG A7 Underbarrel Handle";
		descriptionShort = "Underbarrel handle with built-in light";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_ubhandle.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_ubhandle_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_ubhandle_CO.paa"};

		class ItemInfo: InventoryUnderItem_Base_F
		{
			mass = 7;
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Under";
			grip = "Handle";
		};
	};
	class STB73_muzzle_AUGA7_snds: TCP_muzzle_snds_base
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] AUG A7 Suppressor";
		descriptionShort = "6.8 mm sound suppressor";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_suppressor.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_suppressor_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_suppressor_CO.paa"};


	};
	class STB73_bipod_AUGA7_M301: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] M301 Grenade Launcher";
		descriptionShort = "Underbarrel 40 mm grenade launcher";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_m301.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_m301_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_m301_CO.paa"};

		class ItemInfo: InventoryUnderItem_Base_F
		{
			mass = 39;
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Under";
			grip = "M301";
		};
	};
	class STB73_bipod_AUGA7_SCQS: ItemCore
	{
		author = AUTHOR;
		dlc = QUOTE(PREFIX);

		scope = 2;

		displayName = "[73] S-CQS Shotgun";
		descriptionShort = "Underbarrel 12 gauge shotgun";

		model = "z\73STB\addons\weapons\data\acc\AUGA7Attachments\AugA7_scqs.p3d";
		picture = "\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\icon_scqs_ca.paa";
		hiddenSelections[] = {"camo"};
		hiddenSelectionsTextures[] = {"z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\AugA7_scqs_CO.paa"};

		class ItemInfo: InventoryUnderItem_Base_F
		{
			mass = 47;
		};

		class XtdGearInfo
		{
			model = "STB73_ACE_AUGA7_Under";
			grip = "SCQS";
		};
	};
};
