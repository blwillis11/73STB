// VT-37X tandem-seat VTOL. Flight model, sensors and helmet display come from the vanilla Y-32 base; the rest is our own.
class VTOL_Base_F;
class VTOL_02_base_F: VTOL_Base_F
{
    class EventHandlers;
    class MFD { class AirplaneHUD; class HMD_CMPilot; };
    class ViewPilot;
    class Components;
    class Turrets
    {
        class GunnerTurret;
    };
};
class STB73_VT37X_Base: VTOL_02_base_F
{
    scope=0;
    scopeCurator=0;
    displayName="FV-37 Jackdaw";
    DLC="";
    model="\z\73STB\addons\vehicles\data\VT37X\VT37X.p3d";
    destrType="DestructDefault";
    driverAction="STB73_VT37X_Pilot";
    driverLeftHandAnimName="throttle";
    driverRightHandAnimName="stick";
    driverLeftLegAnimName="";
    driverRightLegAnimName="";
    memoryPointsGetInCargo="";
    memoryPointsGetInCargoDir="";
    VTOLYawInfluence=15;      // Y-32: 6, 2, 8. Hover turning fast enough to aim a fixed gun; STB73_fnc_HoverAssist stops the turn when the keys are let go
    VTOLPitchInfluence=5;
    VTOLRollInfluence=14;
    memoryPointLMissile="Missile_1_pos";
    memoryPointRMissile="Missile_2_pos";
    memoryPointSupply="Supply_pos";
    transportSoldier=0;
    cargoAction[]={};
    selectionRotorStill="";
    selectionRotorMove="";
    extCameraPosition[]={0,1,-20};
    accuracy=0.5;
    class ViewPilot: ViewPilot
    {
        initAngleX=-6;
    };
    maxSpeed=1150;            // these curves run over the speed range: stretched so lift and control stay the same at the same km/h as they were with 900
    envelope[]={0,0.063,2.311,5.667,7.689,8.711,9.333,9.589,9.722,9.8,9.8,9.8,8,1};
    elevatorCoef[]={0.2,0.423,0.56,0.667,0.756,0.819,0.883,0.9,0.9,0.74,0.3};
    aileronCoef[]={0.6,0.856,1.056,1.183,1.2,1.2,0.4};
    rudderCoef[]={0.2,0.639,1.278,1.75,2.133,2.439,2.567,2.694,2.7,2.7,2.7,0.8,0.4};
    weapons[]={"CMFlareLauncher","missiles_ASRAAM","rockets_Skyfire","STB73_VT37X_Bombs"};
    magazines[]={"168Rnd_CMFlare_Chaff_Magazine","4Rnd_AAA_missiles","38Rnd_80mm_rockets","STB73_VT37X_2Rnd_Bombs"};
    hiddenSelections[]={"camo_hull","camo_wings","camo_mechanical","camo_weapons","camo_cockpit","camo_gps","camo_aero","camo_hull2","camo_hull3","camo_wings2","camo_shell"};
    hiddenSelectionsTextures[]=
    {
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_wings_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_mechanical_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_weapons_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_cockpit_co.paa",
            "#(argb,8,8,3)color(0.01,0.04,0.05,1,CO)",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_aero_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull2_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull3_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_wings2_co.paa",
            "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_shell_co.paa"
    };
    mfdMaxUserValues=64;
    #include "VT37X_mfd.hpp"
    class RenderTargets {};
    class TextureSources {};
    textureList[]={};
    animationList[]={};
    class Damage
    {
        tex[]={};
        mat[]=
        {
            "z\73STB\addons\vehicles\data\VT37X\vt37x_hull.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_hull_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_wings.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_wings_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_mechanical.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_mechanical_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_weapons.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_weapons_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_cockpit.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_cockpit_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_aero.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_aero_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_shell.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_shell_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_hull2.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_hull2_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_hull3.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_hull3_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_wings2.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_wings2_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_destruct.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_glass.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_glass_damage.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_glass_damage.rvmat"
        };
    };
    class HitPoints
    {
        class HitHull
        {
            armor=3; explosionShielding=1; name="HitHull"; passThrough=0.5; visual=""; radius=0.4; minimalHit=0.02; depends="Total"; material=-1;
        };
        class HitEngine
        {
            armor=3.25; explosionShielding=0.5; name="HitEngine"; passThrough=0.1; visual=""; radius=0.35; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitEngine2
        {
            armor=3.25; explosionShielding=0.5; name="HitEngine2"; passThrough=0.1; visual=""; radius=0.35; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitFuel
        {
            armor=2.75; explosionShielding=0.5; name="HitFuel"; passThrough=0.5; visual=""; radius=0.35; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitAvionics
        {
            armor=2; explosionShielding=1.5; name="HitAvionics"; passThrough=0.2; visual=""; radius=0.3; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitLAileron
        {
            armor=2.5; explosionShielding=1.5; name="HitLAileron"; passThrough=0.1; visual=""; radius=0.4; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitRAileron
        {
            armor=2.5; explosionShielding=1.5; name="HitRAileron"; passThrough=0.1; visual=""; radius=0.4; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitLCRudder
        {
            armor=2.5; explosionShielding=1.5; name="HitLRudder"; passThrough=0.1; visual=""; radius=0.4; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitRRudder
        {
            armor=2.5; explosionShielding=1.5; name="HitRRudder"; passThrough=0.1; visual=""; radius=0.4; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitLCElevator
        {
            armor=2.5; explosionShielding=1.5; name="HitLElevator"; passThrough=0.1; visual=""; radius=0.4; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitRElevator
        {
            armor=2.5; explosionShielding=1.5; name="HitRElevator"; passThrough=0.1; visual=""; radius=0.4; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitGlass1
        {
            armor=3.25; explosionShielding=1.5; name="HitGlass1"; passThrough=0; visual="glass_1"; radius=0.45; minimalHit=0.02; depends="0"; material=-1;
        };
        class HitGlass2
        {
            armor=3.25; explosionShielding=1.5; name="HitGlass2"; passThrough=0; visual="glass_2"; radius=0.5; minimalHit=0.02; depends="0"; material=-1;
        };
    };
    driverCanEject=0;
    gunnerCanEject=0;
    cargoCanEject=0;
    ejectDeadDriver=0;
    ejectDeadGunner=0;
    class EjectionSystem
    {
        EjectionSeatEnabled=0;      // the vanilla one-seat routine is not used; STB73_fnc_VT37XEject handles both seats. The sounds are read by the vanilla effect.
        EjectionSeats=2;
        CanopyClass="STB73_VT37X_Canopy";
        EjectionSoundExt="Plane_Fighter_01_ejection_ext_sound";
        EjectionSoundInt="Plane_Fighter_01_ejection_in_sound";
    };
    class AnimationSources
    {
        class Wheel_1_source { source="wheel"; wheel="Wheel_1"; };
        class Damper_1_source { source="damper"; wheel="Wheel_1"; };
        class Wheel_2_source { source="wheel"; wheel="Wheel_2"; };
        class Damper_2_source { source="damper"; wheel="Wheel_2"; };
        class Wheel_3_source { source="wheel"; wheel="Wheel_3"; };
        class Damper_3_source { source="damper"; wheel="Wheel_3"; };
        class Cannon_revolving_source { source="revolving"; weapon="gatling_30mm_VTOL_02"; };
        class Cannon_muzzleflash_source { source="reload"; weapon="gatling_30mm_VTOL_02"; };
        class Missiles_revolving_source { source="revolving"; weapon="missiles_SCALPEL"; };
        class AAM_revolving_source { source="revolving"; weapon="missiles_ASRAAM"; };
        class Bombs_revolving_source { source="revolving"; weapon="STB73_VT37X_Bombs"; };
        class HitLAileron { source="Hit"; hitpoint="HitLAileron"; raw=1; };
        class HitRAileron { source="Hit"; hitpoint="HitRAileron"; raw=1; };
        class HitAvionics { source="Hit"; hitpoint="HitAvionics"; raw=1; };
        class HitGlass1 { source="Hit"; hitpoint="HitGlass1"; raw=1; };
        class HitGlass2 { source="Hit"; hitpoint="HitGlass2"; raw=1; };
        class Canopy_source { source="user"; initPhase=0; animPeriod=3; };
        class Bay_source { source="user"; initPhase=0; animPeriod=2; };
        class Airbrake73_source { source="user"; initPhase=0; animPeriod=0.8; };
        class Brake_tilt_source { source="user"; initPhase=0; animPeriod=2.2; };
        class Fan_spin_source { source="user"; initPhase=0; animPeriod=0.12; };
        class Canopy_gone_source { source="user"; initPhase=0; animPeriod=0.001; };
        class Seat_1_gone_source { source="user"; initPhase=0; animPeriod=0.001; };
        class Seat_2_gone_source { source="user"; initPhase=0; animPeriod=0.001; };
        class Seat_1_rail_source { source="user"; initPhase=0; animPeriod=0.22; };
        class Seat_2_rail_source { source="user"; initPhase=0; animPeriod=0.22; };
    };
    class Wheels
    {
        class Wheel_1
        {
            boneName="Wheel_1"; steering=1; side="left"; center="Wheel_1_center"; boundary="Wheel_1_rim"; suspForceAppPointOffset="Wheel_1_center"; tireForceAppPointOffset="Wheel_1_center";
            width=0.3; mass=60; MOI=3; dampingRate=0.1; dampingRateDamaged=1; dampingRateDestroyed=1000; maxBrakeTorque=0; maxHandBrakeTorque=0; suspTravelDirection[]={0,-1,0};
            maxCompression=0.12; maxDroop=0.12; sprungMass=2222; springStrength=199980; springDamperRate=29512; longitudinalStiffnessPerUnitGravity=5000; latStiffX=2; latStiffY=18; frictionVsSlipGraph[]={{0,1},{0.5,1},{1,1}};
        };
        class Wheel_2
        {
            boneName="Wheel_2"; steering=0; side="left"; center="Wheel_2_center"; boundary="Wheel_2_rim"; suspForceAppPointOffset="Wheel_2_center"; tireForceAppPointOffset="Wheel_2_center";
            width=0.32; mass=110; MOI=5.5; dampingRate=0.1; dampingRateDamaged=1; dampingRateDestroyed=1000; maxBrakeTorque=9000; maxHandBrakeTorque=0; suspTravelDirection[]={0,-1,0};
            maxCompression=0.1; maxDroop=0.1; sprungMass=5889; springStrength=530010; springDamperRate=78215; longitudinalStiffnessPerUnitGravity=5000; latStiffX=2; latStiffY=18; frictionVsSlipGraph[]={{0,1},{0.5,1},{1,1}};
        };
        class Wheel_3
        {
            boneName="Wheel_3"; steering=0; side="right"; center="Wheel_3_center"; boundary="Wheel_3_rim"; suspForceAppPointOffset="Wheel_3_center"; tireForceAppPointOffset="Wheel_3_center";
            width=0.32; mass=110; MOI=5.5; dampingRate=0.1; dampingRateDamaged=1; dampingRateDestroyed=1000; maxBrakeTorque=9000; maxHandBrakeTorque=0; suspTravelDirection[]={0,-1,0};
            maxCompression=0.1; maxDroop=0.1; sprungMass=5889; springStrength=530010; springDamperRate=78215; longitudinalStiffnessPerUnitGravity=5000; latStiffX=2; latStiffY=18; frictionVsSlipGraph[]={{0,1},{0.5,1},{1,1}};
        };
    };
    class MarkerLights
    {
        class PositionLight_red_1
        {
            name="PositionLight_red_1_pos"; color[]={0.8,0,0}; ambient[]={0.08,0,0}; intensity=75; drawLight=1; drawLightSize=0.2; drawLightCenterSize=0.04; activeLight=0; dayLight=0; useFlare=0;
            class Attenuation { start=0; constant=0; linear=25; quadratic=50; hardLimitStart=0.75; hardLimitEnd=1; }; blinking=0;
        };
        class PositionLight_red_2: PositionLight_red_1
        {
            name="PositionLight_red_2_pos"; color[]={0.8,0,0}; ambient[]={0.08,0,0}; blinking=0;
        };
        class PositionLight_green_1: PositionLight_red_1
        {
            name="PositionLight_green_1_pos"; color[]={0,0.8,0}; ambient[]={0,0.08,0}; blinking=0;
        };
        class PositionLight_green_2: PositionLight_red_1
        {
            name="PositionLight_green_2_pos"; color[]={0,0.8,0}; ambient[]={0,0.08,0}; blinking=0;
        };
        class PositionLight_white: PositionLight_red_1
        {
            name="PositionLight_white_pos"; color[]={1,1,1}; ambient[]={0.1,0.1,0.1}; blinking=0;
        };
        class CollisionLight_red_1: PositionLight_red_1
        {
            name="CollisionLight_red_1_pos"; color[]={0.8,0,0}; ambient[]={0.08,0,0}; blinking=1; blinkingStartsOn=1; blinkingPattern[]={0.1,0.9}; blinkingPatternGuarantee=0;
        };
        class CollisionLight_red_2: PositionLight_red_1
        {
            name="CollisionLight_red_2_pos"; color[]={0.8,0,0}; ambient[]={0.08,0,0}; blinking=1; blinkingStartsOn=1; blinkingPattern[]={0.1,0.9}; blinkingPatternGuarantee=0;
        };
    };
    class Exhausts
    {
        class Exhaust1 { position="Exhaust_1_pos"; direction="Exhaust_1_dir"; effect="ExhaustsEffectVTOL1HP"; engineIndex=0; };
        class Exhaust2 { position="Exhaust_2_pos"; direction="Exhaust_2_dir"; effect="ExhaustsEffectVTOL1HP"; engineIndex=1; };
        class Exhaust3 { position="Exhaust_3_pos"; direction="Exhaust_3_dir"; effect="ExhaustsEffectVTOL1HP"; engineIndex=0; };
        class Exhaust4 { position="Exhaust_4_pos"; direction="Exhaust_4_dir"; effect="ExhaustsEffectVTOL1HP"; engineIndex=1; };
    };
    class EventHandlers: EventHandlers
    {
        class STB73_VT37X_Canopy
        {
            engine="params ['_v','_on']; if (local _v && _on) then {_v animateSource ['Canopy_source',0]; if (isTouchingGround _v && {hasInterface} && {currentPilot _v isEqualTo ([player, remoteControlled player] select (isRemoteControlling player))}) then {[_v,true] call STB73_fnc_VtolModeSwap}};";
            fired="_this call STB73_fnc_VT37XStore";
        };
    };
    class Turrets: Turrets
    {
        class GunnerTurret: GunnerTurret
        {
            gunnerAction="STB73_VT37X_Gunner";
            gunnerInAction="STB73_VT37X_Gunner";
            gunnerLeftLegAnimName="";
            gunnerRightLegAnimName="";
            #include "VT37X_mfd_gunner.hpp"
            turretInfoType="STB73_RscOptics_VT37X_gunner";
            particlesPos="Cannon_barrel_end";
            particlesDir="Cannon_barrel_beg";
            minElev=-45;
            maxElev=5;
            initElev=0;
            class ViewGunner
            {
                initAngleX=-6; minAngleX=-65; maxAngleX=85; initAngleY=0; minAngleY=-150; maxAngleY=150; initFov=0.75; minFov=0.25; maxFov=1.25; minMoveX=-0.15; maxMoveX=0.15; minMoveY=-0.05; maxMoveY=0.1; minMoveZ=-0.1; maxMoveZ=0.15;
            };
            class OpticsOut
            {
                class Monocular
                {
                    initAngleX=-6; minAngleX=-65; maxAngleX=85; initAngleY=0; minAngleY=-150; maxAngleY=150; initFov=0.75; minFov=0.25; maxFov=1.25;
                    gunnerOpticsModel=""; gunnerOpticsEffect[]={}; visionMode[]={"Normal","NVG"};
                };
            };
            class OpticsIn
            {
                class Wide
                {
                    opticsDisplayName="W"; initAngleX=0; minAngleX=0; maxAngleX=0; initAngleY=0; minAngleY=0; maxAngleY=0; initFov=0.466; minFov=0.466; maxFov=0.466;
                    directionStabilized=1; visionMode[]={"Normal","NVG","Ti"}; thermalMode[]={0,1}; gunnerOpticsModel="\A3\weapons_f\reticle\optics_empty.p3d";
                };
                class Medium: Wide
                {
                    opticsDisplayName="M"; initFov=0.093; minFov=0.093; maxFov=0.093; gunnerOpticsModel="\A3\weapons_f\reticle\optics_empty.p3d";
                };
                class Narrow: Wide
                {
                    opticsDisplayName="N"; initFov=0.029; minFov=0.029; maxFov=0.029; gunnerOpticsModel="\A3\weapons_f\reticle\optics_empty.p3d";
                };
            };
            minTurn=-110;
            maxTurn=110;
            weapons[]={"gatling_30mm_VTOL_02","missiles_SCALPEL","Laserdesignator_mounted"};
            magazines[]={"250Rnd_30mm_HE_shells_Tracer_Red","250Rnd_30mm_APDS_shells_Tracer_Red","8Rnd_LG_scalpel","Laserbatteries"};
        };
    };
    class TransportBackpacks {};
    class TransportItems {};
};
