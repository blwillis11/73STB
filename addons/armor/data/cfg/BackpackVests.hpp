// Puts our vests on the lists TCP's backpacks check, so a backpack moves its chest pouches off the chest plate with our
// vests on, as it does with TCP's own. TCP's other backpacks ask only for a vest based on TCP_V_M43D_Light_Base, which
// all of ours are.
// NCO 1, 2 and 3 are written out in full in VehBackpacks.hpp and use the same three macros there.
// A new STB73_M43D_ type needs an entry here: no lower plate or level 1 under M43D1, level 2 and up under M43D.

// M43/A, the Aviator vest
#define STB73_BAG_VESTS_M43A \
    STB73_M43D_BaseSec_Base = 1;

// TCP compares these with the vest's direct parent only, so every variant is listed
#define STB73_BAG_VESTS_M43D1 \
    STB73_M43D_Light_Base = 1; \
    STB73_M43D_Light_1_Base = 1; \
    STB73_M43D_Light_1_1_Base = 1; \
    STB73_M43D_Light_1_2_Base = 1; \
    STB73_M43D_Pads_1_Base = 1; \
    STB73_M43D_Pads_1_1_Base = 1; \
    STB73_M43D_Pads_1_2_Base = 1; \
    STB73_M43D_ODST_1_Base = 1; \
    STB73_M43D_ODST_1_1_Base = 1; \
    STB73_M43D_ODST_1_2_Base = 1; \
    STB73_M43D_BREACHER_1_Base = 1; \
    STB73_M43D_BREACHER_1_1_Base = 1; \
    STB73_M43D_BREACHER_1_2_Base = 1; \
    STB73_M43D_SHARPSHOOTER_1_Base = 1; \
    STB73_M43D_SHARPSHOOTER_1_1_Base = 1; \
    STB73_M43D_SHARPSHOOTER_1_2_Base = 1;

// These match everything built on them, and levels 3 and 4 are built on level 2
#define STB73_BAG_VESTS_M43D \
    STB73_M43D_Light_2_Base = 1; \
    STB73_M43D_Pads_2_Base = 1; \
    STB73_M43D_ODST_2_Base = 1; \
    STB73_M43D_BREACHER_2_Base = 1; \
    STB73_M43D_SHARPSHOOTER_2_Base = 1;

class Bag_Base;

#define STB73_BAG_VESTS(BAG) \
class TCP_B_##BAG##_Base: Bag_Base { \
    class TCP_equipmentTypes { \
        class Vest { \
            class M43A { class compatibleItems { STB73_BAG_VESTS_M43A }; }; \
            class M43D1 { class compatibleItems { STB73_BAG_VESTS_M43D1 }; }; \
            class M43D { class compatibleItems { STB73_BAG_VESTS_M43D }; }; \
        }; \
    }; \
};

STB73_BAG_VESTS(Ammo_Bearer_1)
STB73_BAG_VESTS(Assaulter_1)
STB73_BAG_VESTS(Assaulter_2)
STB73_BAG_VESTS(Autorifleman_2)
STB73_BAG_VESTS(Breacher_1)
STB73_BAG_VESTS(Engineer_1)
STB73_BAG_VESTS(Grenadier_1)
STB73_BAG_VESTS(Marksman_1)
STB73_BAG_VESTS(Marksman_3)
STB73_BAG_VESTS(Medic_1)
STB73_BAG_VESTS(Medic_2)
STB73_BAG_VESTS(Rifleman_2)
STB73_BAG_VESTS(Rifleman_3)
STB73_BAG_VESTS(Rifleman_4)
STB73_BAG_VESTS(Sapper_1)
STB73_BAG_VESTS(Sniper_2)
