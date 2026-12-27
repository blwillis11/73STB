// Written by arma_veh.py: the parts that leave the aircraft on ejection.
class Plane_Canopy_Base_F;
class STB73_VT37X_Canopy: Plane_Canopy_Base_F
{
    author="73rd STB"; scope=1; displayName="FV-37 Jackdaw canopy"; model="\z\73STB\addons\vehicles\data\VT37X\EJECT\VT37X_canopy.p3d";
};
class STB73_VT37X_CAS_Canopy: STB73_VT37X_Canopy
{
    displayName="FV-37A Jackdaw canopy"; model="\z\73STB\addons\vehicles\data\VT37X\EJECT\VT37X_CAS_canopy.p3d";
};
class Ejection_Seat_Base_F;
class STB73_VT37X_EjectionSeat: Ejection_Seat_Base_F
{
    author="73rd STB"; scope=1; side=1; displayName="FV-37 Jackdaw ejection seat"; model="\z\73STB\addons\vehicles\data\VT37X\EJECT\VT37X_seat.p3d";
    cargoAction[]={"STB73_VT37X_Eject"};
    class UserActions
    {
        class STB73_VT37X_Chute
        {
            displayName="Leave seat, open parachute"; position=""; radius=100; onlyForPlayer=1; showWindow=1; hideOnUse=1; priority=5; shortcut="Eject";
            condition="player in this && {isNull attachedTo this}"; statement="this setVariable ['STB73_Release',true]";
        };
    };
};
