// What the lit screens in the door show the player in the pod. The game draws it into a texture, see fn_liveScreens.sqf.
class STB73_DropPod_LiveText: STB73_DropPod_MenuText
{
	font = "RobotoCondensedBold";
	sizeEx = 0.02;
};
class STB73_DropPod_LiveTextCenter: STB73_DropPod_LiveText {style = 2;};
class STB73_DropPod_LiveTextRight: STB73_DropPod_LiveText {style = 1;};
class STB73_DropPod_LivePicture: RscPicture
{
	idc = -1;
	shadow = 0;
};
class STB73_DropPod_Live
{
	idd = -1;
	movingEnable = 0;
	enableSimulation = 1;
	class controlsBackground
	{
		class Painted: STB73_DropPod_LivePicture	// everything that never changes
		{
			text = "\z\73STB\addons\droppod\data\droppod_screens_live_co.paa";
			x = 0;
			y = 0;
			w = 1;
			h = 1;
		};
	};
	class controls {};
};
