// The drop menu, in the look of the green screens in the drop pods of Halo 3: ODST. fn_menu.sqf fills it.
#include "MenuBrand.hpp"

#define QUOTED(TEXT) Q(TEXT)
// Grid: 40 units fill the screen height, and UW keeps the units square on every screen shape and UI size
#define UH (safezoneH / 40)
#define UW (safezoneH / 40 * pixelW / pixelH)
#define GW(N) QUOTED((N) * UW)
#define GH(N) QUOTED((N) * UH)

// Panel size in units. GX and GY count from its top left corner
#define PANEL_W 52
#define PANEL_H 33
#define GX(N) QUOTED(safezoneX + safezoneW / 2 + ((N) - PANEL_W / 2) * UW)
#define GY(N) QUOTED(safezoneY + safezoneH / 2 + ((N) - PANEL_H / 2) * UH)

// fn_menu.sqf uses the same colors for what is picked
#define COLOR_CLEAR {0,0,0,0}
#define COLOR_CARD {0.02,0.17,0.155,0.9}
#define COLOR_LINE {0.13,0.42,0.375,1}
#define COLOR_TEXT {0.8,0.98,0.92,1}
#define COLOR_MUTED {0.4,0.7,0.63,1}
#define COLOR_AMBER {1,0.62,0.2,1}
#define COLOR_LABEL {0.33,0.86,0.73,1}

class RscText;
class RscPicture;
class RscPictureKeepAspect;
class RscButton;
class RscListBox;
class RscXSliderH;
class RscMapControl;
class RscControlsGroupNoScrollbars;

class STB73_DropPod_MenuText: RscText
{
	idc = -1;
	style = 0;
	shadow = 0;
	font = "RobotoCondensed";
	sizeEx = GH(0.9);
	colorText[] = COLOR_TEXT;
	colorBackground[] = COLOR_CLEAR;
};
class STB73_DropPod_MenuLabel: STB73_DropPod_MenuText
{
	font = "EtelkaMonospacePro";
	sizeEx = GH(0.7);
	h = GH(0.9);
	colorText[] = COLOR_LABEL;
};
class STB73_DropPod_MenuFill: STB73_DropPod_MenuText
{
	text = "";
};
class STB73_DropPod_MenuButton: RscButton
{
	idc = -1;
	style = 2;
	shadow = 0;
	text = "";
	font = "RobotoCondensedBold";
	sizeEx = GH(0.85);
	borderSize = 0;
	offsetX = 0;
	offsetY = 0;
	offsetPressedX = 0;
	offsetPressedY = 0;
	colorText[] = COLOR_TEXT;
	colorDisabled[] = COLOR_MUTED;
	colorBackground[] = COLOR_CLEAR;
	colorBackgroundActive[] = {1,0.62,0.2,0.12};
	colorBackgroundDisabled[] = COLOR_CLEAR;
	colorFocused[] = COLOR_CLEAR;
	colorFocused2[] = COLOR_CLEAR;
	colorShadow[] = COLOR_CLEAR;
	colorBorder[] = COLOR_CLEAR;
};
// A choice among a few. fn_menu.sqf finds the parts by idc and marks the one that is picked
class STB73_DropPod_MenuChoice: RscControlsGroupNoScrollbars
{
	idc = -1;
	w = GW(5.3);
	h = GH(1.7);
	class controls
	{
		class Border: STB73_DropPod_MenuFill
		{
			idc = 10;
			x = 0;
			y = 0;
			w = GW(5.3);
			h = GH(1.7);
			colorBackground[] = COLOR_LINE;
		};
		class Fill: STB73_DropPod_MenuFill
		{
			idc = 11;
			x = "pixelW";
			y = "pixelH";
			w = QUOTED(5.3 * UW - 2 * pixelW);
			h = QUOTED(1.7 * UH - 2 * pixelH);
			colorBackground[] = COLOR_CARD;
		};
		class Text: STB73_DropPod_MenuText
		{
			idc = 12;
			style = 2;
			font = "RobotoCondensedBold";
			sizeEx = GH(0.8);
			x = 0;
			y = 0;
			w = GW(5.3);
			h = GH(1.7);
		};
		class Button: STB73_DropPod_MenuButton
		{
			idc = 13;
			x = 0;
			y = 0;
			w = GW(5.3);
			h = GH(1.7);
			// Already when the button goes down: the menu is refreshed several times a second, and a click could get lost in it
			onMouseButtonDown = "['choose', ctrlParent (_this select 0), ctrlIDC ctrlParentControlsGroup (_this select 0)] call STB73_DropPod_fnc_menu";
			onButtonClick = "['choose', ctrlParent (_this select 0), ctrlIDC ctrlParentControlsGroup (_this select 0)] call STB73_DropPod_fnc_menu";
		};
	};
};
class STB73_DropPod_MenuSlider: RscXSliderH
{
	idc = -1;
	color[] = {1,0.62,0.2,0.7};
	colorActive[] = COLOR_AMBER;
	h = GH(0.9);
};

