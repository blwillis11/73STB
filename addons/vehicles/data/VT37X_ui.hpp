// VT-37X gunner sight: small open cross, range below, turns green when the sight is locked on a spot
class RscText;
class RscControlsGroupNoScrollbars;
class RscMapControl;
class STB73_VT37X_GPS
{
    idd=-1; movingEnable=0; enableSimulation=1;
    class controlsBackground
    {
        class Map: RscMapControl
        {
            idc=101; x=0; y=0; w=1; h=1; scaleMin=0.001; scaleMax=2; scaleDefault=0.2; maxSatelliteAlpha=0; colorBackground[]={0.24,0.30,0.29,1}; colorOutside[]={0.02,0.04,0.05,1}; colorSea[]={0.08,0.36,0.56,1}; colorForest[]={0.18,0.52,0.28,0.7}; colorForestBorder[]={0,0,0,0}; colorRocks[]={0.3,0.3,0.26,0.25}; colorRocksBorder[]={0,0,0,0}; colorCountlines[]={0.45,0.58,0.55,0.55}; colorMainCountlines[]={0.58,0.72,0.69,0.75}; colorCountlinesWater[]={0.1,0.32,0.45,0.3}; colorMainCountlinesWater[]={0.1,0.36,0.5,0.4}; colorRoads[]={0.9,0.95,0.93,1}; colorRoadsFill[]={0.7,0.75,0.73,1}; colorMainRoads[]={1,0.8,0.4,1}; colorMainRoadsFill[]={0.95,0.7,0.3,1}; colorTracks[]={0.85,0.8,0.65,0.9}; colorTracksFill[]={0.75,0.7,0.55,0.9}; colorTrails[]={0.65,0.62,0.52,0.7}; colorTrailsFill[]={0.3,0.28,0.22,0.5}; colorNames[]={0.8,0.92,0.95,1}; colorText[]={0.8,0.92,0.95,1}; alphaFadeStartScale=2; alphaFadeEndScale=2; showCountourInterval=0; sizeExGrid=0.03; sizeExNames=0.05; colorGrid[]={0,0,0,0}; colorGridMap[]={0,0,0,0};
        };
    };
};
class RscInGameUI
{
    class RscUnitInfo
    {
        class CA_Zeroing;
    };
    class STB73_RscOptics_VT37X_gunner: RscUnitInfo
    {
        idd=300;
        controls[]={"CA_Zeroing","CA_IGUI_elements_group"};
        class CA_Zeroing: CA_Zeroing {};
        class CA_IGUI_elements_group: RscControlsGroupNoScrollbars
        {
            idc=170;
            x="SafezoneX + (SafezoneW - SafezoneH) / 2"; y="SafezoneY"; w="SafezoneH"; h="SafezoneH";
            class controls
            {
                class L73141: RscText { idc=73141; style=0; text=""; shadow=0; colorBackground[]={1,1,1,0.8}; x="0.47150*SafezoneH"; y="0.49890*SafezoneH"; w="0.01650*SafezoneH"; h="0.00220*SafezoneH"; };
                class L73142: RscText { idc=73142; style=0; text=""; shadow=0; colorBackground[]={1,1,1,0.8}; x="0.51200*SafezoneH"; y="0.49890*SafezoneH"; w="0.01650*SafezoneH"; h="0.00220*SafezoneH"; };
                class L73143: RscText { idc=73143; style=0; text=""; shadow=0; colorBackground[]={1,1,1,0.8}; x="0.49917*SafezoneH"; y="0.46200*SafezoneH"; w="0.00165*SafezoneH"; h="0.02200*SafezoneH"; };
                class L73144: RscText { idc=73144; style=0; text=""; shadow=0; colorBackground[]={1,1,1,0.8}; x="0.49917*SafezoneH"; y="0.51600*SafezoneH"; w="0.00165*SafezoneH"; h="0.02200*SafezoneH"; };
                class L73145: RscText { idc=73145; style=0; text=""; shadow=0; colorBackground[]={1,1,1,0.8}; x="0.49865*SafezoneH"; y="0.49820*SafezoneH"; w="0.00270*SafezoneH"; h="0.00360*SafezoneH"; };
                class CA_Distance: RscText { idc=198; style=2; text=""; shadow=1; sizeEx="0.026*SafezoneH"; font="RobotoCondensed"; colorText[]={1,1,1,0.8}; x="0.4000*SafezoneH"; y="0.5550*SafezoneH"; w="0.2000*SafezoneH"; h="0.0325*SafezoneH"; };
                class LockText: RscText { idc=73137; style=2; text=""; shadow=1; sizeEx="0.024*SafezoneH"; font="RobotoCondensed"; colorText[]={0.35,1,0.5,0.95}; x="0.4000*SafezoneH"; y="0.4250*SafezoneH"; w="0.2000*SafezoneH"; h="0.0300*SafezoneH"; };
                class CA_VisionMode: RscText { idc=179; style=0; text=""; shadow=1; sizeEx="0.024*SafezoneH"; font="RobotoCondensed"; colorText[]={1,1,1,0.8}; x="0.0200*SafezoneH"; y="0.9300*SafezoneH"; w="0.1200*SafezoneH"; h="0.0300*SafezoneH"; };
                class CA_FlirMode: RscText { idc=153; style=0; text=""; shadow=1; sizeEx="0.024*SafezoneH"; font="RobotoCondensed"; colorText[]={1,1,1,0.8}; x="0.1200*SafezoneH"; y="0.9300*SafezoneH"; w="0.1200*SafezoneH"; h="0.0300*SafezoneH"; };
                class CA_OpticsZoom: RscText { idc=180; style=1; text=""; shadow=1; sizeEx="0.024*SafezoneH"; font="RobotoCondensed"; colorText[]={1,1,1,0.8}; x="0.6200*SafezoneH"; y="0.9300*SafezoneH"; w="0.1200*SafezoneH"; h="0.0300*SafezoneH"; };
            };
        };
    };
};
