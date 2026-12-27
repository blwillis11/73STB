// 7.62x51mm AR
class TCP_B_762x51_Ball;

class STB73_B_762x51_Ball: TCP_B_762x51_Ball
{
};
class STB73_B_762x51_Ball_Tracer: STB73_B_762x51_Ball
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_B_762x51_Ball_Tracer_Yellow: STB73_B_762x51_Ball
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_yellow";
};
class STB73_B_762x51_Ball_Tracer_IR: STB73_B_762x51_Ball
{
    nvgOnly=1;
    model = "\A3\Weapons_f\Data\bullettracer\tracer_white";
};
class STB73_B_762x51_Dual: STB73_B_762x51_Ball
{
    effectFly="AmmoUnderwater";
    waterFriction=-0.001;
};

class TCP_B_762x51_BTHP;

class STB73_B_762x51_BTHP: TCP_B_762x51_BTHP
{
};
class STB73_B_762x51_BTHP_Tracer: STB73_B_762x51_BTHP
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_B_762x51_BTHP_Tracer_Yellow: STB73_B_762x51_BTHP
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_yellow";
};
class STB73_B_762x51_BTHP_Tracer_IR: STB73_B_762x51_BTHP
{
    nvgOnly=1;
    model = "\A3\Weapons_f\Data\bullettracer\tracer_white";
};


class TCP_B_762x51_AP;

class STB73_B_762x51_HVAP: TCP_B_762x51_AP
{
};
class STB73_B_762x51_HVAP_Tracer: STB73_B_762x51_HVAP
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_B_762x51_HVAP_Tracer_Yellow: STB73_B_762x51_HVAP
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_yellow";
};
class STB73_B_762x51_HVAP_Tracer_IR: STB73_B_762x51_HVAP
{
    nvgOnly=1;
    model = "\A3\Weapons_f\Data\bullettracer\tracer_white";
};

// 9.5x40mm BR

class TCP_B_95x40_Ball;
class STB73_95x40_AP: TCP_B_95x40_Ball
{
};
class STB73_95x40_AP_Tracer: STB73_95x40_AP
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_95x40_AP_Tracer_Yellow: STB73_95x40_AP
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_yellow";
};
class STB73_95x40_AP_Tracer_IR: STB73_95x40_AP
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_white";
    nvgOnly=1;
};

class STB73_B_95x40_Ball: TCP_B_95x40_Ball {
};
class STB73_B_95x40_Tracer:STB73_B_95x40_Ball{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_B_95x40_Tracer_Yellow:STB73_B_95x40_Ball{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_yellow";
};

// 12 gauge
class TCP_B_12Gauge_Pellets_Submunition;
class TCP_B_12Gauge_Slug;
class STB73_12Gauge_Pellets: TCP_B_12Gauge_Pellets_Submunition
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_red";
    submunitionAmmo="TCP_B_12Gauge_Pellets_Submunition_Deploy";
};
class STB73_12Gauge_Slugs: TCP_B_12Gauge_Slug
{
    model = "\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class OPTRE_12Gauge_Smoke;
class STB73_12Gauge_Smoke: OPTRE_12Gauge_Smoke
{
    hit = 2;
    caliber = 0.1;
    typicalSpeed = 550;
    smokeColor[] = {1, 1, 1, 1};
    timeToLive = 10;
    fuseDistance = 0;
};

// 5.23x23mm
class TCP_B_5x23_Ball;

class STB73_5x23_Caseless:TCP_B_5x23_Ball
{
};
class STB73_5x23_Caseless_Tracer:STB73_5x23_Caseless
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_5x23_Caseless_Tracer_Yellow:STB73_5x23_Caseless
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_yellow";
};
class STB73_5x23_Caseless_Tracer_IR:STB73_5x23_Caseless
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_white";
    nvgOnly=1;
};

class STB73_5x23_Caseless_NARQ:STB73_5x23_Caseless
{
    hit=1;
    caliber=0.1;
    dosage=0.6;
};
class STB73_5x23_Caseless_NARQ_Tracer:STB73_5x23_Caseless_NARQ
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_green";
};

// .45 ACP, vanilla damage

class B_45ACP_Ball;
class STB73_B_45ACP_Ball: B_45ACP_Ball
{
};

// 12.7x40mm

class TCP_B_127x30_Ball;

