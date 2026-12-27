// Shared by the main menu, splash and loading screens. Colors match 73stb.com.

#define PIC(NAME) QUOTE(z\73STB\addons\mainmenu\Textures\NAME.paa)

#define COLOR_GOLD {0.831,0.686,0.216,1}
#define COLOR_HUD {0.455,0.827,0.894,1}
#define COLOR_TEXT {0.91,0.925,0.945,1}

// Also used as plain numbers in the ConnectMain hover code and fn_menuPictures.sqf
#define IDC_STB73_PICTURE_NEXT 73001
#define IDC_STB73_PICTURE 73002
#define IDC_STB73_TITLE 73010
#define IDC_STB73_CONNECT 73011
#define IDC_STB73_CONNECT_HOVER 73012

// Width that keeps a picture's shape. HEIGHT is a share of the screen height, ASPECT is width / height in pixels.
// One unit across is 4/3 as long on screen as one unit down, hence 0.75.
#define ART_W(HEIGHT,ASPECT) QUOTE(HEIGHT * ASPECT * 0.75 * safezoneH)
#define CENTER_X(HEIGHT,ASPECT) QUOTE(safezoneX + 0.5 * safezoneW - 0.5 * HEIGHT * ASPECT * 0.75 * safezoneH)

#define FULLSCREEN \
	x="safezoneX"; \
	y="safezoneY"; \
	w="safezoneW"; \
	h="safezoneH"

#define PROGRESS_BAR \
	idc=104; \
	x="safezoneX"; \
	y="safezoneY + 0.993 * safezoneH"; \
	w="safezoneW"; \
	h="0.007 * safezoneH"; \
	colorBar[]=COLOR_GOLD; \
	colorFrame[]={0,0,0,0}

// Positions inside a controls group that already fills the screen
#define SPLASH_IN_GROUP \
	class STB73_Picture: RscPicture \
	{ \
		idc=-1; \
		x=0; \
		y=0; \
		w="safezoneW"; \
		h="safezoneH"; \
		text=PIC(ringSplash_co); \
	}; \
	class STB73_Lockup: RscPictureKeepAspect \
	{ \
		idc=-1; \
		x=QUOTE(0.5 * safezoneW - 0.5 * 0.62 * 2 * 0.75 * safezoneH); \
		y="0.17 * safezoneH"; \
		w=ART_W(0.62,2); \
		h="0.62 * safezoneH"; \
		text=PIC(splashLockup_ca); \
	}
