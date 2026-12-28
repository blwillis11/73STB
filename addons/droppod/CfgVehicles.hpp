class CfgVehicles
{
	class ThingX;
	class GroundWeaponHolder_Scripted;
	class LandVehicle;
	class StaticWeapon: LandVehicle
	{
		class Turrets
		{
			class MainTurret;
		};
	};
	class StaticMGWeapon: StaticWeapon
	{
		class Turrets: Turrets
		{
			class MainTurret: MainTurret
			{
				class ViewOptics;
			};
		};
	};

	class STB73_DropPod: StaticMGWeapon
	{
		scope = 2;
		scopeCurator = 2;
		scopeArsenal = 0;
		side = 3;
		faction = "CIV_F";
		crew = "C_man_1";
		author = "Yngvar, 73rd S-4 Team";
		displayName = "[73] Drop Pod (SOEIV)";
		descriptionShort = "One-man drop pod";
		editorCategory = "STB73_Objects";
		editorSubcategory = "STB73_Misc_EdSubCat";
		model = "\z\73STB\addons\droppod\data\droppod.p3d";
		icon = "iconObject_1x1";
		picture = "";
		mapSize = 2.5;
		armor = 400;
		cost = 100000;
		threat[] = {0, 0, 0};
		getInRadius = 3;

		// Room for a few weapons and what goes with them. The weapons show on the racks, see fn_rack.sqf
		maximumLoad = 800;
		transportMaxWeapons = 4;
		transportMaxMagazines = 40;
		transportMaxBackpacks = 1;
		supplyRadius = 3;
		memoryPointSupply = "door_action";

		hiddenSelections[] = {"camo1", "screen_l", "screen_r", "camo2", "jets", "name_l", "name_r"};	// the screens show live cameras, see RenderTargets below
		hiddenSelectionsTextures[] =
		{
			"\z\73STB\addons\droppod\data\droppod_co.paa",
			"#(argb,1024,512,1)r2t(stb73_droppod_face,1.78)",
			"#(argb,1024,512,1)r2t(stb73_droppod_out1,1.78)",
			"\z\73STB\addons\droppod\data\droppod_parts_co.paa",
			"\z\73STB\addons\droppod\data\droppod_flame_ca.paa",
			"",	// names under the faces, see fn_nameTag.sqf
			""
		};
		hiddenSelectionsMaterials[] =
		{
			"\z\73STB\addons\droppod\data\droppod.rvmat",
			"\z\73STB\addons\droppod\data\droppod_camera.rvmat",
			"\z\73STB\addons\droppod\data\droppod_camera.rvmat"
		};
		extCameraPosition[] = {0, 1.5, -8};
		ace_dragging_canCarry = 0;
		ace_dragging_canDrag = 0;
		ace_cargo_canLoad = 0;

		// Live pictures on the two big screens in the door: the occupant on the left, the team leader or outside on the right.
		// Players need Picture in Picture turned on in their video options.
		class RenderTargets
		{
			class Face
			{
				renderTarget = "stb73_droppod_face";
				class CameraView1
				{
					pointPosition = "cam_face_pos";
					pointDirection = "cam_face_dir";
					renderQuality = 2;
					renderVisionMode = 0;
					fov = 0.5;
				};
			};
#define OUTSIDE(NUMBER) \
			class Outside##NUMBER \
			{ \
				renderTarget = QUOTE(stb73_droppod_out##NUMBER); \
				class CameraView1 \
				{ \
					pointPosition = QUOTE(cam_out##NUMBER##_pos); \
					pointDirection = QUOTE(cam_out##NUMBER##_dir); \
					renderQuality = 2; \
					renderVisionMode = 0; \
					fov = 0.8; \
				}; \
			}
			OUTSIDE(1);	// the ground below, past the nose
			OUTSIDE(2);	// the pod from the front
			OUTSIDE(3);	// from above, behind
			OUTSIDE(4);	// the horizon ahead
		};

		class HitPoints {};

		// The assemble and disassemble of the machine gun this is based on
		class assembleInfo
		{
			primary = 0;
			base = "";
			assembleTo = "";
			dissasembleTo[] = {};
			displayName = "";
		};

		class Turrets: Turrets
		{
			class MainTurret: MainTurret
			{
				gunnerName = "Trooper";
				body = "";
				gun = "";
				weapons[] = {};
				magazines[] = {};
				gunnerAction = "OPTRE_Driver_HEV";
				gunnerInAction = "OPTRE_Driver_HEV";
				gunnerGetInAction = "GetInLow";
				gunnerGetOutAction = "GetOutLow";
				memoryPointsGetInGunner = "pos gunner";
				memoryPointsGetInGunnerDir = "pos gunner dir";
				memoryPointGunnerOptics = "gunnerview";
				gunnerOpticsModel = "";
				gunnerForceOptics = 0;
				optics = 0;
				outGunnerMayFire = 1;
				viewGunnerInExternal = 1;
				ejectDeadGunner = 0;
				hideWeaponsGunner = 1;
				proxyType = "CPGunner";
				proxyIndex = 1;
				minElev = -20;
				maxElev = 30;
				initElev = 0;
				minTurn = -60;
				maxTurn = 60;
				initTurn = 0;
				class ViewOptics: ViewOptics
				{
					visionMode[] = {"Normal"};
				};
			};
		};

		class AnimationSources
		{
			class main_door_rotation
			{
				source = "user";
				animPeriod = 1.5;
				initPhase = 0;
			};
			class left_door_rotation: main_door_rotation {};
			class right_door_rotation: main_door_rotation {};
			class main_door_hide
			{
				source = "user";
				animPeriod = 0.001;
				initPhase = 0;
			};
			class brake_hide: main_door_hide
			{
				initPhase = 1;
			};
			class jets_hide: brake_hide {};
			class brake_deploy
			{
				source = "user";
				animPeriod = 0.7;
				initPhase = 0;
			};
		};

		class UserActions
		{
			class BlowDoor
			{
				displayName = "Blow the door";
				displayNameDefault = "Blow the door";
				position = "door_action";
				radius = 3;
				priority = 10;
				onlyForPlayer = 0;
				showWindow = 1;
				hideOnUse = 1;
				condition = "player in this && {this getVariable ['STB73_DropPod_landed', false]} && {this animationSourcePhase 'main_door_hide' < 0.5} && {this animationSourcePhase 'main_door_rotation' < 0.5}";
				statement = "[this, 'blow'] remoteExecCall ['STB73_DropPod_fnc_door', 2]";
			};
			class NextCamera: BlowDoor
			{
				displayName = "Change right screen";
				displayNameDefault = "";
				priority = 4;
				showWindow = 0;
				condition = "player in this && {isPiPEnabled} && {this animationSourcePhase 'main_door_hide' < 0.5}";
				statement = "[this] call STB73_DropPod_fnc_nextCamera";
			};
			class OpenDoors: BlowDoor
			{
				displayName = "Open the doors";
				displayNameDefault = "";
				priority = 5;
				showWindow = 0;
				condition = "!(this getVariable ['STB73_DropPod_falling', false]) && {this animationSourcePhase 'left_door_rotation' < 0.5}";
				statement = "[this, 'open'] remoteExecCall ['STB73_DropPod_fnc_door', 2]";
			};
			class CloseDoors: OpenDoors
			{
				displayName = "Close the doors";
				condition = "!(this getVariable ['STB73_DropPod_falling', false]) && {this animationSourcePhase 'left_door_rotation' >= 0.5}";
				statement = "[this, 'close'] remoteExecCall ['STB73_DropPod_fnc_door', 2]";
			};
		};
	};

	// The air brake after it is torn off. Until then it is a part of the pod's own model.
	class STB73_DropPod_Brake: ThingX
	{
		scope = 1;
		scopeCurator = 0;
		author = "Yngvar, 73rd S-4 Team";
		displayName = "Drop Pod Air Brake";
		model = "\z\73STB\addons\droppod\data\droppod_brake.p3d";
		icon = "iconObject_1x1";
		armor = 200;
		destrType = "DestructNo";
		class AnimationSources
		{
			class brake_deploy
			{
				source = "user";
				animPeriod = 0.7;
				initPhase = 0;
			};
		};
	};

	// Shows a weapon on a rack of the pod. Only ever on one player's machine, and nobody can take it out: the real one is in the pod.
	class STB73_DropPod_RackedWeapon: GroundWeaponHolder_Scripted
	{
		scope = 1;
		scopeCurator = 0;
		author = AUTHOR;
		supplyRadius = -1;
	};

	class STB73_DropPod_Door: ThingX
	{
		scope = 1;
		scopeCurator = 0;
		author = "Yngvar, 73rd S-4 Team";
		displayName = "Drop Pod Door";
		model = "\z\73STB\addons\droppod\data\droppod_door.p3d";
		icon = "iconObject_1x1";
		armor = 200;
		destrType = "DestructNo";
	};
};