class STB73_B_127x30_Ball:TCP_B_127x30_Ball
{
};
class STB73_B_127x30_Ball_Tracer:STB73_B_127x30_Ball
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_B_127x30_Ball_Tracer_Yellow:STB73_B_127x30_Ball
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_yellow";
};
class STB73_B_127x30_Ball_Tracer_IR:STB73_B_127x30_Ball
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_white";
    nvgOnly=1;
};
class STB73_B_127x30_NARQ_Tracer: STB73_B_127x30_Ball
{
    hit=1;
    caliber=0.1;
    dosage=0.6;
    model="\A3\Weapons_f\Data\bullettracer\tracer_green";
    aiAmmoUsageFlags = 192;
    allowAgainstInfantry = 1;
};

// 14.5x114mm
class nswep_m232_145x114_APFSDS;
class NSWep_M232_145x114_APFSDS_TG;
class NSWep_M232_145x114_APFSDS_TR;
class NSWep_M232_145x114_APFSDS_TC;
class NSWep_M232_145x114_APFSDS_TIR;

class STB73_M232_145x114_APFSDS:nswep_m232_145x114_APFSDS
{
    caliber=4;
    hit=105;
    ACE_ballisticCoefficients[]= {0.757};
    ACE_muzzleVelocities[] = {1400,1400};
    ACE_caliber=14.5;
    ACE_bulletLength=50;
    ACE_bulletMass=65;
    ACE_ammoTempMuzzleVelocityShifts[]={-2.55,-2.47,-2.25,-2.1199999,-1.6799999,-1.28,-7.6399999,-1.3,0.58999997,1.51,2.6099999};

    ACE_velocityBoundaries[]={};
    ACE_standardAtmosphere="ICAO";
    ACE_dragModel=7;
    ACE_muzzleVelocityVariationSD=0.1;
    ACE_barrelLengths[]={400,450,500,550,600,700,1000};
};
class STB73_M232_145x114_APFSDS_TG:STB73_M232_145x114_APFSDS
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_green";
};
class STB73_M232_145x114_APFSDS_TR:STB73_M232_145x114_APFSDS
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_red";
};
class STB73_M232_145x114_APFSDS_TC:STB73_M232_145x114_APFSDS
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_blue";
};
class STB73_M232_145x114_APFSDS_TIR:STB73_M232_145x114_APFSDS
{
    model="\A3\Weapons_f\Data\bullettracer\tracer_white";
    nvgOnly=1;
};


// Launcher ammo
class R_MRAAWS_HEAT_F;
class STB73_50x137_HEAT: R_MRAAWS_HEAT_F
{
    model="\A3\weapons_f\launchers\RPG32\pg32v_rocket.p3d";
    caliber=10;
    hit=950;
    indirectHit=200;
    indirectHitRange=0.050000001;
    timeToLive=30;
    allowAgainstInfantry=0;
};
class R_MRAAWS_HE_F;
class STB73_50X137_HE: R_MRAAWS_HE_F
{
    caliber=0;
    hit=400;
    indirectHit=200;
    indirectHitRange=5;
    allowAgainstInfantry=1;
};
class STB73_50x137_PEN: STB73_50X137_HE
{
    caliber=20;
    hit=1200;
    indirectHit=0;
    indirectHitRange=0;
    explosive=0;
    fuseDistance=0;
    allowAgainstInfantry=0;
};

class TCP_M_102mm_HEAT;


