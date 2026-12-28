// Zeus windows of the Pelican Resupply, Pelican Air Assault and ODST Drop modules. Same look as the trait selector.

// Grid: 40 units fill the screen height, and UW keeps the units square on every screen shape and UI size
#define UH (safezoneH / 40)
#define UW (safezoneH / 40 * pixelW / pixelH)
#define GW(N) QUOTE((N) * UW)
#define GH(N) QUOTE((N) * UH)

// Positions in units from the top left corner of a centered panel. Each window sets its own PANEL_W and PANEL_H
#define GX(N,W) QUOTE(safezoneX + safezoneW / 2 + ((N) - (W) / 2) * UW)
#define GY(N,H) QUOTE(safezoneY + safezoneH / 2 + ((N) - (H) / 2) * UH)

#define COLOR_CLEAR {0,0,0,0}
#define COLOR_PANEL {0.024,0.039,0.063,0.97}
#define COLOR_CARD {0.047,0.071,0.102,1}
#define COLOR_LINE {0.165,0.188,0.22,1}
#define COLOR_TEXT {0.91,0.925,0.945,1}
#define COLOR_MUTED {0.561,0.608,0.678,1}
#define COLOR_GOLD {0.831,0.686,0.216,1}
#define COLOR_CYAN {0.455,0.827,0.894,1}

class RscText;
class RscPictureKeepAspect;
class RscButton;
class RscCombo;

class STB73_ZeusText: RscText
{
	idc = -1;
	style = 0;
	shadow = 0;
	font = "RobotoCondensed";
	sizeEx = GH(0.9);
	h = GH(1.2);
	colorText[] = COLOR_TEXT;
	colorBackground[] = COLOR_CLEAR;
};
class STB73_ZeusLabel: STB73_ZeusText
{
	font = "EtelkaMonospacePro";
	sizeEx = GH(0.7);
	h = GH(1.2); // a tighter box cuts off the top of the letters at some positions
	colorText[] = COLOR_CYAN;
};
class STB73_ZeusFill: STB73_ZeusText
{
	text = "";
};
class STB73_ZeusButton: RscButton
{
	idc = -1;
	style = 2;
	shadow = 0;
	font = "PuristaSemibold";
	sizeEx = GH(0.85);
	h = GH(1.8);
	borderSize = 0;
	offsetX = 0;
	offsetY = 0;
	offsetPressedX = 0;
	offsetPressedY = 0;
	colorText[] = COLOR_TEXT;
	colorBackground[] = COLOR_CARD;
	colorBackgroundActive[] = COLOR_LINE;
	colorBackgroundDisabled[] = COLOR_CLEAR;
	colorFocused[] = COLOR_CARD;
	colorFocused2[] = COLOR_CARD;
	colorShadow[] = COLOR_CLEAR;
	colorBorder[] = COLOR_CLEAR;
};
class STB73_ZeusCombo: RscCombo
{
	shadow = 0;
	font = "RobotoCondensed";
	sizeEx = GH(0.9);
	h = GH(1.6);
	wholeHeight = GH(14);
	colorText[] = COLOR_TEXT;
	colorBackground[] = {0.082,0.114,0.157,1};
	colorSelect[] = COLOR_GOLD;
	colorSelectBackground[] = COLOR_LINE;
	colorActive[] = COLOR_GOLD;
	colorDisabled[] = COLOR_MUTED;
};

