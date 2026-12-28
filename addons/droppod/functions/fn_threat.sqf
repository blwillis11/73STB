/*
    Which enemies a side has spotted around its landing spots, for the LZ screen in the pods. In multiplayer only the machine that runs
    a group knows what that group has seen. So the server asks every machine now and then while pods are on their way, and tells
    the players about changes. Nobody is asked when nothing drops.

    0: STRING - "watch": the server watches a landing spot for the next three minutes
                "look": every machine looks what its own groups have seen
                "seen": the server gets an answer
    1: "watch": ARRAY - the landing spot. "look": ARRAY of [spot, side]. "seen": ARRAY of lists of [enemy, where it was seen], one for each spot
    2: "watch": SIDE. "look" and "seen": NUMBER - which round of questions

    What players see: STB73_DropPod_threats, a list of [spot, side, places where enemies were seen]
*/
#define RADIUS 300
#define EVERY 3
#define SAME_SPOT 100   // meters between landing spots that count as one
#define FORGET 300      // seconds after which a sighting no longer counts

params ["_what", "_data", "_more"];
switch _what do {
    case "watch": {
        if (!isServer) exitWith {};
        private _zones = missionNamespace getVariable ["STB73_DropPod_watched", []];
        private _known = _zones findIf {_x select 1 isEqualTo _more && {(_x select 0) distance2D _data < SAME_SPOT}};
        if (_known >= 0) exitWith {(_zones select _known) set [2, time + 180]};
        _zones pushBack [_data, _more, time + 180];
        STB73_DropPod_watched = _zones;
        if (missionNamespace getVariable ["STB73_DropPod_watching", false]) exitWith {};
        STB73_DropPod_watching = true;
        [] spawn {
            private _round = 0;
            private _told = [];
            while {
                STB73_DropPod_watched = STB73_DropPod_watched select {_x select 2 > time};
                STB73_DropPod_watched isNotEqualTo []
            } do {
                private _asked = STB73_DropPod_watched apply {[_x select 0, _x select 1]};
                _round = _round + 1;
                STB73_DropPod_answers = [_round, _asked apply {[]}];
                ["look", _asked, _round] remoteExecCall ["STB73_DropPod_fnc_threat", 0];
                sleep EVERY;
                private _threats = [];
                {
                    // The same enemy can be seen by several groups
                    private _enemies = [];
                    private _places = [];
                    {
                        _x params ["_enemy", "_place"];
                        if (alive _enemy && {_enemies pushBackUnique _enemy >= 0}) then {_places pushBack _place};
                    } forEach (STB73_DropPod_answers select 1 select _forEachIndex);
                    _threats pushBack (_x + [_places]);
                } forEach _asked;
                if (_threats isNotEqualTo _told) then {
                    _told = _threats;
                    missionNamespace setVariable ["STB73_DropPod_threats", _threats, true];
                };
            };
            missionNamespace setVariable ["STB73_DropPod_threats", [], true];
            STB73_DropPod_watching = false;
        };
    };
    case "look": {
        private _found = _data apply {
            _x params ["_spot", "_side"];
            private _seen = [];
            {
                private _leader = leader _x;
                {
                    private _place = (_leader targetKnowledge _x) select 6;
                    _seen pushBack [_x, (_place select [0, 2]) apply {round (_x / 10) * 10}];
                } forEach (_x targets [true, RADIUS, [], FORGET, _spot]);
            } forEach (allGroups select {local _x && {[side _x, _side] call BIS_fnc_sideIsFriendly}});
            _seen
        };
        if (_found findIf {_x isNotEqualTo []} >= 0) then {["seen", _found, _more] remoteExecCall ["STB73_DropPod_fnc_threat", 2]};
    };
    case "seen": {
        (missionNamespace getVariable ["STB73_DropPod_answers", [0, []]]) params ["_round", "_answers"];
        if (_round != _more) exitWith {};
        {(_answers select _forEachIndex) append _x} forEach _data;
    };
};
