#include "script_component.hpp"

class CfgPatches {
    class STB73_MainMenu {
        name = Q(COMPONENT_NAME);
		units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
			"STB73_main",
			"A3_Data_F_Enoch_Loadorder",
			"TCP_UI"
        };
        authors[] = {"Salmon"}; // sub array of authors, considered for the specific addon, can be removed or left empty {}
        author = AUTHOR; // primary author name, either yours or your team's, considered for the whole mod
        VERSION_CONFIG;
    };
};
class CfgMissions
{
	class Cutscenes
	{
		class Intro73STB
		{
			directory="z\73STB\addons\mainmenu\Cutscenes";
		};
	};
    class TCPServers
    {
		class MainServer
		{
			author = AUTHOR;
			briefingName = "73rd STB Main Server";
			overviewPicture = "z\73STB\addons\main\UI\73odstSTB.paa";
			overviewText = "The main server.";
			address = "Yonservers.asuscomm.com";
			port = "2302";
			pass = "73STB";
		};
    };
};

class CAWorld;
class CfgWorlds
{
	class EridanusSecundus: CAWorld
	{
		cutscenes[]=
		{
			"Intro73STB"
		};
	};
};

#include "CfgEventHandlers.hpp"
#include "menu_macros.hpp"

class RscStandardDisplay;
class RscDisplayMPPlayers;
class RscText;
class RscPicture;
class RscPictureKeepAspect;
class RscProgress;
class RscControlsGroup;
class RscButton;
class RscControlsGroupNoScrollbars;
class RscShortcutButton;
class RscButtonMenu: RscShortcutButton
{
    class ShortcutPos;
};
class RscTCPButtonMenu: RscButtonMenu {};
class RscDisplayConfigure
{
	enableDisplay=1;
};
class RscDisplayMain: RscStandardDisplay
{
	idd=0;
	idc=1;
	access=1;
	enableDisplay=1;
	text="z\73STB\addons\mainmenu\Textures\briefingFOB.paa";

	// Turns off TCP's own main menu. Players can still switch it on in Addon Options > The Cole Protocol.
	TCP_mainMenuDefaultEnabled=0;

	// Pictures the menu background fades between. Add a 2048x1024 .paa and its path here to show more.
	STB73_menuPictures[]=
	{
		PIC(ringSplash_co),
		PIC(briefingFOB),
		PIC(nvgFalcon),
		PIC(stackUpODST),
		PIC(covieHall),
		PIC(nvgLDA),
		PIC(covieShipAssault),
		PIC(droneISR),
		PIC(OCLFPropaganda)
	};
	// TCP reads its menu setting from the profile right here and takes a missing one as "on". Turn it off once per
	// profile first, so TCP's menu doesn't show. If the player turns it on in Addon Options, CBA sets it back to on.
	// The rest is TCP's own onLoad.
	onLoad="if !(profileNamespace getVariable ['STB73_tcpMenuTurnedOff', false]) then {profileNamespace setVariable ['TCP_MAINMENU_ENABLED', false]; profileNamespace setVariable ['STB73_tcpMenuTurnedOff', true];}; [_this, 'onLoad'] call (uiNamespace getVariable 'TCP_fnc_chooseMenuScript'); ['onLoad', _this, 'RscDisplayMain', 'TCP_GUI'] call (uiNamespace getVariable 'BIS_fnc_initDisplay')";

