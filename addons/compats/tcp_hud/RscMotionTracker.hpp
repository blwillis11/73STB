// TCP's motion tracker, toned down to the faint lines of the helmet frame around it.
// The player's own HUD colour still applies, only weaker.
class RscTCPVisrMotionTracker: RscControlsGroupNoScrollbars
{
    class controls
    {
        class radarBackground: RscPictureKeepAspect
        {
            colorText[] = {"(profilenamespace getvariable ['IGUI_TEXT_RGB_R',0])","(profilenamespace getvariable ['IGUI_TEXT_RGB_G',1])","(profilenamespace getvariable ['IGUI_TEXT_RGB_B',1])","(profilenamespace getvariable ['IGUI_TEXT_RGB_A',0.8]) * 0.65"};
        };
        class radarFOV: radarBackground
        {
            colorText[] = {"(profilenamespace getvariable ['IGUI_TEXT_RGB_R',0])","(profilenamespace getvariable ['IGUI_TEXT_RGB_G',1])","(profilenamespace getvariable ['IGUI_TEXT_RGB_B',1])","(profilenamespace getvariable ['IGUI_TEXT_RGB_A',0.8]) * 0.45"};
        };
        class radarDistance: RscText
        {
            colorText[] = {"(profilenamespace getvariable ['IGUI_TEXT_RGB_R',0])","(profilenamespace getvariable ['IGUI_TEXT_RGB_G',1])","(profilenamespace getvariable ['IGUI_TEXT_RGB_B',1])","(profilenamespace getvariable ['IGUI_TEXT_RGB_A',0.8]) * 0.7"};
        };
        // Same fix as STB73_tcpHud_RscTracker: no pale square over half the tracker
        class mapEmpty: RscMapControlEmpty
        {
            colorBackground[] = {0,0,0,0};
            maxSatelliteAlpha = 0;
        };
    };
};