// Panel, header and lines. Sizes come from PANEL_W and PANEL_H
#define ZEUS_PANEL \
	class PanelBorder: STB73_ZeusFill \
	{ \
		x = GX(0,PANEL_W); \
		y = GY(0,PANEL_H); \
		w = GW(PANEL_W); \
		h = GH(PANEL_H); \
		colorBackground[] = COLOR_LINE; \
	}; \
	class Panel: STB73_ZeusFill \
	{ \
		x = QUOTE(safezoneX + safezoneW / 2 - PANEL_W / 2 * UW + pixelW); \
		y = QUOTE(safezoneY + safezoneH / 2 - PANEL_H / 2 * UH + pixelH); \
		w = QUOTE(PANEL_W * UW - 2 * pixelW); \
		h = QUOTE(PANEL_H * UH - 2 * pixelH); \
		colorBackground[] = COLOR_PANEL; \
	}; \
	class GoldLine: STB73_ZeusFill \
	{ \
		x = GX(0,PANEL_W); \
		y = GY(0,PANEL_H); \
		w = GW(PANEL_W); \
		h = GH(0.1); \
		colorBackground[] = COLOR_GOLD; \
	}; \
	class Emblem: RscPictureKeepAspect \
	{ \
		idc = -1; \
		text = "\z\73STB\addons\main\UI\73odstSTB.paa"; \
		x = GX(1,PANEL_W); \
		y = GY(0.8,PANEL_H); \
		w = GW(3.4); \
		h = GH(3.4); \
	}; \
	class Unit: STB73_ZeusLabel \
	{ \
		text = "73RD SHOCK TROOPER BATTALION"; \
		x = GX(4.8,PANEL_W); \
		y = GY(0.6,PANEL_H); \
		w = GW(PANEL_W - 11.2); \
	}; \
	class HeaderLine: STB73_ZeusFill \
	{ \
		x = GX(1,PANEL_W); \
		y = GY(4.8,PANEL_H); \
		w = GW(PANEL_W - 2); \
		h = "pixelH"; \
		colorBackground[] = COLOR_LINE; \
	}; \
	class FooterLine: HeaderLine \
	{ \
		y = GY(PANEL_H - 3.6,PANEL_H); \
	};