class STB73_DropPod_Menu
{
	idd = 73160;
	movingEnable = 0;
	enableSimulation = 1;
	onLoad = "['load', _this select 0] call STB73_DropPod_fnc_menu";

	class ControlsBackground
	{
		class Dim: STB73_DropPod_MenuFill
		{
			x = "safezoneX";
			y = "safezoneY";
			w = "safezoneW";
			h = "safezoneH";
			colorBackground[] = {0,0,0,0.6};
		};
		// Steel frame and screen, 1.2 units larger than the panel on every side
		class Screen: RscPicture
		{
			idc = -1;
			text = "\z\73STB\addons\droppod\data\menu_screen_ca.paa";
			x = GX(-1.2);
			y = GY(-1.2);
			w = GW(PANEL_W + 2.4);
			h = GH(PANEL_H + 2.4);
		};
		class Emblem: RscPictureKeepAspect
		{
			idc = -1;
			text = MENU_EMBLEM;
			x = GX(1);
			y = GY(0.8);
			w = GW(3.4);
			h = GH(3.4);
		};
		class Unit: STB73_DropPod_MenuLabel
		{
			text = MENU_UNIT;
			x = GX(4.8);
			y = GY(0.8);
			w = GW(30);
		};
		class Title: STB73_DropPod_MenuText
		{
			text = MENU_TITLE;
			font = "RobotoCondensedBold";
			sizeEx = GH(2);
			x = GX(4.8);
			y = GY(1.8);
			w = GW(30);
			h = GH(2.2);
		};
		class HeaderLine: STB73_DropPod_MenuFill
		{
			x = GX(1);
			y = GY(4.8);
			w = GW(50);
			h = "pixelH";
			colorBackground[] = COLOR_LINE;
		};
		class MapTitle: STB73_DropPod_MenuLabel
		{
			text = "LANDING SPOT";
			x = GX(1);
			y = GY(5.3);
			w = GW(12);
		};
		class MapBorder: STB73_DropPod_MenuFill
		{
			x = QUOTED(safezoneX + safezoneW / 2 + (1 - PANEL_W / 2) * UW - pixelW);
			y = QUOTED(safezoneY + safezoneH / 2 + (6.6 - PANEL_H / 2) * UH - pixelH);
			w = QUOTED(26 * UW + 2 * pixelW);
			h = QUOTED(21.7 * UH + 2 * pixelH);
			colorBackground[] = COLOR_LINE;
		};
		class PodsTitle: STB73_DropPod_MenuLabel
		{
			text = "PODS";
			x = GX(28.2);
			y = GY(5.3);
			w = GW(12);
		};
		class ShipTitle: PodsTitle
		{
			text = "DROP FROM";
			y = GY(18.5);
		};
		class HeightTitle: PodsTitle
		{
			text = "HEIGHT";
			y = GY(22);
		};
		class SpreadTitle: PodsTitle
		{
			text = "SPREAD";
			x = GX(40.2);
			y = GY(22);
			w = GW(6);
		};
		class CountdownTitle: PodsTitle
		{
			text = "COUNTDOWN";
			y = GY(24.9);
		};
		class FooterLine: HeaderLine
		{
			y = GY(29);
		};
	};

