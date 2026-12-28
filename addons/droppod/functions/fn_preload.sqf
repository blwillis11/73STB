/*
    Loads what a drop needs in the air and on the ground before the pods fall: the loose air brake, the loose door and the crater.
    The game loads a model when the first one appears, which can stop the picture for a moment. One hidden object of each stays, so
    that they stay loaded. Runs on every machine, only the first call does something.
*/
if (!isNil "STB73_DropPod_preloaded") exitWith {};
STB73_DropPod_preloaded = ["STB73_DropPod_Brake", "STB73_DropPod_Door", "CraterLong_small"] apply {
    private _object = _x createVehicleLocal [0, 0, 1000];
    _object enableSimulation false;
    _object hideObject true;
    _object
};
