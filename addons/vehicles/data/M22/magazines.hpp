class STB73_5Rnd_60mm_HE: 8Rnd_82mm_Mo_shells {
    author = AUTHOR;
    scope = 2;
    scopeCurator = 2;
    ace_arsenal_hide = -1;
    type = "2*256";
    count = 5;
    initSpeed = 76; // what the shoulder sight is made for
    mass = 160;
    model = "\z\73STB\addons\vehicles\data\M22\stb73_mortar60_drum.p3d";
    ACE_isBelt = 0;
    ammo = "STB73_Sh_60mm_HE_Shoulder";
    picture = "\z\ace\addons\mk6mortar\UI\w_l16_ammo_he_ca.paa";
    displayName = "[73] 60mm Drum (HE)";
    displayNameShort = "HE";
    descriptionShort = "Type: High explosive<br/>Caliber: 60 mm<br/>Rounds: 5<br/>Used in: M22 Hooligan<br/>Unload a part-used drum before loading another";
};
class STB73_5Rnd_60mm_Smoke: 8Rnd_82mm_Mo_Smoke_white {
    author = AUTHOR;
    scope = 2;
    scopeCurator = 2;
    ace_arsenal_hide = -1;
    type = "2*256";
    count = 5;
    initSpeed = 76; // what the shoulder sight is made for
    mass = 160;
    model = "\z\73STB\addons\vehicles\data\M22\stb73_mortar60_drum.p3d";
    ACE_isBelt = 0;
    ammo = "STB73_Sh_60mm_Smoke_Shoulder";
    displayName = "[73] 60mm Drum (Smoke)";
    displayNameShort = "Smoke";
    picture = "\z\ace\addons\mk6mortar\UI\w_l16_ammo_smk_white_ca.paa";
    descriptionShort = "Type: Smoke, white<br/>Caliber: 60 mm<br/>Rounds: 5<br/>Used in: M22 Hooligan<br/>Unload a part-used drum before loading another";
};
class STB73_5Rnd_60mm_Illum: 8Rnd_82mm_Mo_Flare_white_illumination {
    author = AUTHOR;
    scope = 2;
    scopeCurator = 2;
    ace_arsenal_hide = -1;
    type = "2*256";
    count = 5;
    initSpeed = 76; // what the shoulder sight is made for
    mass = 160;
    model = "\z\73STB\addons\vehicles\data\M22\stb73_mortar60_drum.p3d";
    ACE_isBelt = 0;
    ammo = "STB73_Sh_60mm_Illum_Shoulder";
    displayName = "[73] 60mm Drum (Illum)";
    displayNameShort = "Illum";
    picture = "\z\ace\addons\mk6mortar\UI\w_l16_ammo_illum_ca.paa";
    descriptionShort = "Type: Illumination<br/>Caliber: 60 mm<br/>Rounds: 5<br/>Used in: M22 Hooligan<br/>Unload a part-used drum before loading another";
};
class STB73_5Rnd_60mm_HE_Mounted: STB73_5Rnd_60mm_HE {
    scope = 1;
    scopeCurator = 0;
    ace_arsenal_hide = 1;
    initSpeed = 170;
    ammo = "STB73_Sh_60mm_HE";
};
class STB73_5Rnd_60mm_Smoke_Mounted: STB73_5Rnd_60mm_Smoke {
    scope = 1;
    scopeCurator = 0;
    ace_arsenal_hide = 1;
    initSpeed = 170;
    ammo = "Smoke_82mm_AMOS_White";
};
class STB73_5Rnd_60mm_Illum_Mounted: STB73_5Rnd_60mm_Illum {
    scope = 1;
    scopeCurator = 0;
    ace_arsenal_hide = 1;
    initSpeed = 170;
    ammo = "Flare_82mm_AMOS_White_Illumination";
};