class STB73_HEAT:TCP_M_102mm_HEAT{
    maxSpeed=350;
    hit = 800;
    irLock=1;
    airLock=1;
    laserLock=0;
    nvLock=0;
    class Components
    {
        class SensorsManagerComponent
        {
            class Components
            {
                class IRSensorComponent: SensorTemplateIR
                {
                    angleRangeHorizontal=7;
                    angleRangeVertical=4.5;
                    groundNoiseDistanceCoef=-1;
                    maxGroundNoiseDistance=-1;
                    maxTrackableSpeed=250;
                    class AirTarget: AirTarget
                    {
                        maxRange=3500;
                    };
                    class GroundTarget: GroundTarget
                    {
                        maxRange=2500;
                    };
                };
                class LaserSensorComponent: SensorTemplateLaser
                {
                    angleRangeHorizontal=90;
                    angleRangeVertical=70;
                    maxTrackableSpeed=55;
                };
            };
        };
    };
    class ace_missileguidance {
        enabled = 0; // Enable missile guidance (0-disabled, 1-enabled)
        minDeflection = 0.00025;  // Minimum flap deflection for guidance
        maxDeflection = 0.001;  // Maximum flap deflection for guidance
        incDeflection = 0.0005;  // The increment in which deflection adjusts
        canVanillaLock = 1;  // Enable vanilla lock, only applicable to non-cadet modes, 'recruit' always uses vanilla locking (0-disabled, 1-enabled)
        defaultSeekerType = "SACLOS";  // Default seeker type
        seekerTypes[] = {"SALH", "SACLOS"};  // Seeker types available
        defaultSeekerLockMode = "LOAL";  // Default seeker lock mode
        seekerLockModes[] = {"LOAL", "LOBL"};  // Seeker lock modes available
        seekerAngle = 90;  // Angle in front of the missile which can be searched
        seekerAccuracy = 1;  // Seeker accuracy multiplier
        seekerMinRange = 1;  // Minimum range from the missile which the seeker can visually search
        seekerMaxRange = 2500;  // Maximum from the missile which the seeker can visually search
        defaultAttackProfile = "LIN";  // Default attack profile
        attackProfiles[] = {"LIN", "DIR"};  // Attack profiles available
    };
    weaponLockSystem="2 + 16";
};
class STB73_HEAT_Laser:STB73_HEAT{
    autoSeekTarget=1;
    lockSeekRadius=2500;
    maxControlRange=10000;
    irLock=0;
    airLock=0;
    lockType=0;
    laserLock=1;
    maxSpeed=350;
    hit = 800;
    nvLock=0;
    cmImmunity=1;
    missileKeepLockedCone=360;
    missileLockCone=300;
    trackOversteer=1;
    trackLead=0.5;
    manualControl=0;
    flightProfiles[]=
    {
        "LOALDistance"
    };
    class Direct
    {
    };
    class LOALDistance: Direct
    {
        lockSeekDistanceFromParent=1;
    };
    class ace_missileguidance: STB73_ace_missileguidance_type_M41_Laser
    {
    };
};
class STB73_HEAP:STB73_HEAT{
    maxSpeed=350;
    allowAgainstInfantry = 1;
    proximityExplosionDistance = 0;
    hit = 300;
};
class STB73_HEAA:STB73_HEAT
{
    hit = 650;
    aiAmmoUsageFlags=256;
    allowAgainstInfantry=0;
    indirectHit = 150;
    warheadName="TandemHEAT";
    submunitionAmmo="ammo_Penetrator_Vorona";
    effectsMissile="missile3";
    indirectHitRange = 4;
    explosive=0.80000001;
    cmImmunity = 0.85;
    maneuvrability = 28;
    maxControlRange = 30000;
    missileKeepLockedCone = 180;
    missileLockCone = 60;
    missileLockMaxDistance = 20000;
    missileLockMinDistance = 50;
    missileLockMaxSpeed = 1200;
    maxSpeed = 800;
    class Components
    {
        class SensorsManagerComponent
        {
            class Components
            {
                class IRSensorComponent: SensorTemplateIR
                {
                    class AirTarget
                    {
                        minRange=25;
                        maxRange=4000;
                        objectDistanceLimitCoef=-1;
                        viewDistanceLimitCoef=1;
                    };
                    class GroundTarget
                    {
                        minRange=0;
                        maxRange=0;
                        objectDistanceLimitCoef=0;
                        viewDistanceLimitCoef=0;
                    };
                    maxTrackableSpeed=175;
                    angleRangeHorizontal=10;
                    angleRangeVertical=10;
                    minTrackableATL=5;
                    maxTrackableATL=1000;
                };
            };
        };
    };
};
class G_40mm_Smoke;
class G_40mm_SmokeRed;
class G_40mm_SmokeGreen;
class G_40mm_SmokeYellow;
class G_40mm_SmokePurple;
class G_40mm_SmokeBlue;
class G_40mm_SmokeOrange;

#define OPTRE_IMPACTGLVALUES \
	deflecting=5;\
	explosive = 1;\
	simulation = "shotShell";\
	explosionTime = 0;\
	fuseDistance = 0;

