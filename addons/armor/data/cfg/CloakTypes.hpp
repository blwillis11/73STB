// Which vest and helmet go with which shape of the Recon Cloak, for TCP_equipmentTypes in CfgGlasses.hpp.
// Every color includes it, because Arma does not count inherited classes when TCP goes through them.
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
