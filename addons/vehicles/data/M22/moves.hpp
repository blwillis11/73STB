// Soldier moves for setting up, loading and packing. The .rtm files must not be binarized, see addon.toml
#define M22_MOVE_SHARED \
    looped = 0; \
    minPlayTime = 0; \
    interpolationSpeed = 4; \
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
    InterpolateTo[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPknlMstpSrasWlnrDnon", 0.1, "Unconscious", 0.02 };

class STB73_M22_setup_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_setup.rtm";
    speed = -5;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M22_setup_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_setup.rtm";
    speed = -5;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M22_setup_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_setup.rtm";
    speed = -5;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M22_pack_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_pack.rtm";
    speed = -4.6;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M22_pack_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_pack.rtm";
    speed = -4.6;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M22_pack_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_pack.rtm";
    speed = -4.6;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M22_load_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_load.rtm";
    speed = -4;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M22_load_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_load.rtm";
    speed = -4;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M22_load_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_load.rtm";
    speed = -4;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M22_unload_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_unload.rtm";
    speed = -3;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M22_unload_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_unload.rtm";
    speed = -3;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M22_unload_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M22_MOVE_SHARED
    actions = "HealSelfActionBase";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_unload.rtm";
    speed = -3;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M22_shoulder_Wrfl: AinvPknlMstpSlayWrflDnon_medicOther {
    M22_MOVE_SHARED
    actions = "NoActions";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_shoulder.rtm";
    speed = -3;
    InterpolateFrom[] = { "AmovPknlMstpSrasWrflDnon", 0.02, "AmovPercMstpSrasWrflDnon", 0.02, "AmovPercMstpSlowWrflDnon", 0.02 };
};
class STB73_M22_shoulder_Wpst: AinvPknlMstpSlayWpstDnon_medicOther {
    M22_MOVE_SHARED
    actions = "NoActions";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_shoulder.rtm";
    speed = -3;
    InterpolateFrom[] = { "AmovPknlMstpSrasWpstDnon", 0.02, "AmovPercMstpSrasWpstDnon", 0.02, "AmovPercMstpSlowWpstDnon", 0.02 };
};
class STB73_M22_shoulder_Wnon: AinvPknlMstpSlayWnonDnon_medicOther {
    M22_MOVE_SHARED
    actions = "NoActions";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_shoulder.rtm";
    speed = -3;
    InterpolateFrom[] = { "AmovPknlMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02, "AmovPercMstpSnonWnonDnon", 0.02 };
};
class STB73_M22_packed_Wlnr: AinvPknlMstpSlayWlnrDnon_medicOther {
    M22_MOVE_SHARED
    actions = "NoActions";
    file = "\z\73STB\addons\vehicles\data\M22\anim\m22_packed.rtm";
    speed = -3;
    InterpolateFrom[] = { "AmovPknlMstpSrasWlnrDnon", 0.02, "AmovPercMstpSrasWlnrDnon", 0.02, "AmovPknlMstpSrasWlnrDnon", 0.02 };
};