class STB73_40mm_Shell_Smoke_White: G_40mm_Smoke
{
    author=AUTHOR;
    OPTRE_IMPACTGLVALUES
    explosionEffects = "OPTRE_Effect_GL_White";
    model="\TCP\Weapons\Ammo\40\Smoke\mag_40mm_1rnd_Smoke_White.p3d";
    timetolive = 60; //60 in smokes
};
class STB73_40mm_Shell_Smoke_Blue: G_40mm_SmokeBlue
{
    model="\TCP\Weapons\Ammo\40\Smoke\mag_40mm_1rnd_Smoke_Blue.p3d";
    OPTRE_IMPACTGLVALUES
    effectsSmoke="SmokeShellBlueEffect";
    explosionEffects = "OPTRE_Effect_GL_Blue";
    smokeColor[]={0.1183,0.1867,1,1};
};
class STB73_40mm_Shell_Smoke_Green: G_40mm_SmokeGreen
{
    model="\TCP\Weapons\Ammo\40\Smoke\mag_40mm_1rnd_Smoke_Green.p3d";
    effectsSmoke="SmokeShellGreenEffect";
    OPTRE_IMPACTGLVALUES
    explosionEffects = "OPTRE_Effect_GL_Green";
    smokeColor[]={0.21250001,0.62580001,0.48910001,1};
};
class STB73_40mm_Shell_Smoke_Orange: G_40mm_SmokeOrange
{
    model="\TCP\Weapons\Ammo\40\Smoke\mag_40mm_1rnd_Smoke_Orange.p3d";
    effectsSmoke="SmokeShellOrangeEffect";
    OPTRE_IMPACTGLVALUES
    explosionEffects = "OPTRE_Effect_GL_Orange";
    smokeColor[]={0.66970003,0.22750001,0.10053,1};
};
class STB73_40mm_Shell_Smoke_Purple: G_40mm_SmokePurple
{
    model="\TCP\Weapons\Ammo\40\Smoke\mag_40mm_1rnd_Smoke_Purple.p3d";
    effectsSmoke="SmokeShellPurpleEffect";
    OPTRE_IMPACTGLVALUES
    explosionEffects = "OPTRE_Effect_GL_Purple";
    smokeColor[]={0.4341,0.1388,0.41440001,1};
};
class STB73_40mm_Shell_Smoke_Red: G_40mm_SmokeRed
{
    model="\TCP\Weapons\Ammo\40\Smoke\mag_40mm_1rnd_Smoke_Red.p3d";
    effectsSmoke="SmokeShellRedEffect";
    OPTRE_IMPACTGLVALUES
    explosionEffects = "OPTRE_Effect_GL_Red";
    smokeColor[]={0.84380001,0.1383,0.1353,1};
};
class STB73_40mm_Shell_Smoke_Yellow: G_40mm_SmokeYellow
{
    model="\TCP\Weapons\Ammo\40\Smoke\mag_40mm_1rnd_Smoke_Yellow.p3d";
    effectsSmoke="SmokeShellYellowEffect";
    OPTRE_IMPACTGLVALUES
    explosionEffects = "OPTRE_Effect_GL_Yellow";
    smokeColor[]={0.98830003,0.86059999,0.071900003,1};
};