#define PANEL_W 44
#define PANEL_H 28.4
class STB73_ZeusDisplay_PelicanResupply
{
	idd = 27000;
	movingEnable = 0;
	class ControlsBackground
	{
		ZEUS_PANEL
		class Title: STB73_ZeusText
		{
			text = "PELICAN RESUPPLY";
			font = "PuristaSemibold";
			sizeEx = GH(2);
			x = GX(4.8,PANEL_W);
			y = GY(1.8,PANEL_H);
			w = GW(PANEL_W - 11.2);
			h = GH(2.2);
		};
		class Hint: STB73_ZeusText
		{
			text = "A vehicle or crate is dropped instead of the supply pods.";
			colorText[] = COLOR_MUTED;
			x = GX(1,PANEL_W);
			y = GY(5.2,PANEL_H);
			w = GW(PANEL_W - 2);
		};
		class ApproachLabel: STB73_ZeusLabel
		{
			text = "APPROACH FROM";
			x = GX(1,PANEL_W);
			y = GY(6.7,PANEL_H);
			w = GW(20.5);
		};
		class DistanceLabel: STB73_ZeusLabel
		{
			text = "SPAWN DISTANCE";
			x = GX(1,PANEL_W);
			y = GY(9.6,PANEL_H);
			w = GW(20.5);
		};
		class ExitLabel: STB73_ZeusLabel
		{
			text = "EXIT DIRECTION";
			x = GX(1,PANEL_W);
			y = GY(12.5,PANEL_H);
			w = GW(20.5);
		};
		class StyleLabel: STB73_ZeusLabel
		{
			text = "PELICAN STYLE";
			x = GX(1,PANEL_W);
			y = GY(15.4,PANEL_H);
			w = GW(20.5);
		};
		class HeightLabel: STB73_ZeusLabel
		{
			text = "FLY IN HEIGHT";
			x = GX(1,PANEL_W);
			y = GY(18.3,PANEL_H);
			w = GW(20.5);
		};
		class SideLabel: STB73_ZeusLabel
		{
			text = "SIDE";
			x = GX(1,PANEL_W);
			y = GY(21.2,PANEL_H);
			w = GW(20.5);
		};
		class VehicleLabel: STB73_ZeusLabel
		{
			text = "VEHICLE OR CRATE";
			x = GX(22.5,PANEL_W);
			y = GY(6.7,PANEL_H);
			w = GW(20.5);
		};
		class PodsLabel: STB73_ZeusLabel
		{
			text = "SUPPLY PODS";
			x = GX(22.5,PANEL_W);
			y = GY(9.6,PANEL_H);
			w = GW(20.5);
		};
	};
	class Controls
	{
		class Approach: STB73_ZeusCombo
		{
			idc = 2100;
			x = GX(1,PANEL_W);
			y = GY(7.9,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (_x select 0); (_this select 0) lbSetValue [_i, (_x select 1)];} forEach [['North',0],['North-East',45],['East',90],['South-East',135],['South',180],['South-West',225],['West',270],['North-West',315]]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 0);";
		};
		class Distance: STB73_ZeusCombo
		{
			idc = 2101;
			x = GX(1,PANEL_W);
			y = GY(10.8,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (str _x + 'm'); (_this select 0) lbSetValue [_i, _x];} forEach [3000,4000,5000,6000,7000,8000,9000,10000,11000,12000,13000,14000,15000]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 1);";
		};
		class Exit: STB73_ZeusCombo
		{
			idc = 2102;
			x = GX(1,PANEL_W);
			y = GY(13.7,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (_x select 0); (_this select 0) lbSetValue [_i, (_x select 1)];} forEach [['North',0],['North-East',45],['East',90],['South-East',135],['South',180],['South-West',225],['West',270],['North-West',315]]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 2);";
		};
		class Style: STB73_ZeusCombo
		{
			idc = 2103;
			x = GX(1,PANEL_W);
			y = GY(16.6,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (_x select 0); _i = (_this select 0) lbSetData [_i, (_x select 1)];} forEach [['Standard','standard']]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 3);";
		};
		class Height: STB73_ZeusCombo
		{
			idc = 2104;
			x = GX(1,PANEL_W);
			y = GY(19.5,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (str _x + 'm'); _i = (_this select 0) lbSetValue [_i, _x];} forEach [20,30,40,50,60,70,80,90,100,110,120,130,140,150,200,300,400,500]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 4);";
		};
		class Side: STB73_ZeusCombo
		{
			idc = 2105;
			x = GX(1,PANEL_W);
			y = GY(22.4,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd _x; _i = (_this select 0) lbSetData [_i, _x];} forEach ['WEST','EAST','INDEPENDENT','CIVILIAN']; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 5);";
		};
		class Vehicle: STB73_ZeusCombo
		{
			idc = 2108;
			x = GX(22.5,PANEL_W);
			y = GY(7.9,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'vehicle' >> 'values' >> _x >> 'name'))); (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'vehicle' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'vehicle' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 8);";
		};
		class Pod1: STB73_ZeusCombo
		{
			idc = 2109;
			x = GX(22.5,PANEL_W);
			y = GY(10.8,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Pod 1: ' + (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values' >> _x >> 'name'))); _i = (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box2' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 9);";
		};
		class Pod2: STB73_ZeusCombo
		{
			idc = 2110;
			x = GX(22.5,PANEL_W);
			y = GY(12.92,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Pod 2: ' + (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values' >> _x >> 'name'))); _i = (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box2' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 10);";
		};
		class Pod3: STB73_ZeusCombo
		{
			idc = 2111;
			x = GX(22.5,PANEL_W);
			y = GY(15.04,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Pod 3: ' + (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values' >> _x >> 'name'))); _i = (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box2' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 11);";
		};
		class Pod4: STB73_ZeusCombo
		{
			idc = 2112;
			x = GX(22.5,PANEL_W);
			y = GY(17.16,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Pod 4: ' + (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values' >> _x >> 'name'))); _i = (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box2' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 12);";
		};
		class Pod5: STB73_ZeusCombo
		{
			idc = 2113;
			x = GX(22.5,PANEL_W);
			y = GY(19.28,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Pod 5: ' + (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values' >> _x >> 'name'))); _i = (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box2' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 13);";
		};
		class Pod6: STB73_ZeusCombo
		{
			idc = 2114;
			x = GX(22.5,PANEL_W);
			y = GY(21.4,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Pod 6: ' + (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values' >> _x >> 'name'))); _i = (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box2' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'box1' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetCurSel ((profileNamespace getVariable ['STB73_Zeus_PelicanReSup',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 14);";
		};
		class Close: STB73_ZeusButton
		{
			text = "CLOSE";
			onButtonClick = "_arrayNumber = []; { _n = lbCurSel (_x select 0); _arrayNumber pushBack _n; } forEach [ [2100,'spawnDir'],[2101,'distance'],[2102,'exitDir'],[2103,'Pelican_Unarmed_Colour'],[2104,'flyInHeight'],[2105,'side'],[2106,'code'],[2107,'gunner'],[2108,'vehicle'],[2109,'box1'],[2110,'box2'],[2111,'box3'],[2112,'box4'],[2113,'box5'],[2114,'box6']  ]; profileNamespace setVariable ['STB73_Zeus_PelicanReSup',_arrayNumber]; closeDialog 0;";
			x = GX(PANEL_W - 6,PANEL_W);
			y = GY(1.5,PANEL_H);
			w = GW(5);
		};
		class Confirm: STB73_ZeusButton
		{
			text = "SEND PELICAN";
			onButtonClick = "_logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]); _arrayNumber = []; {_n = lbCurSel (_x select 0); _arrayNumber pushBack _n; _d = lbData [(_x select 0), _n]; if (_d == '' AND (_x select 1) != 'code') then {_d = (lbValue [(_x select 0), _n]); }; _logic setVariable [(_x select 1), _d, true]; } forEach [ [2100,'spawnDir'],[2101,'distance'],[2102,'exitDir'],[2103,'Pelican_Unarmed_Colour'],[2104,'flyInHeight'],[2105,'side'],[2106,'code'],[2107,'gunner'],[2108,'vehicle'],[2109,'box1'],[2110,'box2'],[2111,'box3'],[2112,'box4'],[2113,'box5'],[2114,'box6'] ]; profileNamespace setVariable ['STB73_Zeus_PelicanReSup',_arrayNumber]; closeDialog 0;";
			colorText[] = COLOR_PANEL;
			colorBackground[] = COLOR_GOLD;
			colorFocused[] = COLOR_GOLD;
			colorFocused2[] = COLOR_GOLD;
			colorBackgroundActive[] = {0.91,0.78,0.36,1};
			x = GX(PANEL_W - 11,PANEL_W);
			y = GY(PANEL_H - 2.8,PANEL_H);
			w = GW(10);
		};
	};
};
#undef PANEL_W
#undef PANEL_H

