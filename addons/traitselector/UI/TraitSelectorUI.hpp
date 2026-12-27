// Grid: 40 units fill the screen height, and UW keeps the units square on every screen shape and UI size
#define UH (safezoneH / 40)
#define UW (safezoneH / 40 * pixelW / pixelH)
#define GW(N) QUOTE((N) * UW)
#define GH(N) QUOTE((N) * UH)

// Panel size in units. GX and GY count from its top left corner
#define PANEL_W 48
#define PANEL_H 28
#define GX(N) QUOTE(safezoneX + safezoneW / 2 + ((N) - PANEL_W / 2) * UW)
#define GY(N) QUOTE(safezoneY + safezoneH / 2 + ((N) - PANEL_H / 2) * UH)

// Colors from the unit website. fn_updateScreen.sqf uses the same ones for the cards
#define COLOR_CLEAR {0,0,0,0}
#define COLOR_PANEL {0.024,0.039,0.063,0.97}
#define COLOR_CARD {0.047,0.071,0.102,1}
#define COLOR_LINE {0.165,0.188,0.22,1}
#define COLOR_TEXT {0.91,0.925,0.945,1}
#define COLOR_MUTED {0.561,0.608,0.678,1}
#define COLOR_GOLD {0.831,0.686,0.216,1}
#define COLOR_CYAN {0.455,0.827,0.894,1}

class RscText;
class RscPicture;
class RscPictureKeepAspect;
class RscButton;
class RscListBox;
class RscControlsGroupNoScrollbars;

class STB73_TraitText: RscText
{
	idc = -1;
	style = 0;
	shadow = 0;
	font = "RobotoCondensed";
	sizeEx = GH(0.9);
	colorText[] = COLOR_TEXT;
	colorBackground[] = COLOR_CLEAR;
};
class STB73_TraitLabel: STB73_TraitText
{
	font = "EtelkaMonospacePro";
	sizeEx = GH(0.7);
	colorText[] = COLOR_CYAN;
};
class STB73_TraitFill: STB73_TraitText
{
	text = "";
};
class STB73_TraitButton: RscButton
{
	idc = -1;
	style = 2;
	shadow = 0;
	text = "";
	font = "PuristaSemibold";
	sizeEx = GH(0.85);
	borderSize = 0;
	offsetX = 0;
	offsetY = 0;
	offsetPressedX = 0;
	offsetPressedY = 0;
	colorText[] = COLOR_TEXT;
	colorBackground[] = COLOR_CLEAR;
	colorBackgroundActive[] = {0.831,0.686,0.216,0.12};
	colorBackgroundDisabled[] = COLOR_CLEAR;
	colorFocused[] = COLOR_CLEAR;
	colorFocused2[] = COLOR_CLEAR;
	colorShadow[] = COLOR_CLEAR;
	colorBorder[] = COLOR_CLEAR;
};

// One trait. fn_updateScreen.sqf finds the parts by idc and marks the card that matches the player
class STB73_TraitCard: RscControlsGroupNoScrollbars
{
	idc = -1;
	w = GW(14.6);
	h = GH(8.2);
	class controls
	{
		class Border: STB73_TraitFill
		{
			idc = 10;
			x = 0;
			y = 0;
			w = GW(14.6);
			h = GH(8.2);
			colorBackground[] = COLOR_LINE;
		};
		class Fill: STB73_TraitFill
		{
			idc = 11;
			x = "pixelW";
			y = "pixelH";
			w = QUOTE(14.6 * UW - 2 * pixelW);
			h = QUOTE(8.2 * UH - 2 * pixelH);
			colorBackground[] = COLOR_CARD;
		};
		class Icon: RscPictureKeepAspect
		{
			idc = 12;
			text = "";
			x = GW(0.8);
			y = GH(1.8);
			w = GW(4.6);
			h = GH(4.6);
			colorText[] = COLOR_TEXT;
		};
		class Badge: STB73_TraitLabel
		{
			idc = 13;
			style = 1;
			text = "";
			x = GW(8.6);
			y = GH(0.4);
			w = GW(5.6);
			h = GH(0.9);
			colorText[] = COLOR_GOLD;
		};
		class Title: STB73_TraitText
		{
			font = "PuristaSemibold";
			sizeEx = GH(1.15);
			x = GW(5.8);
			y = GH(1.7);
			w = GW(8.6);
			h = GH(1.4);
		};
		class Description: STB73_TraitText
		{
			style = 528; // several lines, no frame
			lineSpacing = 1;
			colorText[] = COLOR_MUTED;
			x = GW(5.8);
			y = GH(3.2);
			w = GW(8.4);
			h = GH(4);
		};
		class Button: STB73_TraitButton
		{
			x = 0;
			y = 0;
			w = GW(14.6);
			h = GH(8.2);
		};
	};
};