	class Controls
	{
		class Map: RscMapControl
		{
			idc = 1200;
			x = GX(1);
			y = GY(6.6);
			w = GW(26);
			h = GH(21.7);
			// Dark like the city map in ODST: land and water in blue-green, roads in amber
			maxSatelliteAlpha = 0;
			colorBackground[] = {0.03,0.17,0.17,1};
			colorOutside[] = {0.01,0.06,0.06,1};
			colorSea[] = {0.01,0.07,0.1,1};
			colorForest[] = {0.05,0.3,0.24,0.5};
			colorForestBorder[] = {0,0,0,0};
			colorRocks[] = {0.12,0.3,0.3,0.4};
			colorRocksBorder[] = {0,0,0,0};
			colorLevels[] = {0.4,0.7,0.63,0.8};
			colorCountlines[] = {0.13,0.42,0.375,0.45};
			colorMainCountlines[] = {0.18,0.55,0.48,0.7};
			colorCountlinesWater[] = {0.08,0.3,0.36,0.3};
			colorMainCountlinesWater[] = {0.08,0.3,0.36,0.5};
			colorPowerLines[] = {0.2,0.5,0.45,0.6};
			colorRailWay[] = {0.7,0.35,0.15,1};
			colorTracks[] = {0.45,0.28,0.08,0.4};
			colorTracksFill[] = {0.45,0.28,0.08,0.8};
			colorRoads[] = {0.5,0.3,0.08,0.6};
			colorRoadsFill[] = {0.55,0.34,0.1,1};
			colorMainRoads[] = {0.6,0.35,0.1,0.8};
			colorMainRoadsFill[] = {0.75,0.45,0.14,1};
			colorGrid[] = {0.33,0.86,0.73,0.45};
			colorGridMap[] = {0.33,0.86,0.73,0.18};
			colorNames[] = {0.8,0.98,0.92,0.9};
			colorText[] = {0.8,0.98,0.92,1};
			colorInactive[] = {0,0,0,0.3};
			onMouseButtonClick = "['map', ctrlParent (_this select 0), _this] call STB73_DropPod_fnc_menu";
			onDraw = "['draw', ctrlParent (_this select 0), _this select 0] call STB73_DropPod_fnc_menu";
		};
		class Grid: STB73_DropPod_MenuText
		{
			idc = 1201;
			style = 1;
			colorText[] = COLOR_AMBER;
			x = GX(13);
			y = GY(5.1);
			w = GW(14);
			h = GH(1.2);
		};
		class PodCount: Grid
		{
			idc = 1202;
			colorText[] = COLOR_MUTED;
			x = GX(38);
			w = GW(13);
		};
		class Pods: RscListBox
		{
			idc = 1500;
			shadow = 0;
			font = "RobotoCondensed";
			sizeEx = GH(0.9);
			rowHeight = GH(1.35);
			colorText[] = COLOR_TEXT;
			colorTextRight[] = COLOR_MUTED;
			colorBackground[] = COLOR_CARD;
			colorSelect[] = COLOR_TEXT;
			colorSelect2[] = COLOR_TEXT;
			colorSelectRight[] = COLOR_MUTED;
			colorSelect2Right[] = COLOR_MUTED;
			colorSelectBackground[] = COLOR_CARD;
			colorSelectBackground2[] = COLOR_CARD;
			colorPicture[] = COLOR_TEXT;
			tooltip = "Click a pod to leave it out or take it along. Empty pods can go too, with the weapons stored in them.";
			x = GX(28.2);
			y = GY(6.6);
			w = GW(22.8);
			h = GH(11.4);
			onLBSelChanged = "['pod', ctrlParent (_this select 0), _this select 1] call STB73_DropPod_fnc_menu";
		};
		// All pods, and one for each bay. fn_menu.sqf places them above the list if there are several bays
		class Bay0: STB73_DropPod_MenuChoice
		{
			idc = 2320;
			x = GX(28.2);
			y = GY(6.6);
		};
		class Bay1: Bay0
		{
			idc = 2321;
		};
		class Bay2: Bay0
		{
			idc = 2322;
		};
		class Bay3: Bay0
		{
			idc = 2323;
		};
		class Bay4: Bay0
		{
			idc = 2324;
		};
		class Bay5: Bay0
		{
			idc = 2325;
		};
		class Bay6: Bay0
		{
			idc = 2326;
		};
		class Ship0: STB73_DropPod_MenuChoice
		{
			idc = 2300;
			x = GX(28.2);
			y = GY(19.7);
			w = GW(7.4);
			class controls: controls
			{
				class Border: Border {w = GW(7.4);};
				class Fill: Fill {w = QUOTED(7.4 * UW - 2 * pixelW);};
				class Text: Text {w = GW(7.4);};
				class Button: Button {w = GW(7.4);};
			};
		};
		class Ship1: Ship0
		{
			idc = 2301;
			x = GX(35.9);
		};
		class Ship2: Ship0
		{
			idc = 2302;
			x = GX(43.6);
		};
		class Height: STB73_DropPod_MenuSlider
		{
			idc = 1900;
			tooltip = "Where the pods are let go. It burns through the atmosphere on the way, and the air brake opens at about 400 m.";
			x = GX(28.2);
			y = GY(23.2);
			w = GW(10.8);
			onSliderPosChanged = "['slider', ctrlParent (_this select 0)] call STB73_DropPod_fnc_menu";
		};
		class HeightText: STB73_DropPod_MenuText
		{
			idc = 1203;
			style = 1;
			x = GX(33);
			y = GY(21.8);
			w = GW(6);
			h = GH(1.2);
		};
		class Spread: Height
		{
			idc = 1901;
			tooltip = "How far apart the pods land.";
			x = GX(40.2);
		};
		class SpreadText: HeightText
		{
			idc = 1204;
			x = GX(45);
		};
		class Countdown0: STB73_DropPod_MenuChoice
		{
			idc = 2310;
			x = GX(28.2);
			y = GY(26.1);
		};
		class Countdown1: Countdown0
		{
			idc = 2311;
			x = GX(34.03);
		};
		class Countdown2: Countdown0
		{
			idc = 2312;
			x = GX(39.87);
		};
		class Countdown3: Countdown0
		{
			idc = 2313;
			x = GX(45.7);
		};
		class Status: STB73_DropPod_MenuText
		{
			idc = 1205;
			font = "RobotoCondensedBold";
			sizeEx = GH(1.05);
			x = GX(1);
			y = GY(30);
			w = GW(33);
			h = GH(1.8);
		};
		class Close: STB73_DropPod_MenuButton
		{
			idc = 2;
			text = "CLOSE";
			colorBackground[] = COLOR_CARD;
			colorFocused[] = COLOR_CARD;
			colorFocused2[] = COLOR_CARD;
			colorBackgroundActive[] = COLOR_LINE;
			x = GX(45.4);
			y = GY(1.5);
			w = GW(5);
			h = GH(1.8);
		};
		class Launch: Close
		{
			idc = 2200;
			text = "LAUNCH";
			font = "RobotoCondensedBold";
			sizeEx = GH(1.15);
			colorText[] = {0.05,0.04,0.02,1};
			colorBackground[] = COLOR_AMBER;
			colorFocused[] = COLOR_AMBER;
			colorFocused2[] = COLOR_AMBER;
			colorBackgroundActive[] = {1,0.75,0.4,1};
			colorBackgroundDisabled[] = COLOR_LINE;
			onButtonClick = "['launch', ctrlParent (_this select 0)] call STB73_DropPod_fnc_menu";
			x = GX(39.87);
			y = GY(29.9);
			w = GW(11.13);
			h = GH(2.1);
		};
	};
};
