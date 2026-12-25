class Extended_PreInit_EventHandlers
{
    class STB73_compats_tcp_hud
    {
        init = "call compile preprocessFileLineNumbers '\z\73STB\addons\compats\tcp_hud\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers
{
    class STB73_compats_tcp_hud
    {
        clientInit = "call compile preprocessFileLineNumbers '\z\73STB\addons\compats\tcp_hud\XEH_postInitClient.sqf'";
    };
};
