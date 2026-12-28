/*
    While a player sits in a pod: films the face of their group's leader for the right screen in the door,
    as long as the leader sits in a pod too. Also keeps the group list on the tall screen up to date. Starts by itself on every machine with a player.
*/
if (!hasInterface) exitWith {};

["vehicle", {
    params ["_unit", "_pod"];
    if (typeOf _pod != "STB73_DropPod") exitWith {};
    [_unit, _pod] spawn {
        params ["_unit", "_pod"];
        private _lines = [];
        while {alive _unit && {vehicle _unit == _pod}} do {
            _lines = [_pod, _unit, _lines] call STB73_DropPod_fnc_groupList;
            sleep 1;
        };
        [_pod, objNull, _lines] call STB73_DropPod_fnc_groupList;
    };
    _this spawn STB73_DropPod_fnc_liveScreens;
    if (!isPiPEnabled) exitWith {};

    [_unit, _pod] spawn {
        params ["_unit", "_pod"];
        _pod setObjectTexture [5, [_unit] call STB73_DropPod_fnc_nameTag];    // under their own face, on the left
        private _camera = "camera" camCreate getPosATL _pod;
        _camera camSetFov 0.5;
        _camera camCommit 0;
        _camera cameraEffect ["Internal", "Back", "stb73_droppod_leader"];

        // Placed anew for every picture. Attached to a pod that falls this fast, it would trail meters behind.
        private _follow = addMissionEventHandler ["EachFrame", {
            _thisArgs params ["_camera", "_pod"];
            private _filmed = _pod getVariable ["STB73_DropPod_filmed", objNull];  // cameras can't hold variables
            if (isNull _filmed) exitWith {};
            // The same place as that pod's own face camera
            private _from = _filmed modelToWorldVisualWorld (_filmed selectionPosition ["cam_face_pos", "Memory"]);
            private _to = _filmed modelToWorldVisualWorld (_filmed selectionPosition ["cam_face_dir", "Memory"]);
            _camera setPosWorld _from;
            _camera setVectorDirAndUp [_from vectorFromTo _to, vectorUpVisual _filmed];
        }, [_camera, _pod]];

        private _live = false;
        private _away = false;
        private _filmed = objNull;  // the leader's pod

        while {alive _unit && {vehicle _unit == _pod} && {_pod animationSourcePhase "main_door_hide" < 0.5}} do {
            private _leader = leader group _unit;
            private _wasLive = _live;
            private _leaderPod = vehicle _leader;
            _live = alive _leader && {_leader != _unit} && {_leaderPod isKindOf "STB73_DropPod"};
            _pod setVariable ["STB73_DropPod_leaderLive", _live];

            if (_live && {_leaderPod != _filmed}) then {
                _filmed = _leaderPod;
                _pod setVariable ["STB73_DropPod_filmed", _leaderPod];
            };

            // Starts on the leader, and leaves that picture when the leader dies or gets out
            if (_live && {!_wasLive}) then {
                [_pod, 0] call STB73_DropPod_fnc_nextCamera;
            };
            if (!_live && {_pod getVariable ["STB73_DropPod_view", 1] == 0}) then {
                [_pod, 1] call STB73_DropPod_fnc_nextCamera;
            };
            // When another script's camera ends, this picture goes black. Only then: done at any other time it would end that camera.
            private _wasAway = _away;
            private _head = _pod modelToWorldVisual [0, -0.42, 2.36];
            private _reach = [0.3, 20] select (_pod getVariable ["STB73_DropPod_falling", false]);    // the two are a frame apart in the fall
            _away = (positionCameraToWorld [0, 0, 0]) distance _head > _reach;
            if (_wasAway && {!_away}) then {
                _camera cameraEffect ["Internal", "Back", "stb73_droppod_leader"];
            };
            sleep 0.25;
        };

        _pod setVariable ["STB73_DropPod_leaderLive", false];
        [_pod, 1] call STB73_DropPod_fnc_nextCamera;
        _camera cameraEffect ["Terminate", "Back", "stb73_droppod_leader"];
        removeMissionEventHandler ["EachFrame", _follow];
        camDestroy _camera;
    };
}, true] call CBA_fnc_addPlayerEventHandler;
