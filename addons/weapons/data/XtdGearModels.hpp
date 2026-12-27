class XtdGearModels
{
    class CfgWeapons 
    {
		class STB73_ACE_M45
		{
			label= "[73] M45 Tactical Shotgun";
			author="73rd S-4 Team";
			options[] = 
			{
				"Variant"
			};
			class Variant
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
                label= "Variants";
                values[]= 
				{
					"M45",
					"M45A",
					"M45ATAC",
					"M45TAC",
					"M45E"
				};
			};
		};
		class STB73_ACE_MA_AR
		{
			label= "[73] MA Series Assault Rifle";
			author="73rd S-4 Team";
			options[] =
			{
				"variant",
				"grenadeLauncher"
			};
			class variant
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
                label= "Variants";
                values[]=
				{
					"MA37",
					"MA37K",
					"MA40",
					"MA5B",
					"MA5C",
					"MA5K"
				};
			};
			class grenadeLauncher
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
				label= "Grenade Launcher";
				values[]=
				{
					"None",
					"M301"
				};
			};
		};
		class STB73_ACE_BR
		{
			label= "[73] BR series Battle Rifle";
			author="73rd S-4 Team";
			options[] =
			{
				"Variant"
			};
			class Variant
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
                label= "Variants";
                values[]=
				{
					"BR55",
					"BR55_HB",
					"XBR55"
				};
			};
		};
		class STB73_ACE_M7
		{
			label= "[73] M7 SMG";
			author="73rd S-4 Team";
			options[] =
			{
				"Variant"
			};
			class Variant
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
                label= "Variants";
                values[]=
				{
					"Standard",
					"Salmon",
					"Vargas",
					"Solaman"
				};
			};
		};
		class STB73_ACE_HVAP1
		{
			label= "[73] HVAP-1";
			author="73rd S-4 Team";
			options[] =
			{
				"stock"
			};
			class stock
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
				label= "Stock";
				values[]=
				{
					"Standard",
					"None"
				};
				class None
				{
					label= "No Stock";
				};
			};
		};
		class STB73_ACE_AUGA7
		{
			label= "[73] AUG A7";
			author="73rd S-4 Team";
			options[] =
			{
				"barrel"
			};
			class barrel
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
				label= "Barrel";
				values[]=
				{
					"Full",
					"Handle",
					"Short",
					"SMG"
				};
				class Full
				{
					label= "Full Length";
				};
				class Handle
				{
					label= "Full Length + Top Handle";
				};
				class Short
				{
					label= "Integral Suppressor";
				};
				class SMG
				{
					label= "Short Barrel, 5x23 SMG";
				};
			};
		};
		class STB73_ACE_AUGA7_Optics
		{
			label= "[73] AUG A7 Optics";
			author="73rd S-4 Team";
			options[] =
			{
				"sight"
			};
			class sight
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
				label= "Sight";
				values[]=
				{
					"RDSV3",
					"RDSCQB",
					"RDSV3X2",
					"EVOSB",
					"EVOSD"
				};
				class RDSV3
				{
					label= "RDS V3";
				};
				class RDSCQB
				{
					label= "RDS CQB";
				};
				class RDSV3X2
				{
					label= "RDS V3 + X2 Magnifier";
				};
				class EVOSB
				{
					label= "EVOS-B X2";
				};
				class EVOSD
				{
					label= "EVOS-D X3";
				};
			};
		};
		class STB73_ACE_AUGA7_Side
		{
			label= "[73] AUG A7 Side Rail";
			author="73rd S-4 Team";
			options[] =
			{
				"device"
			};
			class device
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
				label= "Device";
				values[]=
				{
					"Flashlight",
					"PEQ"
				};
				class Flashlight
				{
					label= "Flashlight";
				};
				class PEQ
				{
					label= "AN/PEQ";
				};
			};
		};
		class STB73_ACE_AUGA7_Under
		{
			label= "[73] AUG A7 Underbarrel";
			author="73rd S-4 Team";
			options[] =
			{
				"grip"
			};
			class grip
			{
				alwaysSelectable=1;
				changeingame=0;
				changedelay=0;
				label= "Underbarrel";
				values[]=
				{
					"VGrip",
					"Handle",
					"M301",
					"SCQS"
				};
				class VGrip
				{
					label= "Vertical Grip";
				};
				class Handle
				{
					label= "Underbarrel Handle";
				};
				class M301
				{
					label= "M301 Grenade Launcher";
				};
				class SCQS
				{
					label= "S-CQS Shotgun";
				};
			};
		};
	};
	class cfgVehicles
	{
	};
};