#define PANEL_W 44
#define PANEL_H 28.4
class STB73_ZeusDisplay_PelicanAirAssault
{
	idd = 27000;
	movingEnable = 0;
	class ControlsBackground
	{
		ZEUS_PANEL
		class Title: STB73_ZeusText
		{
			text = "PELICAN AIR ASSAULT";
			font = "PuristaSemibold";
			sizeEx = GH(2);
			x = GX(4.8,PANEL_W);
			y = GY(1.8,PANEL_H);
			w = GW(PANEL_W - 11.2);
			h = GH(2.2);
		};
		class Hint: STB73_ZeusText
		{
			text = "The squads and the vehicle stop about 40 m from the Pelican and wait for orders.";
			colorText[] = COLOR_MUTED;
			x = GX(1,PANEL_W);
			y = GY(5.2,PANEL_H);
			w = GW(PANEL_W - 2);
		};
		class ApproachLabel: STB73_ZeusLabel
		{
			text = "APPROACH FROM";
			x = GX(1,PANEL_W);
			y = GY(6.7,PANEL_H);
			w = GW(20.5);
		};
		class DistanceLabel: STB73_ZeusLabel
		{
			text = "SPAWN DISTANCE";
			x = GX(1,PANEL_W);
			y = GY(9.6,PANEL_H);
			w = GW(20.5);
		};
		class ExitLabel: STB73_ZeusLabel
		{
			text = "EXIT DIRECTION";
			x = GX(1,PANEL_W);
			y = GY(12.5,PANEL_H);
			w = GW(20.5);
		};
		class StyleLabel: STB73_ZeusLabel
		{
			text = "PELICAN STYLE";
			x = GX(1,PANEL_W);
			y = GY(15.4,PANEL_H);
			w = GW(20.5);
		};
		class HeightLabel: STB73_ZeusLabel
		{
			text = "FLY IN HEIGHT";
			x = GX(1,PANEL_W);
			y = GY(18.3,PANEL_H);
			w = GW(20.5);
		};
		class SideLabel: STB73_ZeusLabel
		{
			text = "SIDE";
			x = GX(1,PANEL_W);
			y = GY(21.2,PANEL_H);
			w = GW(20.5);
		};
		class VehicleLabel: STB73_ZeusLabel
		{
			text = "VEHICLE OR CRATE";
			x = GX(22.5,PANEL_W);
			y = GY(6.7,PANEL_H);
			w = GW(20.5);
		};
		class SquadsLabel: STB73_ZeusLabel
		{
			text = "SQUADS";
			x = GX(22.5,PANEL_W);
			y = GY(9.6,PANEL_H);
			w = GW(20.5);
		};
		class MoveOffLabel: STB73_ZeusLabel
		{
			text = "MOVE OFF DIRECTION";
			x = GX(22.5,PANEL_W);
			y = GY(14.62,PANEL_H);
			w = GW(20.5);
		};
	};
	class Controls
	{
		class Approach: STB73_ZeusCombo
		{
			idc = 2100;
			x = GX(1,PANEL_W);
			y = GY(7.9,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (_x select 0); (_this select 0) lbSetValue [_i, (_x select 1)];} forEach [['North',0],['North-East',45],['East',90],['South-East',135],['South',180],['South-West',225],['West',270],['North-West',315]]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 0);";
		};
		class Distance: STB73_ZeusCombo
		{
			idc = 2101;
			x = GX(1,PANEL_W);
			y = GY(10.8,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (str _x + 'm'); (_this select 0) lbSetValue [_i, _x];} forEach [3000,4000,5000,6000,7000,8000,9000,10000,11000,12000,13000,14000,15000]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 1);";
		};
		class Exit: STB73_ZeusCombo
		{
			idc = 2102;
			x = GX(1,PANEL_W);
			y = GY(13.7,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (_x select 0); (_this select 0) lbSetValue [_i, (_x select 1)];} forEach [['North',0],['North-East',45],['East',90],['South-East',135],['South',180],['South-West',225],['West',270],['North-West',315]]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 2);";
		};
		class Style: STB73_ZeusCombo
		{
			idc = 2103;
			x = GX(1,PANEL_W);
			y = GY(16.6,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (_x select 0); _i = (_this select 0) lbSetData [_i, (_x select 1)];} forEach [['73rd STB','73rd STB'],['10th MEB','10th MEB']]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 3);";
		};
		class Height: STB73_ZeusCombo
		{
			idc = 2104;
			x = GX(1,PANEL_W);
			y = GY(19.5,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (str _x + 'm'); _i = (_this select 0) lbSetValue [_i, _x];} forEach [20,30,40,50,60,70,80,90,100,110,120,130,140,150,200,300,400,500]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 4);";
		};
		class Side: STB73_ZeusCombo
		{
			idc = 2105;
			x = GX(1,PANEL_W);
			y = GY(22.4,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd _x; _i = (_this select 0) lbSetData [_i, _x];} forEach ['WEST','EAST','INDEPENDENT','CIVILIAN']; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 5);";
		};
		class Vehicle: STB73_ZeusCombo
		{
			idc = 2108;
			x = GX(22.5,PANEL_W);
			y = GY(7.9,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'vehicle' >> 'values' >> _x >> 'name'))); (_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'vehicle' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'Module_STB73_PelicanSupplyDrop' >> 'Arguments' >> 'vehicle' >> 'values') call BIS_fnc_getCfgSubClasses); (_this select 0) lbSetText [0, 'No vehicle']; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 8);";
		};
		class Squad1: STB73_ZeusCombo
		{
			idc = 2109;
			x = GX(22.5,PANEL_W);
			y = GY(10.8,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Squad 1: ' + _x); _i = (_this select 0) lbSetData [_i, _x]; } forEach [""73rd STB"",""10th MEB""]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 9);";
		};
		class Squad2: STB73_ZeusCombo
		{
			idc = 2110;
			x = GX(22.5,PANEL_W);
			y = GY(12.92,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ('Squad 2: ' + _x); _i = (_this select 0) lbSetData [_i, _x]; } forEach [""73rd STB"",""10th MEB""]; (_this select 0) lbSetCurSel ((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[0,3,5,0,5,0,0,0,0,0,1,1,0,0,0,0] ]) select 10);";
		};
		class MoveOff: STB73_ZeusCombo
		{
			idc = 2115;
			x = GX(22.5,PANEL_W);
			y = GY(15.82,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd (_x select 0); (_this select 0) lbSetValue [_i, (_x select 1)];} forEach [['Automatic',-1],['North',0],['North-East',45],['East',90],['South-East',135],['South',180],['South-West',225],['West',270],['North-West',315]]; (_this select 0) lbSetCurSel (((profileNamespace getVariable ['OPTRE_Zeus_PelicanAirAssault',[]]) param [14,0]) max 0);";
		};
		class Close: STB73_ZeusButton
		{
			text = "CLOSE";
			onButtonClick = "_arrayNumber = []; { _n = lbCurSel (_x select 0); _arrayNumber pushBack _n; } forEach [ [2100,'spawnDir'],[2101,'distance'],[2102,'exitDir'],[2103,'Pelican_Unarmed_Colour'],[2104,'flyInHeight'],[2105,'side'],[2106,'code'],[2107,'gunner'],[2108,'vehicle'],[2109,'box1'],[2110,'box2'],[2112,'box4'],[2113,'box5'],[2114,'box6'],[2115,'moveOffDir'] ]; profileNamespace setVariable ['OPTRE_Zeus_PelicanAirAssault',_arrayNumber]; closeDialog 0;";
			x = GX(PANEL_W - 6,PANEL_W);
			y = GY(1.5,PANEL_H);
			w = GW(5);
		};
		class Confirm: STB73_ZeusButton
		{
			text = "SEND PELICAN";
			onButtonClick = "_logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]); _arrayNumber = []; {_n = lbCurSel (_x select 0); _arrayNumber pushBack _n; _d = lbData [(_x select 0), _n]; if (_d == '' AND (_x select 1) != 'code') then {_d = (lbValue [(_x select 0), _n]); }; _logic setVariable [(_x select 1), _d, true]; } forEach [ [2100,'spawnDir'],[2101,'distance'],[2102,'exitDir'],[2103,'Pelican_Unarmed_Colour'],[2104,'flyInHeight'],[2105,'side'],[2106,'code'],[2107,'gunner'],[2108,'vehicle'],[2109,'box1'],[2110,'box2'],[2112,'box4'],[2113,'box5'],[2114,'box6'],[2115,'moveOffDir'] ]; profileNamespace setVariable ['OPTRE_Zeus_PelicanAirAssault',_arrayNumber]; closeDialog 0;";
			colorText[] = COLOR_PANEL;
			colorBackground[] = COLOR_GOLD;
			colorFocused[] = COLOR_GOLD;
			colorFocused2[] = COLOR_GOLD;
			colorBackgroundActive[] = {0.91,0.78,0.36,1};
			x = GX(PANEL_W - 11,PANEL_W);
			y = GY(PANEL_H - 2.8,PANEL_H);
			w = GW(10);
		};
	};
};
#undef PANEL_W
#undef PANEL_H

