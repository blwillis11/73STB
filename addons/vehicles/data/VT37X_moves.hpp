// Written by arma_veh.py: seated animations for the VT-37X (files made by poses.py).
class SensorTemplateActiveRadar;
class STB73_VT37X_SensorActiveRadar: SensorTemplateActiveRadar {};
class SensorTemplateIR;
class STB73_VT37X_SensorIR: SensorTemplateIR {};
class SensorTemplateLaser;
class STB73_VT37X_SensorLaser: SensorTemplateLaser {};
class SensorTemplateNV;
class STB73_VT37X_SensorNV: SensorTemplateNV {};
class SensorTemplatePassiveRadar;
class STB73_VT37X_SensorPassiveRadar: SensorTemplatePassiveRadar {};
class SensorTemplateVisual;
class STB73_VT37X_SensorVisual: SensorTemplateVisual {};
class CfgMagazines
{
    class 8Rnd_82mm_Mo_shells;
    class 8Rnd_82mm_Mo_Smoke_white;
    class 8Rnd_82mm_Mo_Flare_white_illumination;
    #include "M22\magazines.hpp"
    #include "M23\magazines.hpp"

    class 4Rnd_Bomb_04_F;
    class STB73_VT37X_2Rnd_Bombs: 4Rnd_Bomb_04_F
    {
        author="73rd STB";
        count=2;
    };
    class magazine_Fighter01_Gun20mm_AA_x450;
    class STB73_VT37X_600Rnd_20mm: magazine_Fighter01_Gun20mm_AA_x450
    {
        author="73rd STB"; displayName="20 mm"; count=600;
    };
    class magazine_Missile_AMRAAM_D_x1;
    class STB73_VT37X_6Rnd_LRM: magazine_Missile_AMRAAM_D_x1
    {
        author="73rd STB"; displayName="LRM-7 long-range missile"; displayNameShort="LRM-7"; ammo="STB73_VT37X_LRM7"; count=6;
    };
};
class CfgAmmo
{
    class Sh_82mm_AMOS;
    #include "M22\ammo.hpp"
    #include "M23\ammo.hpp"

    class ammo_Missile_AMRAAM_D;
    class STB73_VT37X_LRM7: ammo_Missile_AMRAAM_D
    {
        model="\z\73STB\addons\vehicles\data\VT37X\CAP\VT37X_LRM7.p3d";
        proxyShape="\z\73STB\addons\vehicles\data\VT37X\CAP\VT37X_LRM7.p3d";
    };
};
class CfgMovesBasic
{
    class DefaultDie;
    class ManActions
    {
        STB73_VT37X_Pilot="STB73_VT37X_Pilot_SettleIn";
        STB73_VT37X_Gunner="STB73_VT37X_Gunner";
        STB73_VT37X_Eject="STB73_VT37X_Eject";
        // Empty like the vanilla launchers, the stances below set the gesture
        STB73_GestureReloadM22 = "";
    };
    class Actions
    {
        class NoActions: ManActions
        {
            STB73_GestureReloadM22[] = {"STB73_GestureReloadM22", "Gesture"};
        };
        class LauncherKneelActions: NoActions
        {
            STB73_GestureReloadM22[] = {"STB73_GestureReloadM22Kneel", "Gesture"};
        };
        class LauncherStandActions: LauncherKneelActions
        {
            STB73_GestureReloadM22[] = {"STB73_GestureReloadM22", "Gesture"};
        };
        class LauncherProneActions: LauncherKneelActions
        {
            STB73_GestureReloadM22[] = {"GestureReloadRPG7Kneel", "Gesture"};
        };
    };
};
class CfgGesturesMale
{
    class States
    {
        #include "M22\gestures.hpp"
    };
};
class CfgMovesMaleSdr: CfgMovesBasic
{
    class States
    {
        class AinvPknlMstpSlayWrflDnon_medicOther;
        class AinvPknlMstpSlayWpstDnon_medicOther;
        class AinvPknlMstpSlayWnonDnon_medicOther;
        class AinvPknlMstpSlayWlnrDnon_medicOther;
        #include "M22\moves.hpp"
        #include "M23\moves.hpp"

        class Crew;
        class STB73_VT37X_Pilot: Crew
        {
            file="\z\73STB\addons\vehicles\data\VT37X\ANIM\vt37x_pilot_idle.rtm";
            speed=0.1;
            interpolateTo[]={"KIA_Pilot_Plane_Fighter",1};
            leftHandIKCurve[]={1};
            rightHandIKCurve[]={1};
        };
        class STB73_VT37X_Pilot_SettleIn: Crew
        {
            file="\z\73STB\addons\vehicles\data\VT37X\ANIM\vt37x_pilot_settlein.rtm";
            speed=0.2;
            looped=0;
            connectTo[]={"STB73_VT37X_Pilot",1};
            interpolateTo[]={"KIA_Pilot_Plane_Fighter",1};
            variantsAI[]={"STB73_VT37X_Pilot",1};
            variantsPlayer[]={"STB73_VT37X_Pilot",1};
            variantAfter[]={5,5,5};
            useIdles=0;
            leftHandIKCurve[]={0};
            rightHandIKCurve[]={0};
        };
        class STB73_VT37X_Gunner: Crew
        {
            file="\z\73STB\addons\vehicles\data\VT37X\ANIM\vt37x_gunner_idle.rtm";
            speed=0.09;
            interpolateTo[]={"KIA_Pilot_Plane_Fighter",1};
            leftHandIKCurve[]={0};
            rightHandIKCurve[]={0};
        };
        class STB73_VT37X_Eject: Crew
        {
            file="\z\73STB\addons\vehicles\data\VT37X\ANIM\vt37x_eject.rtm";
            speed=1;
            interpolateTo[]={"KIA_Pilot_Plane_Fighter_Ejection",1};
            leaning="empty";
            leftHandIKCurve[]={0};
            rightHandIKCurve[]={0};
        };
    };
};
