    // VT-37X EW: the two-seater with four jammer pods in place of the anti-tank missiles and bombs. Everything not named here comes from it. Written by ew_cfg.py.
    model="\z\73STB\addons\vehicles\data\VT37X\EW\VT37X_EW.p3d";
    memoryPointLMissile="Rocket_1_pos";      // the EMP rockets count as missiles and leave from the rocket pods; STB73_fnc_VT37XStore places the air-to-air missiles
    memoryPointRMissile="Rocket_2_pos";
    weapons[]={"CMFlareLauncher","missiles_ASRAAM","rockets_Skyfire"};      // rockets become EMP rockets when Fire Support Plus is loaded, see compats
    magazines[]={"168Rnd_CMFlare_Chaff_Magazine","4Rnd_AAA_missiles","38Rnd_80mm_rockets"};
    hiddenSelections[]={"camo_hull","camo_wings","camo_mechanical","camo_weapons","camo_cockpit","camo_gps","camo_ew","camo_aero","camo_hull2","camo_hull3","camo_wings2","camo_shell"};
    hiddenSelectionsTextures[]=
    {
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_hull_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_wings_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_mechanical_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_weapons_co.paa",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_cockpit_co.paa",
        "#(argb,8,8,3)color(0.01,0.04,0.05,1,CO)",
        "\z\73STB\addons\vehicles\data\VT37X\tex\vt37x_ew_co.paa",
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
            weapons[]={"gatling_30mm_VTOL_02","Laserdesignator_mounted"};
            magazines[]={"250Rnd_30mm_HE_shells_Tracer_Red","250Rnd_30mm_APDS_shells_Tracer_Red","Laserbatteries"};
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
            "z\73STB\addons\vehicles\data\VT37X\vt37x_ew.rvmat",
            "z\73STB\addons\vehicles\data\VT37X\vt37x_ew_damage.rvmat",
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
        class Ram_spin_source { source="user"; initPhase=0; animPeriod=0.12; };
    };
    class EventHandlers: EventHandlers
    {
        class STB73_VT37X_Jammer
        {
            init="[_this select 0] spawn STB73_fnc_VT37XJammer;";
        };
    };
    class UserActions: UserActions
    {
        class STB73_VT37X_JammerOn
        {
            displayName="<t color='#4FD0E8'>Jammer on"; displayNameDefault="<t color='#4FD0E8'>Jammer on"; position=""; radius=100000; onlyForPlayer=1; showWindow=0; priority=10; shortcut="";
            condition="alive this && {player in [currentPilot this, gunner this]} && {!(this getVariable ['STB73_Jammer', false])} && {isEngineOn this}";
            statement="[this] call STB73_fnc_VT37XJammerToggle";
        };
        class STB73_VT37X_JammerOff
        {
            displayName="<t color='#4FD0E8'>Jammer off"; displayNameDefault="<t color='#4FD0E8'>Jammer off"; position=""; radius=100000; onlyForPlayer=1; showWindow=0; priority=10; shortcut="";
            condition="alive this && {player in [currentPilot this, gunner this]} && {(this getVariable ['STB73_Jammer', false])} && {isEngineOn this}";
            statement="[this] call STB73_fnc_VT37XJammerToggle";
        };
    };
