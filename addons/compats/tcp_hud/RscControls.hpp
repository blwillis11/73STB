class RscText;
class RscPictureKeepAspect;
class RscMapControlEmpty;
class RscPicture;
class RscControlsGroupNoScrollbars;

// Created per row on the TCP VISR display by STB73_tcpHud_fnc_createRows.
// The font matches TCP's own VISR text. The shadow keeps team colours readable against the sky.
class STB73_tcpHud_RscText: RscText
{
    style = 0; // left
    font = "NormativeProRegular";
    shadow = 1;
    colorBackground[] = {0,0,0,0};
};
class STB73_tcpHud_RscIcon: RscPictureKeepAspect
{
    shadow = 1;
};
// Holds the role symbols on the motion tracker
class STB73_tcpHud_RscSymbolGroup: RscControlsGroupNoScrollbars
{
    class Controls {};
};
class STB73_tcpHud_RscSymbol: RscPicture
{
    shadow = 0;
};
// Clear layer over TCP's motion tracker map, with the same settings.
// The place and size have to be set here: Arma centres a map wrongly if they are changed after it is created.
class STB73_tcpHud_RscTracker: RscMapControlEmpty
{
    text = "";
    colorOutside[] = {0,0,0,0};
    showCountourInterval = 0;
    showMarkers = 0;
    drawObjects = 0;
    // The base control paints the terrain white and shows the satellite picture, a pale square over half the tracker
    colorBackground[] = {0,0,0,0};
    maxSatelliteAlpha = 0;
    x = "safeZoneX + (safeZoneW min (safeZoneH * sqrt (16 / 9))) / 48";
    y = "safeZoneY + safeZoneH - (safeZoneH min (safeZoneW / sqrt (16 / 9))) * (2 / 9 + 1 / 27)";
    w = "(safeZoneW min (safeZoneH * sqrt (16 / 9))) / 8";
    h = "(safeZoneH min (safeZoneW / sqrt (16 / 9))) * 2 / 9";
};
