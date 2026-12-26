/*
 * Draws squad members and units on the player's side on TCP's motion tracker,
 * whether or not they move. TCP only draws what moves or fires, so this covers
 * its blips, with the same position maths. People show their role, as in the squad list.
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
                getText (configOf _x >> "icon")
            };
            STB73_tcpHud_nearby pushBack [_x, _person, _color, _icon];
        };
    } forEach (_unit nearEntities [["Man", "Air", "Car", "Motorcycle", "Tank"], _range]);
};

{
    _x params ["_entity", "_person", "_color", "_icon"];
    private _distance = _unit distance _entity;

    if (alive _person && {_distance <= _range} && {!isObjectHidden _entity}) then {
        private _onFoot = _entity isEqualTo _person;
        private _size = 24 * ([1.5, 1] select _onFoot) * 25 / _range;
        private _dir = (_unit getDir _entity) - _viewDir;
        private _position = [_distance * sin _dir, _distance * cos _dir, 0];
        private _angle = getDir _entity - _viewDir;

        if (TCP_VISR_MOTIONTRACKER_ICONS) then {
            if (_onFoot) then {
                // Larger than TCP's blips so the role can be read, on a dark
                // backing so TCP's own blip does not show through the symbol
                _size = _size * 2;
                _tracker drawIcon ["\a3\ui_f\data\map\vehicleicons\iconMan_ca.paa", [0, 0.1, 0.1, 1], _position, _size, _size, _angle];
            };
        } else {
            _icon = "TCP_iconCircle";
        };

        _tracker drawIcon [
            _icon,
            _color,
            _position,
            _size,
            _size,
            _angle
        ];
    };
} forEach STB73_tcpHud_nearby;
