/*
 * Draws squad members and units on the player's side on TCP's motion tracker,
 * whether or not they move. TCP only draws what moves or fires, so this covers
 * its blips, with the same position maths, icon and size, so they look like TCP's own.
 * With the role symbol setting on, people show their role, as in the squad list.
 *
 * Arguments: 0: Friendlies layer <CONTROL>
 * Return: None
 */
params ["_tracker"];

private _unit = player;
private _side = side group _unit;
private _range = (parseSimpleArray TCP_VISR_MOTIONTRACKER_RANGES)
    select (uiNamespace getVariable ["TCP_VISR_MOTIONTRACKER_RANGEINDEX", 0]);
private _viewDir = positionCameraToWorld [0, 0, 0] getDir positionCameraToWorld [0, 0, 10];

// This runs every frame, so only search for units twice a second
if (diag_tickTime > STB73_tcpHud_nearbyTime + 0.5) then {
    STB73_tcpHud_nearbyTime = diag_tickTime;
    private _squad = units _unit;
    STB73_tcpHud_nearby = [];
    {
        // The group keeps its side when a unit is unconscious
        private _person = if (_x isKindOf "CAManBase") then {_x} else {effectiveCommander _x};
        private _inSquad = _person in _squad;
        if (_person isNotEqualTo _unit && {_inSquad || {side group _person isEqualTo _side}}) then {
            private _color = +(if (_inSquad) then {
                [_person] call STB73_tcpHud_fnc_getTeamColor
            } else {
                TCP_VISR_MOTIONTRACKER_FRIEND_COLOR
            });
            _color set [3, 1];

            // People on foot show their role, vehicles their own icon
            private _icon = if (_x isEqualTo _person) then {
                [_person] call STB73_tcpHud_fnc_getRoleIcon
            } else {
                private _name = getText (configOf _x >> "icon"); // a path, or a name from CfgVehicleIcons
                if ("\" in _name) then {_name} else {getText (configFile >> "CfgVehicleIcons" >> _name)}
            };
            STB73_tcpHud_nearby pushBack [_x, _person, _color, _icon];
        };
    } forEach (_unit nearEntities [["Man", "Air", "Car", "Motorcycle", "Tank"], _range]);
};

private _group = _tracker getVariable ["STB73_tcpHud_symbolGroup", controlNull];
private _symbols = _group getVariable ["STB73_tcpHud_symbols", []];
private _used = 0;
ctrlPosition _group params ["_groupX", "_groupY"];
private _pixel = (safeZoneH min (safeZoneW / sqrt (16 / 9))) / 1080; // height of a pixel on a 1080p VISR

{
    _x params ["_entity", "_person", "_color", "_icon"];
    private _distance = _unit distance _entity;

    if (alive _person && {_distance <= _range} && {!isObjectHidden _entity}) then {
        private _onFoot = _entity isEqualTo _person;
        private _dir = (_unit getDir _entity) - _viewDir;
        private _position = [_distance * sin _dir, _distance * cos _dir, 0];
        private _angle = getDir _entity - _viewDir;

        if (TCP_VISR_MOTIONTRACKER_ICONS && {STB73_tcpHud_trackerRoles}) then {
            // Picture controls, as drawIcon leaves jagged edges at this size. New ones are made by updateTracker
            if (_used >= count _symbols) exitWith {};
            private _pictures = _symbols select _used;
            _used = _used + 1;

            private _size = 20 * sqrt (50 / _range) * _pixel;
            (_tracker ctrlMapWorldToScreen _position) params ["_screenX", "_screenY"];
            {
                // A dark outline, which also keeps TCP's own blip from showing through, and the symbol
                _x params ["_picture", "_scale"];
                private _height = _size * _scale;
                private _width = _height * 0.75; // square on screen
                _picture ctrlSetPosition [_screenX - _groupX - _width / 2, _screenY - _groupY - _height / 2, _width, _height];
                _picture ctrlSetAngle [_angle, 0.5, 0.5, false];
                _picture ctrlCommit 0;
                _picture ctrlShow true;
            } forEach _pictures;

            // Vehicle icons have too much fine detail for an outline
            _pictures select 0 select 0 ctrlSetText (["", "\a3\ui_f\data\map\vehicleicons\iconMan_ca.paa"] select _onFoot);
            _pictures select 1 select 0 ctrlSetText _icon;
            _pictures select 1 select 0 ctrlSetTextColor _color;
        } else {
            // The icon and size TCP's own blips use, see TCP_fnc_visrMotionTrackerToggleActive
            private _blip = if (TCP_VISR_MOTIONTRACKER_ICONS) then {
                getText (configOf _entity >> "icon")
            } else {
                "TCP_iconCircle"
            };
            private _size = 24 * ([1.5, 1] select (_entity isKindOf "Man")) * 25 / _range;
            _color = +_color;
            _color set [3, 0.8]; // as strong as the HUD's own text
            _tracker drawIcon [_blip, _color, _position, _size, _size, _angle];
        };
    };
} forEach STB73_tcpHud_nearby;

for "_i" from _used to count _symbols - 1 do {
    {_x select 0 ctrlShow false} forEach (_symbols select _i);
};
