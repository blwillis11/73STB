class RscText;

// Created per row by STB73_tcpHud_fnc_createRows
class STB73_tcpHud_RscText: RscText
{
    style = 0; // left
    font = "RobotoCondensed";
    shadow = 1;
    colorBackground[] = {0,0,0,0};
};
class STB73_tcpHud_RscTextRight: STB73_tcpHud_RscText
{
    style = 1; // right
};

class RscTitles
{
    class STB73_tcpHud_SquadPanel
    {
        idd = -1;
        movingEnable = 0;
        enableSimulation = 1;
        fadeIn = 0;
        fadeOut = 0;
        duration = 1000000000;
        onLoad = "uiNamespace setVariable ['STB73_tcpHud_display', _this select 0];";
        onUnload = "uiNamespace setVariable ['STB73_tcpHud_display', displayNull];";
        class controls {};
    };
};
