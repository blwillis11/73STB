#include "script_component.hpp"

// Gives the VT-37X EW the guided EMP rockets of Fire Support Plus. Skipped when that mod is not loaded; the aircraft then keeps its normal rockets.
class CfgPatches
{
    class SUBADDON
    {
        addonRootClass = QUOTE(ADDON);

        name = QUOTE(SUBCOMPONENT_NAME);
        units[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            QUOTE(ADDON),
            QUOTE(STB73_Vehicles),
            QUOTE(WNZ_EMP_DAGR)
        };
        skipWhenMissingDependencies = 1;
    };
};

class CfgVehicles
{
    class STB73_VT37X;
    class STB73_VT37X_EW: STB73_VT37X
    {
        weapons[] = {"CMFlareLauncher", "missiles_ASRAAM", "WNZ_EMP_DAGR"};
        magazines[] = {"168Rnd_CMFlare_Chaff_Magazine", "4Rnd_AAA_missiles", "WNZ_EMPDAGRx19_Mag", "WNZ_EMPDAGRx19_Mag"};
    };
};