class GrenadeBase;
class STB73_40mm_Shell_HE: GrenadeBase
{
    author=AUTHOR;
    warheadName="HE";
    hit=80;
    indirectHit=8;
    indirectHitRange=6;
    cartridge="";
    pictureWire="\TCP\Weapons\Ammo\40\HE\data\ui\icon_ammo_40_W_CA.paa";
    explosive=1;
    explosionSoundEffect="DefaultExplosion";
    fuseDistance=15;
    whistleDist=16;
    simulation="shotShell";
    visibleFire=1;
    visibleFireTime=3;
    audibleFire=30;
    dangerRadiusBulletClose=8;
    dangerRadiusHit=60;
    suppressionRadiusBulletClose=6;
    suppressionRadiusHit=24;
    cost=10;
    airLock=1;
    typicalSpeed=76;
    deflecting=5;
    deflectionSlowDown=0.75;
    TCP_ammoMinTimeToLive=0;
    explosionTime=0;
    timeToLive=20;
    caliber=1.0526316;
    model="\TCP\Weapons\Ammo\40\HE\mag_40mm_1rnd.p3d";
    tracerScale=0.69999999;
    tracerStartTime=0.0074999998;
    tracerEndTime=5;
    airFriction=-0.001;
    soundHit1[]=
    {
        "A3\Sounds_F\arsenal\explosives\Grenades\Explosion_gng_grenades_01",
        3.1622777,
        1,
        1500
    };
    soundHit2[]=
    {
        "A3\Sounds_F\arsenal\explosives\Grenades\Explosion_gng_grenades_02",
        3.1622777,
        1,
        1500
    };
    soundHit3[]=
    {
        "A3\Sounds_F\arsenal\explosives\Grenades\Explosion_gng_grenades_03",
        3.1622777,
        1,
        1500
    };
    soundHit4[]=
    {
        "A3\Sounds_F\arsenal\explosives\Grenades\Explosion_gng_grenades_04",
        3.1622777,
        1,
        1500
    };
    multiSoundHit[]=
    {
        "soundHit1",
        0.25,
        "soundHit2",
        0.25,
        "soundHit3",
        0.25,
        "soundHit4",
        0.25
    };
    class CamShakeExplode
    {
        power=8;
        duration=1.2;
        frequency=20;
        distance=74.596397;
    };
    class CamShakeHit
    {
        power=20;
        duration=0.40000001;
        frequency=20;
        distance=1;
    };
    class CamShakeFire
    {
        power=0;
        duration=0.2;
        frequency=20;
        distance=0;
    };
    class CamShakePlayerFire
    {
        power=0;
        duration=0.1;
        frequency=20;
        distance=1;
    };
};
class STB73_40mm_Shell_TD: STB73_40mm_Shell_HE
{
    author=AUTHOR;
    warheadName="TD";
    cost=10;
    airLock=1;
    typicalSpeed=76;
    deflecting=30;
    TCP_ammoMinTimeToLive=2;
    explosionTime=15;
    timeToLive=16;
    caliber=1.0526316;
    airFriction=-0.001;
};
class BulletBase;
class STB73_F_Sub_Signal_Base: BulletBase
{
    airFriction=-0.021600001;
    hit=0;
    model="\A3\Weapons_F_Kart\Ammo\tracer_green.p3d";
    simulation="shotSubmunitions";
    submunitionConeAngle=35;
    submunitionConeType[]=
    {
        "poissondisccenter",
        3
    };
    tracerScale=5;
    tracerStartTime=0.1;
    triggerTime=0.89999998;
};
class STB73_F_40_Signal_Green: STB73_F_Sub_Signal_Base
{
    pictureWire="TCP\Weapons\Ammo\40\HE\data\ui\icon_ammo_40_W_CA.paa";
    model="\A3\Weapons_F_Kart\Ammo\tracer_green.p3d";
    submunitionAmmo="TCP_F_Signal_Green";
};
class STB73_F_40_Signal_Red: STB73_F_Sub_Signal_Base
{
    pictureWire="TCP\Weapons\Ammo\40\HE\data\ui\icon_ammo_40_W_CA.paa";
    model="\A3\Weapons_F_Kart\Ammo\tracer_red.p3d";
    submunitionAmmo="TCP_F_Signal_Red";
};
class STB73_F_40_Signal_White: STB73_F_Sub_Signal_Base
{
    pictureWire="TCP\Weapons\Ammo\40\HE\data\ui\icon_ammo_40_W_CA.paa";
    model="\A3\weapons_f\ammo\flare_white.p3d";
    submunitionAmmo="TCP_F_Signal_White";
};
class STB73_F_40_Signal_Yellow: STB73_F_Sub_Signal_Base
{
    pictureWire="TCP\Weapons\Ammo\40\HE\data\ui\icon_ammo_40_W_CA.paa";
    model="\A3\weapons_f\ammo\flare_yellow.p3d";
    submunitionAmmo="TCP_F_Signal_Yellow";
};

// Age of Reclamation's needle ammo names six sounds that it never defines, which shows a "No entry" box at the main menu.
// They stay silent, as they were.
class AoR_Blamite: BulletBase
{
    soundBlamiteHit1[]={"",1,1};
    soundBlamiteHit2[]={"",1,1};
    soundBlamiteHit3[]={"",1,1};
    soundImpactBlamite1[]={"",1,1};
    soundImpactBlamite2[]={"",1,1};
    soundImpactBlamite3[]={"",1,1};
};
