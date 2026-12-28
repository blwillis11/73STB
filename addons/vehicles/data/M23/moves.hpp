// Soldier moves for setting up, loading and packing. The .rtm files must not be binarized, see addon.toml
#define M23_MOVE_SHARED \
    actions = "HealSelfActionBase"; \
    looped = 0; \
    minPlayTime = 0; \
    interpolationSpeed = 4; \
    headBobMode = 4; \
    headBobStrength = -0.8; \
    interpolationRestart = 1; \
    relSpeedMin = 1; \
    relSpeedMax = 1; \
    disableWeapons = 1; \
    canReload = 0; \
    showHandGun = 0; \
    weaponsIK = 0; \
    leftHandIKBeg = 0; \
    leftHandIKEnd = 0; \
    leftHandIKCurve[] = {0}; \
    rightHandIKBeg = 0; \
    rightHandIKEnd = 0; \
    rightHandIKCurve[] = {0}; \
    soundOverride = ""; \
    soundEnabled = 0; \
    variantsAI[] = {}; \
    variantsPlayer[] = {}; \
    ConnectTo[] = {}; \
    ConnectFrom[] = {}; \
    InterpolateTo[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPknlMstpSnonWnonDnon", 0.02, "Unconscious", 0.02 };

class STB73_M23_setup_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_setup.rtm";
    speed = -5;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M23_setup_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_setup.rtm";
    speed = -5;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M23_setup_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_setup.rtm";
    speed = -5;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M23_pack_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_pack.rtm";
    speed = -4.6;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M23_pack_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_pack.rtm";
    speed = -4.6;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M23_pack_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_pack.rtm";
    speed = -4.6;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M23_load_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_load.rtm";
    speed = -4.2;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M23_load_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_load.rtm";
    speed = -4.2;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M23_load_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_load.rtm";
    speed = -4.2;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M23_unload_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_unload.rtm";
    speed = -3.4;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M23_unload_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_unload.rtm";
    speed = -3.4;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M23_unload_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M23_MOVE_SHARED
    file = "\z\73STB\addons\vehicles\data\M23\anim\m23_unload.rtm";
    speed = -3.4;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
