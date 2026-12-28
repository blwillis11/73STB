    // VT-37X CAP: air-to-air two-seater. The pilot has a fixed 20 mm gun and all missiles, the back seat turns the search ball on the nose. Everything not named here comes from the two-seater. Written by cap_cfg.py.
    model="\z\73STB\addons\vehicles\data\VT37X\CAP\VT37X_CAP.p3d";
    memoryPointGun="Gatling_barrels_end";
    selectionFireAnim="cannon_muzzleflash";
    gunAimDown=0;
    weapons[]={"STB73_VT37X_Gun20","STB73_VT37X_LRM","missiles_ASRAAM","CMFlareLauncher"};
    magazines[]={"STB73_VT37X_600Rnd_20mm","STB73_VT37X_6Rnd_LRM","4Rnd_AAA_missiles","168Rnd_CMFlare_Chaff_Magazine"};
    hiddenSelections[]={"camo_hull","camo_wings","camo_mechanical","camo_weapons","camo_cockpit","camo_gps","camo_cap","camo_aero","camo_hull2","camo_hull3","camo_wings2","camo_shell"};
    hiddenSelectionsTextures[]=
    {
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_wings_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_mechanical_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_weapons_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_cockpit_co.paa",
        "#(argb,8,8,3)color(0.01,0.04,0.05,1,CO)",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_cap_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_aero_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull2_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull3_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_wings2_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_shell_co.paa"
    };
    class Turrets: Turrets
    {
        class GunnerTurret: GunnerTurret
        {
            gunnerName="Radar operator";
            weapons[]={"Laserdesignator_mounted"};
            magazines[]={"Laserbatteries"};
            selectionFireAnim="";
            minTurn=-85;      // further round the ball looks into its own canopy frame
            maxTurn=85;
            minElev=-8;       // lower and the nose is in the way
            maxElev=60;
        };
    };
    class Components: Components
    {
        class SensorsManagerComponent
        {
            class Components
            {
                class IRSensorComponent: STB73_VT37X_SensorIR      // search ball: wide, forward
                {
                        class AirTarget
                        {
                            minRange=500; maxRange=6000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1;
                        };
                        class GroundTarget
                        {
                            minRange=500; maxRange=3000; objectDistanceLimitCoef=1; viewDistanceLimitCoef=1;
                        };
                    angleRangeHorizontal=120; angleRangeVertical=90; maxTrackableSpeed=700;
                };
                class VisualSensorComponent: STB73_VT37X_SensorVisual
                {
                        class AirTarget
                        {
                            minRange=500; maxRange=4000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=1;
                        };
                        class GroundTarget
                        {
                            minRange=500; maxRange=3000; objectDistanceLimitCoef=1; viewDistanceLimitCoef=1;
                        };
                    angleRangeHorizontal=26; angleRangeVertical=26; maxTrackableSpeed=300; animDirection="Cannon_rot";
                };
                class ActiveRadarSensorComponent: STB73_VT37X_SensorActiveRadar      // the big nose: reach of the vanilla Black Wasp, a wider cone
                {
                        class AirTarget
                        {
                            minRange=15000; maxRange=15000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1;
                        };
                        class GroundTarget
                        {
                            minRange=8000; maxRange=8000; objectDistanceLimitCoef=-1; viewDistanceLimitCoef=-1;
                        };
                    typeRecognitionDistance=8000; angleRangeHorizontal=70; angleRangeVertical=60; groundNoiseDistanceCoef=0.2;
                };
                class PassiveRadarSensorComponent: STB73_VT37X_SensorPassiveRadar {};
                class LaserSensorComponent: STB73_VT37X_SensorLaser {};
                class NVSensorComponent: STB73_VT37X_SensorNV {};
            };
        };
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
            "z\73STB\addons\vehicles\data\VT37X\vt37x_cap.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_cap_damage.rvmat",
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
        class Cannon_revolving_source { source="revolving"; weapon="STB73_VT37X_Gun20"; };
        class Cannon_muzzleflash_source { source="reload"; weapon="STB73_VT37X_Gun20"; };
        class LRM_revolving_source { source="revolving"; weapon="STB73_VT37X_LRM"; };
    };
