class CfgFunctions
{
    class STB73_tcpHud
    {
        tag = "STB73_tcpHud";
        class Functions
        {
            file = "\z\73STB\addons\compats\tcp_hud\functions";
            class hasVisr { description = "TCP HUD - does the unit wear a VISR helmet or mask"; };
            class getMemberInfo { description = "TCP HUD - ACE status, colour and distance of one squad member"; };
            class createRows { description = "TCP HUD - build the squad panel controls"; };
            class update { description = "TCP HUD - refresh the squad panel"; };
        };
    };
};
