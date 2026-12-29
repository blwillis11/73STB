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

	// One cloak shape per armor type of the M43/D and M43/A vests, the 73rd's and TCP's. TCP_fnc_equipmentTypeChange
	// swaps the worn cloak to baseEquipment + "_" + type when the vest changes; any other vest gets STB73_ReconCloak,
	// which clears them all. A vest must match one type only, TCP joins the names of all that match.
	// The Army's helmets add _Army to that name, for a hood draped over them. The other hood is draped over the ECH55D.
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
					indirectCompatibility = 1; // direct children only: all the other vests come from these classes too
					class compatibleItems
					{
						STB73_M43D_Light_Base = 1;
						TCP_V_M43D_Light_Base = 1;
						TCP_V_M43A_Light_Base = 1;
						TCP_V_M43A_Light_Olive = 1; // CoP_V_M43A_Light_Olive
					};
				};
				RECON_CLOAK_TYPE(Light,STB73_M43D_Light_1_Base = 1; TCP_V_M43D_Light_1_Base = 1; TCP_V_M43A_Light_1_Base = 1;);
				RECON_CLOAK_TYPE(Pads,STB73_M43D_Pads_1_Base = 1; TCP_V_M43D_Pads_1_Base = 1; TCP_V_M43A_Pads_1_Base = 1;);
				class ODST
				{
					indirectCompatibility = 2;
					class compatibleItems
					{
						STB73_M43D_ODST_1_Base = 1;
						// TCP's Breacher and Sharpshooter come from TCP_V_M43D_ODST_1_Base, so that one can't be listed
						TCP_V_M43D_ODST_1_Black = 1;
						TCP_V_M43D_ODST_1_1_Base = 1;
						TCP_V_M43D_ODST_1_2_Base = 1;
						TCP_V_M43D_ODST_2_Base = 1;
						// the ODST shape also clears the Gungnir shoulders
						TCP_V_M43A_GungnirS_1_Base = 1;
						TCP_V_M43A_GungnirL_1_Base = 1;
					};
				};
				RECON_CLOAK_TYPE(Sharpshooter,STB73_M43D_SHARPSHOOTER_1_Base = 1; TCP_V_M43D_SHARPSHOOTER_1_Base = 1;);
				RECON_CLOAK_TYPE(Breacher,STB73_M43D_BREACHER_1_Base = 1; TCP_V_M43D_BREACHER_1_Base = 1;);
				RECON_CLOAK_TYPE(A_BaseSec,STB73_M43D_BaseSec_Base = 1; TCP_V_M43A_BaseSec_1_Base = 1;);
			};
			// has to stay below Vest: the names are joined in this order, as in STB73_ReconCloak_ODST_Army
			class Headgear
			{
				RECON_CLOAK_TYPE(Army,TCP_H_Helmet_CH43A_Base = 1; TCP_H_Helmet_ECH43A_Base = 1; TCP_H_Helmet_ECH35J_Base = 1;);
			};
		};
	};
	RECON_CLOAK(None);
	RECON_CLOAK(Light);
	RECON_CLOAK(Pads);
	RECON_CLOAK(ODST);
	RECON_CLOAK(Sharpshooter);
	RECON_CLOAK(Breacher);
	RECON_CLOAK(A_BaseSec);
	RECON_CLOAK(Army);
	RECON_CLOAK(None_Army);
	RECON_CLOAK(Light_Army);
	RECON_CLOAK(Pads_Army);
	RECON_CLOAK(ODST_Army);
	RECON_CLOAK(Sharpshooter_Army);
	RECON_CLOAK(Breacher_Army);
	RECON_CLOAK(A_BaseSec_Army);
};