	onMouseMoving="_this call (uiNamespace getVariable ['STB73_fnc_menuPictures', {}]);";
	onMouseHolding="_this call (uiNamespace getVariable ['STB73_fnc_menuPictures', {}]);";
	class RscActiveText;
	class RscActivePicture: RscActiveText
	{
		style=48;
		color[]={1,1,1,0.5};
		colorActive[]={1,1,1,1};
	};
	class Spotlight
	{
	};
	class controls
	{
		delete Spotlight1;
		delete Spotlight2;
		delete Spotlight3;
		delete BackgroundSpotlightRight;
		delete BackgroundSpotlightLeft;
		delete BackgroundSpotlight;
		delete B_Credits;
		delete BackgroundCenter;
		delete SpotlightNext;
		delete SpotlightPrev;
		delete 12thLogo;
        class TCP_ButtonArsenal: RscTCPButtonMenu
        {
            idc = 2500;
            text = "ACE Firing Range";
            onbuttonclick = "playMission ['', '\z\ace\addons\arsenal\missions\Arsenal.VR']";            
            y = "12.5 * ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) + (safezoneY + safezoneH - (((safezoneW / safezoneH) min 1.2) / 1.2))";
        };
		class Logo: RscPictureKeepAspect
		{
			idc=-1;
			text=PIC(logo73_ca);
			x=CENTER_X(0.19,1);
			y="safezoneY + 0.004 * safezoneH";
			w=ART_W(0.19,1);
			h="0.19 * safezoneH";
			tooltip="";
		};
		class STB73_Title: RscPictureKeepAspect
		{
			idc=IDC_STB73_TITLE;
			text=PIC(menuTitle_ca);
			x=CENTER_X(0.18,4);
			y="safezoneY + 0.4 * safezoneH";
			w=ART_W(0.18,4);
			h="0.18 * safezoneH";
		};
		class STB73_ConnectArt: RscPictureKeepAspect
		{
			idc=IDC_STB73_CONNECT;
			text=PIC(joinButton_ca);
			x=CENTER_X(0.13,4);
			y="safezoneY + 0.575 * safezoneH";
			w=ART_W(0.13,4);
			h="0.13 * safezoneH";
		};
		class STB73_ConnectArtHover: STB73_ConnectArt
		{
			idc=IDC_STB73_CONNECT_HOVER;
			text=PIC(joinButtonHover_ca);
			onLoad="(_this select 0) ctrlSetFade 1; (_this select 0) ctrlCommit 0;";
		};
		// Invisible: takes the click, the two pictures above are what the player sees
		class ConnectMain: RscButton
		{
			idc=-1;
			text="";
			style=2;
			shadow=0;
			onButtonClick="connectToServer ['Yonservers.asuscomm.com', 2302, '73STB']";
			onMouseEnter="private _hover = (ctrlParent (_this select 0)) displayCtrl 73012; _hover ctrlSetFade 0; _hover ctrlCommit 0.12;";
			onMouseExit="private _hover = (ctrlParent (_this select 0)) displayCtrl 73012; _hover ctrlSetFade 1; _hover ctrlCommit 0.2;";
			colorBackground[]={0,0,0,0};
			colorBackgroundActive[]={0,0,0,0};
			colorBackgroundDisabled[]={0,0,0,0};
			colorFocused[]={0.83,0.69,0.22,0.08};
			colorShadow[]={0,0,0,0};
			colorBorder[]={0,0,0,0};
			borderSize=0;
			// The button in the picture is 32 px in from each edge of 1024x256
			x="safezoneX + 0.5 * safezoneW - 0.5 * 0.0975 * 3.75 * safezoneH";
			y="safezoneY + 0.59125 * safezoneH";
			w="0.0975 * 3.75 * safezoneH";
			h="0.0975 * safezoneH";
		};
	};

