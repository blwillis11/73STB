/*
    Ships the pods can hang under, here those of Operation TREBUCHET. Without the mod that has the ship, the menu leaves it out.
    parts[] = {{class, place}, ...}   the first one is the ship itself, the others are placed from its middle
    rows[]  = {{first place, from one pod to the next, pods, direction}, ...}   bays for the pods, filled row by row
*/
class STB73_DropPod_Ships
{
	class Frigate
	{
		name = "FRIGATE";
		parts[] = {{"OPTRE_Frigate_UNSC", {0, 0, 0}}};
		rows[] =
		{
			{{-50, -20, -15.4}, {0, 6, 0}, 24, 90},
			{{50, -20, -15.4}, {0, 6, 0}, 24, 270}
		};
	};
	class Corvette
	{
		name = "CORVETTE";
		parts[] =
		{
			{"OPTRE_tail", {0, 0, 0}},
			{"OPTRE_engine_left", {-30.4727, 3.19775, -9.59546}},
			{"OPTRE_engine_right", {30.4927, 3.19775, -9.59546}},
			{"OPTRE_center", {0, 47.0559, -9.60315}},
			{"OPTRE_bridge", {-0.0151367, 41.7659, -9.60638}},
			{"OPTRE_center_nose", {0, 86.6682, -9.60181}},
			{"OPTRE_nose", {-0.0200195, 125.304, -9.59991}}
		};
		rows[] =
		{
			{{-18.8252, 8.86279, -0.748383}, {5, 0, 0}, 8, 180},
			{{-18.8252, -14.0374, -0.749481}, {5, 0, 0}, 8, 180},
			{{-18.8252, 46.7913, -22.3492}, {5, 0, 0}, 8, 180},
			{{-18.8252, 20.2451, -22.3492}, {5, 0, 0}, 8, 180},
			{{-18.8252, -2.65552, -0.748383}, {5, 0, 0}, 8, 180},
			{{-18.8252, 33.3865, -22.3492}, {5, 0, 0}, 8, 180}
		};
	};
};
