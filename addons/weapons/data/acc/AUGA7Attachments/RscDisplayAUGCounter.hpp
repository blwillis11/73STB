// Live screen of the top handle's ammo counter. Shown on the model by the texture
// #(rgb,1024,1024,1)ui(stb73_rscdisplayaugcounter,stb73_rscdisplayaugcounter,"co")
#define COUNTER_ART(file) QUOTE(\z\73STB\addons\weapons\data\acc\AUGA7Attachments\data\ui\file)
#define COUNTER_COLOR {0.15, 0.62, 1, 1}

class RscPicture;
class STB73_RscDisplayAUGCounter
{
	idd = -1;
	onLoad = "_this call STB73_fnc_augCounterInit;";

	class controlsBackground
	{
		// Solid black behind everything, so sunlight cannot wash the screen out
		class Black: RscPicture
		{
			idc = -1;
			text = "#(argb,8,8,3)color(0,0,0,1)";
			x = "safeZoneX";
			y = "safeZoneY";
			w = "safeZoneW";
			h = "safeZoneH";
		};
		class Background: RscPicture
		{
			idc = 1100;
			text = COUNTER_ART(counter_bg_ca.paa);
			colorText[] = COUNTER_COLOR;
			x = "safeZoneX";
			y = "safeZoneY";
			w = "safeZoneW";
			h = "safeZoneH";
		};
	};
	class controls
	{
		class Tens: RscPicture
		{
			idc = 1101;
			text = COUNTER_ART(counter_0_ca.paa);
			colorText[] = COUNTER_COLOR;
			x = "safeZoneX + safeZoneW * 0.3251";
			y = "safeZoneY + safeZoneH * 0.5397";
			w = "safeZoneW * 0.1680";
			h = "safeZoneH * 0.2521";
		};
		class Ones: Tens
		{
			idc = 1102;
			x = "safeZoneX + safeZoneW * 0.5069";
		};
		class Compass: RscPicture
		{
			idc = 1103;
			text = COUNTER_ART(counter_arrow_ca.paa);
			colorText[] = COUNTER_COLOR;
			x = "safeZoneX + safeZoneW * 0.3877";
			y = "safeZoneY + safeZoneH * 0.1781";
			w = "safeZoneW * 0.2247";
			h = "safeZoneH * 0.2247";
		};
	};
};

// Live data in the sights. "ca" keeps the background see-through. Layout of the texture (the models show one block each):
//   rounds left | range in metres      top quarter
//   compass heading                    second quarter
//   magazine bar, 14 segments          lower half, left edge
#define READOUT_COLOR {0.44, 0.77, 0.745, 0.9}
#define READOUT_GLYPH(n,px,py) class D##n: RscPicture { idc = n; text = ""; colorText[] = READOUT_COLOR; x = QUOTE(safeZoneX + safeZoneW * px); y = QUOTE(safeZoneY + safeZoneH * py); w = "safeZoneW * 0.125"; h = "safeZoneH * 0.25"; }
#define READOUT_SEGMENT(n,py) class D##n: RscPicture { idc = n; text = COUNTER_ART(hud_seg_ca.paa); colorText[] = READOUT_COLOR; x = "safeZoneX"; y = QUOTE(safeZoneY + safeZoneH * py); w = "safeZoneW * 0.05"; h = "safeZoneH * 0.0357"; }
class STB73_RscDisplayAUGReadout
{
	idd = -1;
	onLoad = "_this call STB73_fnc_augReadoutInit;";

	class controls
	{
		// Rounds
		READOUT_GLYPH(1201,0.125,0);
		READOUT_GLYPH(1202,0.25,0);

		// Range
		READOUT_GLYPH(1203,0.5,0);
		READOUT_GLYPH(1204,0.625,0);
		READOUT_GLYPH(1205,0.75,0);
		class Unit: D1205
		{
			idc = 1206;
			text = COUNTER_ART(hud_m_ca.paa);
			x = "safeZoneX + safeZoneW * 0.875";
		};

		// Heading: point of the compass, degrees
		READOUT_GLYPH(1211,0.15625,0.25);
		READOUT_GLYPH(1212,0.28125,0.25);
		READOUT_GLYPH(1213,0.46875,0.25);
		READOUT_GLYPH(1214,0.59375,0.25);
		READOUT_GLYPH(1215,0.71875,0.25);

		// Magazine, full at the top
		READOUT_SEGMENT(1221,0.5000);
		READOUT_SEGMENT(1222,0.5357);
		READOUT_SEGMENT(1223,0.5714);
		READOUT_SEGMENT(1224,0.6071);
		READOUT_SEGMENT(1225,0.6429);
		READOUT_SEGMENT(1226,0.6786);
		READOUT_SEGMENT(1227,0.7143);
		READOUT_SEGMENT(1228,0.7500);
		READOUT_SEGMENT(1229,0.7857);
		READOUT_SEGMENT(1230,0.8214);
		READOUT_SEGMENT(1231,0.8571);
		READOUT_SEGMENT(1232,0.8929);
		READOUT_SEGMENT(1233,0.9286);
		READOUT_SEGMENT(1234,0.9643);
	};
};
