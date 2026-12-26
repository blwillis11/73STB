// Written by arma_veh.py: two-round rack of the current GBU-12 (included inside class CfgWeapons).
class Bomb_04_Plane_CAS_01_F;
class STB73_VT37X_Bombs: Bomb_04_Plane_CAS_01_F
{
    author="73rd STB";
    magazines[]={"STB73_VT37X_2Rnd_Bombs"};
};
// VT-37X CAP: fixed 20 mm gun and long-range radar missiles, both built on the vanilla jet weapons.
class weapon_Fighter_Gun20mm_AA;
class STB73_VT37X_Gun20: weapon_Fighter_Gun20mm_AA
{
    author="73rd STB";
    magazines[]={"STB73_VT37X_600Rnd_20mm"};
    class GunParticles
    {
        class Effect
        {
            effectName="MachineGun1"; positionName="Gatling_barrels_end"; directionName="Gatling_barrels_start";
        };
    };
};
class MissileLauncher;
class weapon_AMRAAMLauncher: MissileLauncher
{
    class LoalDistance;
};
class STB73_VT37X_LRM: weapon_AMRAAMLauncher
{
    author="73rd STB";
    displayName="LRM-7";
    magazines[]={"STB73_VT37X_6Rnd_LRM"};
    class LoalDistance: LoalDistance
    {
        displayName="LRM-7";
    };
};