#define PANEL_W 44
#define PANEL_H 22.6
class STB73_ZeusDisplay_ODSTDrop
{
	idd = 27000;
	movingEnable = 0;
	onLoad = "0 = [] spawn {private ['_v']; _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _v = (_logic getVariable ['OPTRE_ModuleValue',profileNamespace getVariable ['STB73_Zeus_ODSTDrop',[5,11,3,7,8,3,2,7]]]); for '_i' from 0 to 7 do { lbSetCurSel [([1500,1501,1502,1503,1504,1505,1506,1507] select _i), (_v select _i)];};};";
	class ControlsBackground
	{
		ZEUS_PANEL
		class Title: STB73_ZeusText
		{
			text = "ODST DROP";
			font = "PuristaSemibold";
			sizeEx = GH(2);
			x = GX(4.8,PANEL_W);
			y = GY(1.8,PANEL_H);
			w = GW(PANEL_W - 11.2);
			h = GH(2.2);
		};
		class Hint: STB73_ZeusText
		{
			text = "Pick a role for each pod.";
			colorText[] = COLOR_MUTED;
			x = GX(1,PANEL_W);
			y = GY(5.2,PANEL_H);
			w = GW(PANEL_W - 2);
		};
		class Man1Label: STB73_ZeusLabel
		{
			text = "ODST 1";
			x = GX(1,PANEL_W);
			y = GY(6.7,PANEL_H);
			w = GW(20.5);
		};
		class Man2Label: STB73_ZeusLabel
		{
			text = "ODST 2";
			x = GX(1,PANEL_W);
			y = GY(9.6,PANEL_H);
			w = GW(20.5);
		};
		class Man3Label: STB73_ZeusLabel
		{
			text = "ODST 3";
			x = GX(1,PANEL_W);
			y = GY(12.5,PANEL_H);
			w = GW(20.5);
		};
		class Man4Label: STB73_ZeusLabel
		{
			text = "ODST 4";
			x = GX(1,PANEL_W);
			y = GY(15.4,PANEL_H);
			w = GW(20.5);
		};
		class Man5Label: STB73_ZeusLabel
		{
			text = "ODST 5";
			x = GX(22.5,PANEL_W);
			y = GY(6.7,PANEL_H);
			w = GW(20.5);
		};
		class Man6Label: STB73_ZeusLabel
		{
			text = "ODST 6";
			x = GX(22.5,PANEL_W);
			y = GY(9.6,PANEL_H);
			w = GW(20.5);
		};
		class Man7Label: STB73_ZeusLabel
		{
			text = "ODST 7";
			x = GX(22.5,PANEL_W);
			y = GY(12.5,PANEL_H);
			w = GW(20.5);
		};
		class Man8Label: STB73_ZeusLabel
		{
			text = "ODST 8";
			x = GX(22.5,PANEL_W);
			y = GY(15.4,PANEL_H);
			w = GW(20.5);
		};
	};
	class Controls
	{
		class Man1: STB73_ZeusCombo
		{
			idc = 1500;
			x = GX(1,PANEL_W);
			y = GY(7.9,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Man2: STB73_ZeusCombo
		{
			idc = 1501;
			x = GX(1,PANEL_W);
			y = GY(10.8,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Man3: STB73_ZeusCombo
		{
			idc = 1502;
			x = GX(1,PANEL_W);
			y = GY(13.7,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Man4: STB73_ZeusCombo
		{
			idc = 1503;
			x = GX(1,PANEL_W);
			y = GY(16.6,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Man5: STB73_ZeusCombo
		{
			idc = 1504;
			x = GX(22.5,PANEL_W);
			y = GY(7.9,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Man6: STB73_ZeusCombo
		{
			idc = 1505;
			x = GX(22.5,PANEL_W);
			y = GY(10.8,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Man7: STB73_ZeusCombo
		{
			idc = 1506;
			x = GX(22.5,PANEL_W);
			y = GY(13.7,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Man8: STB73_ZeusCombo
		{
			idc = 1507;
			x = GX(22.5,PANEL_W);
			y = GY(16.6,PANEL_H);
			w = GW(20.5);
			onLoad = "{_i = (_this select 0) lbAdd ((getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'name')));(_this select 0) lbSetData [_i, (getText (configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values' >> _x >> 'value'))]; } forEach ((configfile >> 'CfgVehicles' >> 'STB73_Module_ODSTDrop' >> 'Arguments' >> 'ODST_Man_1' >> 'values') call BIS_fnc_getCfgSubClasses);";
			onLBSelChanged = "  _logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]);  _arrayOfComboPoss = [];  {_arrayOfComboPoss pushBack (lbCurSel _x);} forEach [1500,1501,1502,1503,1504,1505,1506,1507];  _logic setVariable ['OPTRE_ModuleValue',_arrayOfComboPoss];  ";
		};
		class Close: STB73_ZeusButton
		{
			text = "CLOSE";
			onButtonClick = "profileNamespace setVariable ['STB73_Zeus_ODSTDrop',[1500,1501,1502,1503,1504,1505,1506,1507] apply {lbCurSel _x}]; closeDialog 0;";
			x = GX(PANEL_W - 6,PANEL_W);
			y = GY(1.5,PANEL_H);
			w = GW(5);
		};
		class Confirm: STB73_ZeusButton
		{
			text = "DROP";
			onButtonClick = "_logic = (missionnamespace getvariable ['BIS_fnc_initCuratorAttributes_target',objnull]); { _logic setVariable [(_x select 1), (lbData [(_x select 0), (lbCurSel (_x select 0))]), true]; } forEach [ [1500,'ODST_Man_1'],[1501,'ODST_Man_2'],[1502,'ODST_Man_3'],[1503,'ODST_Man_4'],[1504,'ODST_Man_5'],[1505,'ODST_Man_6'],[1506,'ODST_Man_7'],[1507,'ODST_Man_8'] ]; profileNamespace setVariable ['STB73_Zeus_ODSTDrop',[1500,1501,1502,1503,1504,1505,1506,1507] apply {lbCurSel _x}]; closeDialog 0;";
			colorText[] = COLOR_PANEL;
			colorBackground[] = COLOR_GOLD;
			colorFocused[] = COLOR_GOLD;
			colorFocused2[] = COLOR_GOLD;
			colorBackgroundActive[] = {0.91,0.78,0.36,1};
			x = GX(PANEL_W - 11,PANEL_W);
			y = GY(PANEL_H - 2.8,PANEL_H);
			w = GW(10);
		};
	};
};
#undef PANEL_W
#undef PANEL_H
