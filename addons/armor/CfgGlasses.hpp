class cfgGlasses
{
    // Glasses configurations go here
    class None;
	class TCP_G_Balaclava_Base: None
	{
        hoa_sling_hideWhenSlung = 1; // 0-Nothing 1-Hide item when slung
        hoa_sling_slingWithHelmet = 0;
	};

	class TCP_G_Neck_Vacseal_Base;
	class TCP_G_Neck_Vacseal_Black : TCP_G_Neck_Vacseal_Base
	{
		CBRN_protectionLevel = "4";
		hoa_sling_hideWhenSlung = 1; // 0-Nothing 1-Hide item when slung
        hoa_sling_slingWithHelmet = 0;
	};
	class STB73_G_Neck_Vacseal_Black : TCP_G_Neck_Vacseal_Black
	{
		CBRN_protectionLevel = "4";
		hoa_sling_hideWhenSlung = 1; // 0-Nothing 1-Hide item when slung
        hoa_sling_slingWithHelmet = 0;
	};

	// One cloak shape per M43/D armor type. TCP_fnc_equipmentTypeChange swaps the worn cloak to
	// baseEquipment + "_" + type when the vest changes; any other vest gets STB73_ReconCloak, which clears them all.
	// To turn the cloak on, set scope = 2 here. The shapes below stay at 1, so they never show in an arsenal.
	class STB73_ReconCloak : None
	{
		author = AUTHOR;
		scope = 0;
		displayName = "[73] Recon Cloak";
		model = "z\73STB\addons\armor\data\facewear\data\reconHood\ReconCloak.p3d";
		identityTypes[] = {
        };
		class TCP_equipmentTypes
		{
			baseEquipment = "STB73_ReconCloak";
			class Vest
			{
				class None
				{
					indirectCompatibility = 1; // direct children only: every M43/D comes from this class
					class compatibleItems
					{
						STB73_M43D_Light_Base = 1;
					};
				};
				RECON_CLOAK_TYPE(Light,STB73_M43D_Light_1_Base);
				RECON_CLOAK_TYPE(Pads,STB73_M43D_Pads_1_Base);
				RECON_CLOAK_TYPE(ODST,STB73_M43D_ODST_1_Base);
				RECON_CLOAK_TYPE(Sharpshooter,STB73_M43D_SHARPSHOOTER_1_Base);
				RECON_CLOAK_TYPE(Breacher,STB73_M43D_BREACHER_1_Base);
			};
		};
	};
	RECON_CLOAK(None);
	RECON_CLOAK(Light);
	RECON_CLOAK(Pads);
	RECON_CLOAK(ODST);
	RECON_CLOAK(Sharpshooter);
	RECON_CLOAK(Breacher);
};
