class CfgWeapons
{
    class CBA_MiscItem;
	class CBA_MiscItem_ItemInfo;
	class STB73_OQ40_Minibee_Drone_Item: CBA_MiscItem
	{
		author= AUTHOR;
		scope=2;
		displayName="[73] OQ-40 'Minibee'";
		descriptionShort="";
		model="\A3\Drones_F\Air_F_Gamma\UAV_01\UAV_01_F.p3d";
		picture="\OPTRE_Vehicles_Air_Drone\OQ40_Minibee\data\OQ-40_Icon.paa";
		class ItemInfo: CBA_MiscItem_ItemInfo
		{
			mass=25;
		};
	};
    #include "data\VT37X_weapon.hpp"

    class CannonCore;
    class mortar_82mm: CannonCore
    {
        class Single1;
        class Single2;
        class Single3;
        class Burst1;
        class Burst2;
        class Burst3;
    };
    class Launcher;
    class Launcher_Base_F: Launcher
    {
        class WeaponSlotsInfo;
    };
    #include "data\M22\weapons.hpp"
    #include "data\M23\weapons.hpp"
};