	class ControlsBackground
	{
		delete Picture;
		class STB73_PictureNext: RscPicture
		{
			idc=IDC_STB73_PICTURE_NEXT;
			FULLSCREEN;
			text=PIC(ringSplash_co);
		};
		class LoadingPic: STB73_PictureNext
		{
			idc=IDC_STB73_PICTURE;
		};
		class STB73_Shade: STB73_PictureNext
		{
			idc=-1;
			text=PIC(shade_ca);
		};
	};
};
class RscDisplayLoading
{
	class Variants
	{
		class LoadingOne
		{
			idd=250;
			class controls
			{
				class LoadingPic: RscPicture
				{
					idc=1;
					FULLSCREEN;
					text=PIC(ringSplash_co);
				};
				class STB73_Shade: RscPicture
				{
					idc=-1;
					FULLSCREEN;
					text=PIC(shade_ca);
				};
				class STB73_Brand: RscPictureKeepAspect
				{
					idc=-1;
					text=PIC(brand_ca);
					x="safezoneX + 0.03 * safezoneH";
					y="safezoneY + 0.03 * safezoneH";
					w=ART_W(0.08,8);
					h="0.08 * safezoneH";
				};
				class STB73_CaptionLine: RscText
				{
					idc=-1;
					x="safezoneX + 0.035 * safezoneH";
					y="safezoneY + 0.848 * safezoneH";
					w="0.003 * safezoneH";
					h="0.094 * safezoneH";
					colorBackground[]=COLOR_GOLD;
				};
				class STB73_CaptionTitle: RscText
				{
					idc=-1;
					text="73RD SHOCK TROOPER BATTALION";
					font="PuristaBold";
					sizeEx="0.045 * safezoneH";
					colorText[]=COLOR_TEXT;
					x="safezoneX + 0.045 * safezoneH";
					y="safezoneY + 0.845 * safezoneH";
					w="0.8 * safezoneW";
					h="0.055 * safezoneH";
				};
				class STB73_CaptionText: STB73_CaptionTitle
				{
					text="A Halo ODST unit in Arma 3.";
					font="RobotoCondensed";
					sizeEx="0.028 * safezoneH";
					colorText[]=COLOR_HUD;
					y="safezoneY + 0.9 * safezoneH";
					h="0.04 * safezoneH";
				};
				class Progress: RscProgress
				{
					PROGRESS_BAR;
				};
			};
		};
		class Loading_West1: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(covieHall);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="DIRECT ACTION RAIDS";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="Hit the objective hard, destroy or capture it, and get out before they can react.";
				};
				class Progress: Progress {};
			};
		};
		class Loading_West2: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(nvgFalcon);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="AIR ASSAULT OPERATIONS";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="Our pilots fly troops in fast to seize ground, then support from overhead.";
				};
				class Progress: Progress {};
			};
		};
		class Loading_West3: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(stackUpODST);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="ATLAS AND HADES";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="Twin raid teams that drop in hard and fast.";
				};
				class Progress: Progress {};
			};
		};
		class Loading_East1: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(briefingFOB);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="OPERATION SUNSPEAR";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="Briefing during the operation.";
				};
				class Progress: Progress {};
			};
		};
		class Loading_East2: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(OCLFPropaganda);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="THE INSURRECTION";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="Our campaign begins during its early stages.";
				};
				class Progress: Progress {};
			};
		};
		class Loading_East3: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(nvgLDA);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="SPECIAL RECONNAISSANCE";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="Small teams watch, mark targets and report back without being seen.";
				};
				class Progress: Progress {};
			};
		};
		class Loading_STB73_1: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(droneISR);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="EYES OVERHEAD";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="JTACs call air strikes and artillery onto the right targets.";
				};
				class Progress: Progress {};
			};
		};
		class Loading_STB73_2: LoadingOne
		{
			class controls: controls
			{
				class LoadingPic: LoadingPic
				{
					text=PIC(covieShipAssault);
				};
				class STB73_Shade: STB73_Shade {};
				class STB73_Brand: STB73_Brand {};
				class STB73_CaptionLine: STB73_CaptionLine {};
				class STB73_CaptionTitle: STB73_CaptionTitle
				{
					text="FEET FIRST INTO HELL";
				};
				class STB73_CaptionText: STB73_CaptionText
				{
					text="Rapid deployments and high-risk operations across human-controlled space.";
				};
				class Progress: Progress {};
			};
		};
	};
};
class RscDisplayLoadMission: RscStandardDisplay
{
	class controlsBackground
	{
		class LoadingPic: RscPicture
		{
			idc=1;
			FULLSCREEN;
			text=PIC(covieShipAssault);
		};
		class STB73_Shade: RscPicture
		{
			idc=-1;
			FULLSCREEN;
			text=PIC(shade_ca);
		};
	};
	class controls
	{
		// The black strip and green bar at the top become a thin gold bar
		class MapBackTop: RscText
		{
			colorBackground[]={0,0,0,0};
		};
		// The dark strip above the gold bar
		class MapBackBottom: RscText
		{
			colorBackground[]={0,0,0,0};
		};
		class ProgressMap: RscProgress
		{
			PROGRESS_BAR;
		};
		// Shown while the game starts, in place of TCP's logo
		class LoadingStart: RscControlsGroup
		{
			class controls
			{
				SPLASH_IN_GROUP;
			};
		};
	};
};
class RscDisplayNotFreeze: RscStandardDisplay
{
	class controlsBackground
	{
		class LoadingPic: RscPicture
		{
			idc=1;
			FULLSCREEN;
			text=PIC(covieShipAssault);
		};
		class STB73_Shade: RscPicture
		{
			idc=-1;
			FULLSCREEN;
			text=PIC(shade_ca);
		};
	};
	class controls
	{
		// The black strip and green bar at the top become a thin gold bar
		class MapBackTop: RscText
		{
			colorBackground[]={0,0,0,0};
		};
		// The dark strip above the gold bar
		class MapBackBottom: RscText
		{
			colorBackground[]={0,0,0,0};
		};
		class ProgressMap: RscProgress
		{
			PROGRESS_BAR;
		};
		// Shown while the game starts, in place of TCP's logo
		class LoadingStart: RscControlsGroup
		{
			class controls
			{
				SPLASH_IN_GROUP;
			};
		};
	};
};
class RscDisplayStart: RscStandardDisplay
{
	class Controls
	{
		class LoadingPic: RscPicture
		{
			idc=1;
			FULLSCREEN;
			text=PIC(ringSplash_co);
		};
		class STB73_Lockup: RscPictureKeepAspect
		{
			idc=-1;
			text=PIC(splashLockup_ca);
			x=CENTER_X(0.62,2);
			y="safezoneY + 0.17 * safezoneH";
			w=ART_W(0.62,2);
			h="0.62 * safezoneH";
		};
		class Progress: RscProgress
		{
			PROGRESS_BAR;
		};
	};
};

