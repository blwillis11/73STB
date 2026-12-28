class CfgVehicles
{
	class Logic;
	class Module_F: Logic
	{
		class AttributesBase
		{
			class Edit;
			class Combo;
			class Checkbox;
			class ModuleDescription;
		};
		class ModuleDescription;
	};
	class ThingX;
	class GroundWeaponHolder_Scripted;
	class LandVehicle;
	class StaticWeapon: LandVehicle
	{
		class ACE_Actions
		{
			class ACE_MainActions;
		};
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
		side = 1;
		faction = "STB73_STB";
		crew = "STB73_ODST_U_Soldier";
		author = "Yngvar, 73rd S-4 Team";
		displayName = "[73] Drop Pod (SOEIV)";
		descriptionShort = "One-man drop pod";
		editorCategory = "STB73_STB";
		editorSubcategory = "STB73_SOEIV_EdSubCat";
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

		// In front of the door. A static weapon has it at the gunner's eyes, which is inside of the closed pod
		class ACE_Actions: ACE_Actions
		{
			class ACE_MainActions: ACE_MainActions
			{
				selection = "";
				position = "[0, 0.65, 1.5]";
			};
		};

		hiddenSelections[] = {"camo1", "screen_l", "screen_r", "camo2", "jets", "name_l", "name_r", "squad_0", "squad_1", "squad_2", "squad_3", "squad_4", "squad_5", "squad_6", "squad_7", "live"};	// the screens show live cameras, see RenderTargets below
		hiddenSelectionsTextures[] =
		{
			"\z\73STB\addons\droppod\data\droppod_co.paa",
			"#(argb,1024,512,1)r2t(stb73_droppod_face,1.78)",
			"#(argb,1024,512,1)r2t(stb73_droppod_out1,1.78)",
			"\z\73STB\addons\droppod\data\droppod_parts_co.paa",
			"\z\73STB\addons\droppod\data\droppod_flame_ca.paa",
			"", "",	// names under the faces, see fn_nameTag.sqf
			"", "", "", "", "", "", "", "",	// the group list, see fn_groupList.sqf
			"\z\73STB\addons\droppod\data\droppod_screens_co.paa"	// the lit screens, see fn_liveScreens.sqf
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
				gunnerAction = "STB73_DropPod_Seat";
				gunnerInAction = "STB73_DropPod_Seat";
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
			class hatches: main_door_rotation	// 1: the ones in the sides are out, with the side pockets
			{
				animPeriod = 2;
			};
			class ammo: main_door_hide {};	// 1: magazines show in the side pockets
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
				condition = "!(this getVariable ['STB73_DropPod_falling', false]) && {!(this getVariable ['STB73_DropPod_sealed', false])} && {this animationSourcePhase 'left_door_rotation' < 0.5}";
				statement = "[this, 'open'] remoteExecCall ['STB73_DropPod_fnc_door', 2]";
			};
			class CloseDoors: OpenDoors
			{
				displayName = "Close the doors";
				condition = "!(this getVariable ['STB73_DropPod_falling', false]) && {!(this getVariable ['STB73_DropPod_sealed', false])} && {this animationSourcePhase 'left_door_rotation' >= 0.5}";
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

	// Missions save the names and values of the attributes, so never rename them
	class STB73_DropPod_Console: Module_F
	{
		scope = 2;
		scopeCurator = 2;
		curatorCanAttach = 1;
		author = AUTHOR;
		displayName = "[73] Drop Pod Console";
		icon = "\a3\ui_f\data\map\vehicleicons\iconparachute_ca.paa";
		portrait = "\a3\ui_f\data\map\vehicleicons\iconparachute_ca.paa";
		category = "STB73_Modules";
		function = "STB73_DropPod_fnc_consoleModule";
		functionPriority = 1;
		isGlobal = 0;
		isTriggerActivated = 0;
		isDisposable = 0;
		is3DEN = 0;
		class Attributes: AttributesBase
		{
			class pods: Edit
			{
				property = "STB73_DropPod_Console_pods";
				displayName = "Drop pods";
				tooltip = "Variable names of the drop pods, with commas between them, such as pod_1, pod_2, pod_3. For several bays, name each one: Alpha: pod_1, pod_2; Bravo: pod_3, pod_4. Empty: the synced ones, or all within 50 m of the console.";
				typeName = "STRING";
				defaultValue = """""";
			};
			class side: Combo
			{
				property = "STB73_DropPod_Console_side";
				displayName = "Who can use it";
				tooltip = "The side of the players who get the drop menu.";
				typeName = "STRING";
				defaultValue = """ANY""";
				class Values
				{
					class Any {name = "Everyone"; value = "ANY";};
					class West {name = "BLUFOR"; value = "WEST";};
					class East {name = "OPFOR"; value = "EAST";};
					class Independent {name = "Independent"; value = "INDEPENDENT";};
				};
			};
			class ship: Combo
			{
				property = "STB73_DropPod_Console_ship";
				displayName = "Drop from";
				tooltip = "Where the pods hang before the drop. A fixed choice leaves the players no other one.";
				typeName = "STRING";
				defaultValue = """""";
				class Values
				{
					class Players {name = "Players choose"; value = "";};
					class Frigate {name = "Frigate"; value = "Frigate";};
					class Corvette {name = "Corvette"; value = "Corvette";};
					class None {name = "No ship"; value = "None";};
				};
			};
			class height: Edit
			{
				property = "STB73_DropPod_Console_height";
				displayName = "Drop height (m)";
				tooltip = "Where the slider in the menu starts, from 1000 to 6000.";
				typeName = "NUMBER";
				defaultValue = "5000";
			};
			class refill: Checkbox
			{
				property = "STB73_DropPod_Console_refill";
				displayName = "Keep the pods";
				tooltip = "The linked pods stay where they are for the next drop: players and what is stored move into new pods under the ship. Off: each linked pod goes away once it has been used.";
				typeName = "BOOL";
				defaultValue = "true";
			};
			class cleanUp: Edit
			{
				property = "STB73_DropPod_Console_cleanUp";
				displayName = "Remove used pods (min)";
				tooltip = "Minutes after the drop until an empty pod with nobody near it goes away. 0: never.";
				typeName = "NUMBER";
				defaultValue = "10";
			};
			class ModuleDescription: ModuleDescription {};
		};
		class ModuleDescription: ModuleDescription
		{
			description[] =
			{
				"Players who use the synced object, such as a terminal, get the drop menu: who is in which pod, a map for the landing spot, ship, height, spread and countdown. Whoever sits in the pods at zero drops.",
				"Enter the variable names of the drop pods below. Sync triggers to allow landing only inside them.",
				"Zeus: drop it on an object. It gets all drop pods within 50 m."
			};
		};
	};
};
