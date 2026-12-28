class STB73_Sh_60mm_HE: Sh_82mm_AMOS {
    hit = 125;
    indirectHit = 36;
    indirectHitRange = 14;
    soundHit1[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_explosion.ogg", 2.5118864, 1, 1500};
    multiSoundHit[] = {"soundHit1", 1};
    soundFakeFall0[] = {"\z\73STB\addons\vehicles\data\M22\sounds\m22_incoming.ogg", 2, 1, 400};
    soundFakeFall[] = {"soundFakeFall0", 1};
};
class STB73_Sh_60mm_HE_Fly: STB73_Sh_60mm_HE {
    artilleryLock = 0;
};
class Smoke_82mm_AMOS_White;
class STB73_Sh_60mm_Smoke_Fly: Smoke_82mm_AMOS_White {
    artilleryLock = 0;
};
class Flare_82mm_AMOS_White_Illumination;
class STB73_Sh_60mm_Illum_Fly: Flare_82mm_AMOS_White_Illumination {
    artilleryLock = 0;
};
class R_PG32V_F;
class STB73_Sh_60mm_HE_Shoulder: R_PG32V_F {
    submunitionAmmo = "STB73_Sh_60mm_HE_Fly";
    triggerTime = 0.02;
    triggerOnImpact = 0;
    deleteParentWhenTriggered = 1;
    submunitionDirectionType = "SubmunitionModelDirection";
    submunitionInitSpeed = 0;
    submunitionParentSpeedCoef = 1;
    submunitionInitialOffset[] = {0, 0, 0};
    thrust = 0;
    thrustTime = 0;
    airFriction = 0;
    sideAirFriction = 0;
    fuseDistance = 0;
    muzzleEffect = "";
    soundFly[] = {"", 1, 1};
    aiAmmoUsageFlags = "64 + 128";
    allowAgainstInfantry = 1;
};
class STB73_Sh_60mm_Smoke_Shoulder: STB73_Sh_60mm_HE_Shoulder {
    submunitionAmmo = "STB73_Sh_60mm_Smoke_Fly";
};
class STB73_Sh_60mm_Illum_Shoulder: STB73_Sh_60mm_HE_Shoulder {
    submunitionAmmo = "STB73_Sh_60mm_Illum_Fly";
};
