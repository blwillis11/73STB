class Extended_PostInit_EventHandlers
{
    class STB73_Mortar60
    {
        clientInit = "call STB73_fnc_initAnimations";
    };
    class STB73_M23
    {
        init = "call STB73_M23_fnc_initClient";
    };
};
class Extended_InitPost_EventHandlers
{
    class CAManBase
    {
        class STB73_Mortar60
        {
            clientInit = "(_this select 0) addEventHandler ['GestureChanged', { _this call STB73_fnc_gestureChanged }]";
        };
    };
};
class Extended_Init_EventHandlers
{
    class STB73_M22_Hooligan
    {
        class STB73_Mortar60
        {
            init = "_this call STB73_fnc_initMortar";
        };
    };
    class STB73_M23_Gurrier
    {
        class STB73_M23
        {
            init = "_this call STB73_M23_fnc_initMortar";
        };
    };
};