class STB73_TraitSelector_UI
{
	idd = 73150;
	movingEnable = 0;
	onLoad = "_this call STB73_fnc_loadScreen";

	class ControlsBackground
	{
		class Dim: STB73_TraitFill
		{
			x = "safezoneX";
			y = "safezoneY";
			w = "safezoneW";
			h = "safezoneH";
			colorBackground[] = {0,0,0,0.45};
		};
		class PanelBorder: STB73_TraitFill
		{
			x = GX(0);
			y = GY(0);
			w = GW(PANEL_W);
			h = GH(PANEL_H);
			colorBackground[] = COLOR_LINE;
		};
		class Panel: STB73_TraitFill
		{
			x = QUOTE(safezoneX + safezoneW / 2 - PANEL_W / 2 * UW + pixelW);
			y = QUOTE(safezoneY + safezoneH / 2 - PANEL_H / 2 * UH + pixelH);
			w = QUOTE(PANEL_W * UW - 2 * pixelW);
			h = QUOTE(PANEL_H * UH - 2 * pixelH);
			colorBackground[] = COLOR_PANEL;
		};
		class GoldLine: STB73_TraitFill
		{
			x = GX(0);
			y = GY(0);
			w = GW(PANEL_W);
			h = GH(0.1);
			colorBackground[] = COLOR_GOLD;
		};
		class Emblem: RscPictureKeepAspect
		{
			idc = -1;
			text = "\z\73STB\addons\main\UI\73odstSTB.paa";
			x = GX(1);
			y = GY(0.8);
			w = GW(3.4);
			h = GH(3.4);
		};
		class Unit: STB73_TraitLabel
		{
			text = "73RD SHOCK TROOPER BATTALION";
			x = GX(4.8);
			y = GY(0.8);
			w = GW(26);
			h = GH(0.9);
		};
		class Title: STB73_TraitText
		{
			text = "TRAIT SELECTOR";
			font = "PuristaSemibold";
			sizeEx = GH(2);
			x = GX(4.8);
			y = GY(1.8);
			w = GW(26);
			h = GH(2.2);
		};
		class HeaderLine: STB73_TraitFill
		{
			x = GX(1);
			y = GY(4.8);
			w = GW(46);
			h = "pixelH";
			colorBackground[] = COLOR_LINE;
		};
		class Hint: STB73_TraitText
		{
			text = "Pick one. It replaces the traits you have now.";
			colorText[] = COLOR_MUTED;
			x = GX(1);
			y = GY(5.2);
			w = GW(29.8);
			h = GH(1.2);
		};
		class LogTitle: STB73_TraitLabel
		{
			text = "TRAIT LOG";
			x = GX(31.8);
			y = GY(5.3);
			w = GW(15.2);
			h = GH(1);
		};
		class FooterLine: HeaderLine
		{
			y = GY(24.4);
		};
		class CurrentLabel: STB73_TraitLabel
		{
			text = "YOUR TRAITS";
			x = GX(1);
			y = GY(24.9);
			w = GW(14);
			h = GH(0.9);
		};
	};

