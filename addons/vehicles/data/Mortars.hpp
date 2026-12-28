// 60 mm mortars: M22 Hooligan (five-round drum) and M23 Gurrier (single shot)
class LandVehicle;
class StaticWeapon: LandVehicle
{
    class Turrets
    {
        class MainTurret;
    };
};
class StaticMortar: StaticWeapon
{
    class Turrets: Turrets
    {
        class MainTurret: MainTurret {};
    };
};
class Mortar_01_base_F: StaticMortar
{
    class Turrets: Turrets
    {
        class MainTurret: MainTurret {};
    };
    class ace_csw;
};
class Box_NATO_AmmoOrd_F;
#include "M22\vehicles.hpp"
#include "M23\vehicles.hpp"
