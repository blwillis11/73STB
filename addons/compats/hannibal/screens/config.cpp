#include "script_component.hpp"

// GALAHAD, the 73rd's ship AI, on the screens of Hannibal Weapon Systems. Without that mod the game skips this config.
// "HWS_ShipScreens" is only in versions of it that have these screens, so an older one skips this config too.
class CfgPatches
{
	class SUBADDON
	{
		addonRootClass = QUOTE(ADDON);

		name = QUOTE(SUBCOMPONENT_NAME);
		units[] = {
			"STB73_GalahadScreen_Desk",
			"STB73_GalahadScreen_Wall",
			"STB73_GalahadScreen_Stand",
			"STB73_GalahadScreen_Overhead"
		};
		requiredVersion = REQUIRED_VERSION;
		requiredAddons[] = {
			QUOTE(ADDON),
			"STB73_Objects",
			"HWS_ShipScreens"
		};
		skipWhenMissingDependencies = 1;
	};
};

#define GALAHAD_PICTURE(FACE) QUOTE(\z\73STB\addons\objects\data\galahad\DOUBLES(galahad,FACE)_co.paa)
#define GALAHAD_SCREEN(NAME) \
	author = AUTHOR; \
	displayName = NAME; \
	scope = 2; \
	scopeCurator = 2; \
	faction = "STB73_STB"; \
	editorCategory = "STB73_Objects"; \
	editorSubcategory = "STB73_Misc_EdSubcat"; \
	hiddenSelectionsTextures[] = {"\z\73STB\addons\objects\data\galahad\galahad_page_co.paa"}

class CfgVehicles
{
	class Land_HWS_Prop_Display_Command;
	class STB73_GalahadScreen_Desk: Land_HWS_Prop_Display_Command
	{
		GALAHAD_SCREEN("[73] GALAHAD Desk Screen");
		#include "\z\73STB\addons\objects\data\cfg\galahadFaces.hpp"
	};

	class Land_HWS_Prop_Screen_Wall;
	class STB73_GalahadScreen_Wall: Land_HWS_Prop_Screen_Wall
	{
		GALAHAD_SCREEN("[73] GALAHAD Wall Screen");
		#include "\z\73STB\addons\objects\data\cfg\galahadFaces.hpp"
	};

	class Land_HWS_Prop_Screen_Stand;
	class STB73_GalahadScreen_Stand: Land_HWS_Prop_Screen_Stand
	{
		GALAHAD_SCREEN("[73] GALAHAD Stand Screen");
		#include "\z\73STB\addons\objects\data\cfg\galahadFaces.hpp"
	};

	class Land_HWS_Prop_Screen_Overhead;
	class STB73_GalahadScreen_Overhead: Land_HWS_Prop_Screen_Overhead
	{
		GALAHAD_SCREEN("[73] GALAHAD Overhead Screen");
		#include "\z\73STB\addons\objects\data\cfg\galahadFaces.hpp"
	};
};
