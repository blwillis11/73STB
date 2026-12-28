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
			class preload {};	// every machine: loads the loose parts before the first drop
			class land {};		// server: the pod is down
			class loosen {};	// server: a landed pod's doors and pockets move smoothly
			class placed {};	// server: a pod placed in the editor stands with open doors
			class door {};		// server: open, close or blow the doors
			class throwDoor {};	// server: where the blown door goes
			class flyDoor {};	// every machine: shows it on the way
			class nextCamera {};	// one player: another picture on the right screen
			class leaderCamera {postInit = 1;};	// every player: films the team leader for that screen
			class groupList {};	// the player's group on the tall screen
			class liveScreens {};	// the player in a pod: real values on the lit screens
			class threat {};		// enemies spotted around the landing spots
			class nameTag {};	// a name for those screens
			class rack {postInit = 1;};	// every player: shows the stored weapons on the racks
			class start {};		// server: lets one pod go
			class console {};	// server: makes an object the console of some pods
			class consoleModule {};	// server: the module that does it
			class menu {};		// one player: the drop menu
			class launch {};	// server: countdown, ship, and the drop picked in the menu
			class changePod {};	// one soldier's machine: out of one pod and into another
			class moveCargo {};	// server: everything stored in one pod goes into another
			class ship {};		// server: puts a ship into the sky with the pods in its bays
			class seat {};		// players in the pods: countdown and shaking before the drop
			class going {};		// the pods of a console that would drop right now
			class spotFor {};	// where one of many pods should land
			class cleanUp {};	// server: used pods go away after a while
			class placeFor {};	// server: a free spot of ground for one pod
		};
	};
};