	class Controls
	{
		class Close: STB73_TraitButton
		{
			idc = 2200;
			text = "CLOSE";
			onButtonClick = "['Close'] call STB73_fnc_switchScreen";
			colorBackground[] = COLOR_CARD;
			colorFocused[] = COLOR_CARD;
			colorFocused2[] = COLOR_CARD;
			colorBackgroundActive[] = {0.165,0.188,0.22,1};
			x = GX(42);
			y = GY(1.5);
			w = GW(5);
			h = GH(1.8);
		};
		class CLS: STB73_TraitCard
		{
			idc = 2210;
			x = GX(1);
			y = GY(6.8);
			class controls: controls
			{
				class Border: Border {};
				class Fill: Fill {};
				class Icon: Icon
				{
					text = "\z\73STB\addons\traitSelector\Textures\Icons\CLS.paa";
				};
				class Badge: Badge {};
				class Title: Title
				{
					text = "CLS";
				};
				class Description: Description
				{
					text = "Combat lifesaver. Makes you a medic in ACE.";
				};
				class Button: Button
				{
					onButtonClick = "['CLS'] call STB73_fnc_giveTraits";
				};
			};
		};
		class Doctor: STB73_TraitCard
		{
			idc = 2211;
			x = GX(16.2);
			y = GY(6.8);
			class controls: controls
			{
				class Border: Border {};
				class Fill: Fill {};
				class Icon: Icon
				{
					text = "\z\73STB\addons\traitSelector\Textures\Icons\Doctor.paa";
				};
				class Badge: Badge {};
				class Title: Title
				{
					text = "DOCTOR";
				};
				class Description: Description
				{
					text = "Makes you a doctor in ACE, the highest medical level.";
				};
				class Button: Button
				{
					onButtonClick = "['Doctor'] call STB73_fnc_giveTraits";
				};
			};
		};
		class Engineer: STB73_TraitCard
		{
			idc = 2212;
			x = GX(1);
			y = GY(15.6);
			class controls: controls
			{
				class Border: Border {};
				class Fill: Fill {};
				class Icon: Icon
				{
					text = "\z\73STB\addons\traitSelector\Textures\Icons\Engineer.paa";
				};
				class Badge: Badge {};
				class Title: Title
				{
					text = "ENGINEER";
				};
				class Description: Description
				{
					text = "Makes you an engineer and an explosives specialist in ACE.";
				};
				class Button: Button
				{
					onButtonClick = "['Engineer'] call STB73_fnc_giveTraits";
				};
			};
		};
		class NoTraits: STB73_TraitCard
		{
			idc = 2213;
			x = GX(16.2);
			y = GY(15.6);
			class controls: controls
			{
				class Border: Border {};
				class Fill: Fill {};
				class Icon: Icon
				{
					text = "\z\73STB\addons\traitSelector\Textures\Icons\None.paa";
				};
				class Badge: Badge {};
				class Title: Title
				{
					text = "NO TRAITS";
				};
				class Description: Description
				{
					text = "Removes your medic, engineer and explosives traits.";
				};
				class Button: Button
				{
					onButtonClick = "['None'] call STB73_fnc_giveTraits";
				};
			};
		};
		class Log: RscListBox
		{
			idc = 1500;
			shadow = 0;
			font = "RobotoCondensed";
			sizeEx = GH(0.85);
			rowHeight = GH(1.3);
			colorText[] = COLOR_TEXT;
			colorTextRight[] = COLOR_MUTED;
			colorBackground[] = COLOR_CARD;
			colorSelect[] = COLOR_TEXT;
			colorSelect2[] = COLOR_TEXT;
			colorSelectRight[] = COLOR_MUTED;
			colorSelect2Right[] = COLOR_MUTED;
			colorSelectBackground[] = COLOR_LINE;
			colorSelectBackground2[] = COLOR_LINE;
			x = GX(31.8);
			y = GY(6.8);
			w = GW(15.2);
			h = GH(17);
		};
		class Current: STB73_TraitText
		{
			idc = 2300;
			font = "PuristaSemibold";
			sizeEx = GH(1.15);
			colorText[] = COLOR_GOLD;
			x = GX(1);
			y = GY(25.8);
			w = GW(20);
			h = GH(1.4);
		};
		class Feedback: STB73_TraitText
		{
			idc = 2301;
			style = 1;
			x = GX(22);
			y = GY(25.8);
			w = GW(25);
			h = GH(1.4);
		};
	};
};
