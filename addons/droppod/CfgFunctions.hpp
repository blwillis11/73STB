class CfgFunctions
{
	class STB73_DropPod
	{
		tag = "STB73_DropPod";
		class DropPod
		{
			file = "z\73STB\addons\droppod\functions";
			class drop {};		// server: sends soldiers down, one pod each
			class fall {};		// every machine: flies one pod and shows its smoke and sounds
			class land {};		// server: the pod is down
			class door {};		// server: open, close or blow the doors
			class nextCamera {};	// one player: another picture on the right screen
			class leaderCamera {postInit = 1;};	// every player: films the team leader for that screen
			class nameTag {};	// a name for those screens
			class rack {postInit = 1;};	// every player: shows the stored weapons on the racks
			class placeFor {};	// server: a free spot of ground for one pod
		};
	};
};
