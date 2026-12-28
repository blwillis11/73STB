// The pose in the pod's seat: hands on the two control sticks, feet on the floor. Made for this seat, from the rest points of the game's own skeleton.
class CfgMovesBasic
{
	class ManActions
	{
		STB73_DropPod_Seat = "STB73_DropPod_Seat";
	};
};
class CfgMovesMaleSdr: CfgMovesBasic
{
	class States
	{
		class Crew;
		class STB73_DropPod_Seat: Crew
		{
			file = "\z\73STB\addons\droppod\data\droppod_seat.rtm";
			looped = 0;
			leftHandIKCurve[] = {1};
			rightHandIKCurve[] = {1};
			leftLegIKCurve[] = {1};
			rightLegIKCurve[] = {1};
		};
	};
};
// The tall characters of Operation TREBUCHET have another skeleton: they keep its own pose
class CfgMovesBasicSevenFoot
{
	class ManActions
	{
		STB73_DropPod_Seat = "OPTRE_Driver_HEV";
	};
};
