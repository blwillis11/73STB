class CfgFunctions
{
    class STB73_tcpHud
    {
        tag = "STB73_tcpHud";
        class Functions
        {
            file = "\z\73STB\addons\compats\tcp_hud\functions";
            class getVisrDisplay { description = "TCP HUD - the VISR display, or displayNull while the VISR is off"; };
            class getTeamColor { description = "TCP HUD - ACE nametag colour of a unit's fire team"; };
            class getRoleIcon { description = "TCP HUD - base game map symbol for a unit's role, picked like DUI does"; };
            class getMemberInfo { description = "TCP HUD - ACE status, colour and distance of one squad member"; };
            class createRows { description = "TCP HUD - build the squad list on the VISR"; };
            class updateSquadList { description = "TCP HUD - refresh the squad list"; };
            class updateHealthbar { description = "TCP HUD - keep the VISR health bar in step with ACE pain"; };
            class updateTracker { description = "TCP HUD - keep the friendlies layer lined up with the motion tracker"; };
            class drawFriendlies { description = "TCP HUD - draw friendlies on the motion tracker"; };
            class setDuiHidden { description = "TCP HUD - hide or restore DUI Squad Radar"; };
            class update { description = "TCP HUD - runs the parts above while the VISR is on"; };
        };
    };
};