class RscDisplayClientWait: RscDisplayMPPlayers
{
	class LoadingPic: RscPicture
	{
		idc=1;
		FULLSCREEN;
		text=PIC(nvgFalcon);
	};
};
class RscDisplayClient: RscStandardDisplay
{
	class ControlsBackground
	{
		class LoadingPic: RscPicture
		{
			idc=1;
			FULLSCREEN;
			text=PIC(stackUpODST);
		};
		class STB73_Shade: RscPicture
		{
			idc=-1;
			FULLSCREEN;
			text=PIC(shade_ca);
		};
	};
	class Controls
	{
		// The black strip and green bar at the top become a thin gold bar
		class MapBackTop: RscText
		{
			colorBackground[]={0,0,0,0};
		};
		// The dark strip above the gold bar
		class MapBackBottom: RscText
		{
			colorBackground[]={0,0,0,0};
		};
		class ProgressMap: RscProgress
		{
			PROGRESS_BAR;
		};
	};
};

// The two logo screens before the main menu. Arma swaps them after 4 seconds each, then shows the legal
// screen, which stays TCP's.
class RscTitles
{
	// Lies under the logo screens and the legal screen. Fills the short gap between the two logo screens.
	class SplashNoise
	{
		controls[]={"STB73_Picture","STB73_Dim"};
		class STB73_Picture: RscPicture
		{
			idc=-1;
			FULLSCREEN;
			text=PIC(ringSplash_co);
		};
		// Dark enough to keep the white legal text readable
		class STB73_Dim: RscText
		{
			idc=-1;
			FULLSCREEN;
			colorBackground[]={0,0,0,0.8};
		};
	};
	class SplashBohemia
	{
		name="Splash screen 73rd STB 1";
		fadeIn=0.8;
		// Longer than it shows, so there is no black gap before the next one
		duration=6;
		controls[]={"STB73_Picture","STB73_Lockup"};
		class STB73_Picture: RscPicture
		{
			idc=-1;
			FULLSCREEN;
			text=PIC(ringSplash_co);
		};
		class STB73_Lockup: RscPictureKeepAspect
		{
			idc=-1;
			text=PIC(splashLockup_ca);
			x=CENTER_X(0.62,2);
			y="safezoneY + 0.17 * safezoneH";
			w=ART_W(0.62,2);
			h="0.62 * safezoneH";
		};
	};
	class SplashArma3
	{
		name="Splash screen 73rd STB 2";
		// Longer than it shows, so there is no black gap before the next one
		duration=6;
		controls[]={"STB73_Picture","STB73_Shade","STB73_Lockup"};
		class STB73_Picture: RscPicture
		{
			idc=-1;
			FULLSCREEN;
			text=PIC(stackUpODST);
		};
		class STB73_Shade: STB73_Picture
		{
			text=PIC(shade_ca);
		};
		class STB73_Lockup: RscPictureKeepAspect
		{
			idc=-1;
			text=PIC(splashLockup_ca);
			x=CENTER_X(0.62,2);
			y="safezoneY + 0.17 * safezoneH";
			w=ART_W(0.62,2);
			h="0.62 * safezoneH";
		};
	};
};
