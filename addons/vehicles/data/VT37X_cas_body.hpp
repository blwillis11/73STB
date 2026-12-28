    // VT-37X CAS: one seat, fixed seven-barrel 30 mm gun fired by the pilot. Everything not named here comes from the two-seater. Written by cas_cfg.py.
    model="\z\73STB\addons\vehicles\data\VT37X\CAS\VT37X_CAS.p3d";
    memoryPointGun="Gatling_barrels_end";
    selectionFireAnim="cannon_muzzleflash";
    gunAimDown=0;
    memoryPointDriverOptics="PilotCamera_pos";
    unitInfoType="RscOptics_CAS_Pilot";
    driverWeaponsInfoType="RscOptics_CAS_01_TGP";
    weapons[]={"Gatling_30mm_Plane_CAS_01_F","missiles_SCALPEL","rockets_Skyfire","STB73_VT37X_Bombs","missiles_ASRAAM","Laserdesignator_pilotCamera","CMFlareLauncher"};
    magazines[]={"1000Rnd_Gatling_30mm_Plane_CAS_01_F","8Rnd_LG_scalpel","38Rnd_80mm_rockets","STB73_VT37X_2Rnd_Bombs","4Rnd_AAA_missiles","Laserbatteries","168Rnd_CMFlare_Chaff_Magazine"};
    hiddenSelections[]={"camo_hull","camo_wings","camo_mechanical","camo_weapons","camo_cockpit","camo_gps","camo_cas","camo_aero","camo_hull2","camo_hull3","camo_wings2","camo_shell"};
    hiddenSelectionsTextures[]=
    {
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_wings_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_mechanical_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_weapons_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_cockpit_co.paa",
        "#(argb,8,8,3)color(0.01,0.04,0.05,1,CO)",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_cas_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_aero_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull2_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull3_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_wings2_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_shell_co.paa"
    };
    class EjectionSystem: EjectionSystem
    {
        EjectionSeats=1;
        CanopyClass="STB73_VT37X_CAS_Canopy";
    };
    class Turrets {};
    class ViewPilot: ViewPilot
    {
        initAngleX=-3;
    };
    class Components: Components
    {
                    class SensorsManagerComponent
            {
                class Components
                {
                    class IRSensorComponent: STB73_VT37X_SensorIR
                    {
                        class AirTarget
                        {
                            minRange=500;
                            maxRange=4000;
                            objectDistanceLimitCoef=-1;
                            viewDistanceLimitCoef=1;
                        };
                        class GroundTarget
                        {
                            minRange=500;
                            maxRange=4000;
                            objectDistanceLimitCoef=1;
                            viewDistanceLimitCoef=1;
                        };
                        angleRangeHorizontal=50;
                        angleRangeVertical=37;
                        maxTrackableSpeed=75;
                        animDirection="Cannon_rot";
                    };
                    class VisualSensorComponent: STB73_VT37X_SensorVisual
                    {
                        class AirTarget
                        {
                            minRange=500;
                            maxRange=4000;
                            objectDistanceLimitCoef=-1;
                            viewDistanceLimitCoef=1;
                        };
                        class GroundTarget
                        {
                            minRange=500;
                            maxRange=4000;
                            objectDistanceLimitCoef=1;
                            viewDistanceLimitCoef=1;
                        };
                        angleRangeHorizontal=50;
                        angleRangeVertical=37;
                        maxTrackableSpeed=75;
                        animDirection="Cannon_rot";
                    };
                    class ActiveRadarSensorComponent: STB73_VT37X_SensorActiveRadar
                    {
                        class AirTarget
                        {
                            minRange=5000;
                            maxRange=5000;
                            objectDistanceLimitCoef=-1;
                            viewDistanceLimitCoef=-1;
                        };
                        class GroundTarget
                        {
                            minRange=4000;
                            maxRange=4000;
                            objectDistanceLimitCoef=-1;
                            viewDistanceLimitCoef=-1;
                        };
                        angleRangeHorizontal=120;
                        angleRangeVertical=80;
                        groundNoiseDistanceCoef=-1;
                        maxGroundNoiseDistance=-1;
                        minSpeedThreshold=0;
                        maxSpeedThreshold=0;
                        aimDown=40;
                    };
                    class PassiveRadarSensorComponent: STB73_VT37X_SensorPassiveRadar
                    {
                    };
                    class LaserSensorComponent: STB73_VT37X_SensorLaser
                    {
                    angleRangeHorizontal=360;
                    angleRangeVertical=360;
                    };
                    class NVSensorComponent: STB73_VT37X_SensorNV
                    {
                    };
                };
            };
    };
    class pilotCamera
    {
        class OpticsIn
        {
            class Wide
            {
                opticsDisplayName="WFOV"; initFov="(30 / 120)"; minFov="(30 / 120)"; maxFov="(30 / 120)"; gunnerOpticsModel="\A3\Drones_F\Weapons_F_Gamma\Reticle\UAV_Optics_Gunner_wide_F.p3d";
                initAngleX=0; minAngleX=0; maxAngleX=0; initAngleY=0; minAngleY=0; maxAngleY=0; directionStabilized=1; visionMode[]={"Normal","NVG","Ti"}; thermalMode[]={0,1};
            };
            class Medium: Wide
            {
                opticsDisplayName="MFOV"; initFov="(6 / 120)"; minFov="(6 / 120)"; maxFov="(6 / 120)"; gunnerOpticsModel="\A3\Drones_F\Weapons_F_Gamma\Reticle\UAV_Optics_Gunner_medium_F.p3d";
            };
            class Narrow: Wide
            {
                opticsDisplayName="NFOV"; initFov="(2 / 120)"; minFov="(2 / 120)"; maxFov="(2 / 120)"; gunnerOpticsModel="\A3\Drones_F\Weapons_F_Gamma\Reticle\UAV_Optics_Gunner_narrow_F.p3d";
            };
        };
        minTurn=-360; maxTurn=360; initTurn=0; minElev=-5; maxElev=90; initElev=5;
        maxXRotSpeed=1; maxYRotSpeed=1; maxMouseXRotSpeed=0.5; maxMouseYRotSpeed=0.5; pilotOpticsShowCursor=1; controllable=1;
    };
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
            "z\73STB\addons\vehicles\data\VT37X\vt37x_cas.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_cas_damage.rvmat",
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
    class AnimationSources: AnimationSources
    {
        class Cannon_revolving_source { source="revolving"; weapon="Gatling_30mm_Plane_CAS_01_F"; };
        class Cannon_muzzleflash_source { source="reload"; weapon="Gatling_30mm_Plane_CAS_01_F"; };
    };
    class Wheels: Wheels
    {
        class Wheel_1: Wheel_1 { sprungMass=2303; springStrength=207237; springDamperRate=30583; };
        class Wheel_2: Wheel_2 { sprungMass=5849; springStrength=526382; springDamperRate=77680; };
        class Wheel_3: Wheel_3 { sprungMass=5849; springStrength=526382; springDamperRate=77680; };
    };
