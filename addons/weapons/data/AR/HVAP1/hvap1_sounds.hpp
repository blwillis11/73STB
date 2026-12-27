// HVAP-1 sounds: .45 ACP, slower than sound, so no crack. Cut from CC0 recordings, see CREDITS.md.
class CfgSoundShaders
{
	class STB73_HVAP1_Closure_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\closure_1.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\closure_2.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\closure_3.ogg",1}};
		volume=0.45;
		range=5;
	};
	class STB73_HVAP1_CloseShot_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_close_1.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_close_2.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_close_3.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_close_4.ogg",1}};
		volume=1;
		range=60;
		rangeCurve[]={{0,1},{20,0.8},{60,0}};
	};
	class STB73_HVAP1_MidShot_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_mid_1.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_mid_2.ogg",1}};
		volume=0.8;
		range=1400;
		rangeCurve[]={{0,0.2},{50,1},{300,0},{1400,0}};
	};
	class STB73_HVAP1_DistShot_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_dist_1.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\shot_dist_2.ogg",1}};
		volume=1;
		range=1400;
		rangeCurve[]={{0,0},{50,0},{300,1},{1400,1}};
	};
	class STB73_HVAP1_TailInterior_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\tail_interior.ogg",1}};
		volume="interior";
		range=400;
		limitation=0;
	};
	class STB73_HVAP1_TailTrees_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\tail_trees.ogg",1}};
		volume="(1-interior/1.4)*trees/3";
		range=1400;
		limitation=1;
	};
	class STB73_HVAP1_TailForest_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\tail_forest.ogg",1}};
		volume="(1-interior/1.4)*forest/3";
		range=1400;
		limitation=1;
	};
	class STB73_HVAP1_TailMeadows_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\tail_meadows.ogg",1}};
		volume="(1-interior/1.4)*(meadows/2 max sea/2)/3";
		range=1400;
		limitation=1;
	};
	class STB73_HVAP1_TailHouses_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\tail_houses.ogg",1}};
		volume="(1-interior/1.4)*houses/3";
		range=1000;
		limitation=1;
	};
	class STB73_HVAP1_SilencerShot_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_close_1.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_close_2.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_close_3.ogg",1},{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_close_4.ogg",1}};
		volume=1;
		range=150;
		rangeCurve[]={{0,1},{30,0.6},{150,0}};
	};
	class STB73_HVAP1_SilencerTailInterior_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_tail_interior.ogg",1}};
		volume="interior";
		range=150;
		rangeCurve[]={{0,1},{50,0.3},{150,0}};
		limitation=0;
	};
	class STB73_HVAP1_SilencerTailTrees_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_tail_forest.ogg",1}};
		volume="(1-interior/1.4)*trees/3";
		range=150;
		rangeCurve[]={{0,1},{150,0.3}};
		limitation=1;
	};
	class STB73_HVAP1_SilencerTailForest_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_tail_forest.ogg",1}};
		volume="(1-interior/1.4)*forest/3";
		range=150;
		rangeCurve[]={{0,1},{150,0.3}};
		limitation=1;
	};
	class STB73_HVAP1_SilencerTailMeadows_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_tail_meadows.ogg",1}};
		volume="(1-interior/1.4)*(meadows/2 max sea/2)/3";
		range=150;
		rangeCurve[]={{0,1},{150,0.3}};
		limitation=1;
	};
	class STB73_HVAP1_SilencerTailHouses_SoundShader
	{
		samples[]={{"z\73STB\addons\weapons\data\AR\HVAP1\sounds\supp_tail_houses.ogg",1}};
		volume="(1-interior/1.4)*houses/3";
		range=150;
		rangeCurve[]={{0,1},{150,0}};
		limitation=1;
	};
};
class CfgSoundSets
{
	class STB73_HVAP1_Shot_SoundSet
	{
		soundShaders[]=
		{
			"STB73_HVAP1_Closure_SoundShader",
			"STB73_HVAP1_CloseShot_SoundShader",
			"STB73_HVAP1_MidShot_SoundShader",
			"STB73_HVAP1_DistShot_SoundShader",
			"STB73_HVAP1_TailInterior_SoundShader"
		};
		volumeFactor=1.6;
		volumeCurve="InverseSquare2Curve";
		sound3DProcessingType="WeaponMediumShot3DProcessingType";
		distanceFilter="weaponShotDistanceFreqAttenuationFilter";
		frequencyRandomizer=0.5;
		spatial=1;
		doppler=0;
		loop=0;
	};
	class STB73_HVAP1_Tail_SoundSet
	{
		soundShaders[]=
		{
			"STB73_HVAP1_TailTrees_SoundShader",
			"STB73_HVAP1_TailForest_SoundShader",
			"STB73_HVAP1_TailMeadows_SoundShader",
			"STB73_HVAP1_TailHouses_SoundShader"
		};
		volumeFactor=1;
		volumeCurve="InverseSquare2Curve";
		sound3DProcessingType="WeaponMediumShotTail3DProcessingType";
		distanceFilter="weaponShotTailDistanceFreqAttenuationFilter";
		frequencyRandomizer=1;
		soundShadersLimit=2;
		spatial=1;
		doppler=0;
		loop=0;
	};
	class STB73_HVAP1_SilencerShot_SoundSet
	{
		soundShaders[]=
		{
			"STB73_HVAP1_Closure_SoundShader",
			"STB73_HVAP1_SilencerShot_SoundShader",
			"STB73_HVAP1_SilencerTailInterior_SoundShader"
		};
		volumeFactor=1;
		volumeCurve="InverseSquare2Curve";
		sound3DProcessingType="WeaponMediumShot3DProcessingType";
		distanceFilter="weaponShotDistanceFreqAttenuationFilter";
		frequencyRandomizer=0.5;
		spatial=1;
		doppler=0;
		loop=0;
	};
	class STB73_HVAP1_SilencerTail_SoundSet
	{
		soundShaders[]=
		{
			"STB73_HVAP1_SilencerTailTrees_SoundShader",
			"STB73_HVAP1_SilencerTailForest_SoundShader",
			"STB73_HVAP1_SilencerTailMeadows_SoundShader",
			"STB73_HVAP1_SilencerTailHouses_SoundShader"
		};
		volumeFactor=0.6;
		volumeCurve="InverseSquare2Curve";
		sound3DProcessingType="WeaponMediumShotTail3DProcessingType";
		distanceFilter="weaponShotTailDistanceFreqAttenuationFilter";
		frequencyRandomizer=1;
		soundShadersLimit=2;
		spatial=1;
		doppler=0;
		loop=0;
	};
};
