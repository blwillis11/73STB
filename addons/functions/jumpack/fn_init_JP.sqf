#include "\a3\ui_f\hpp\defineDIKCodes.inc"

if (hasInterface) then {
	[] spawn {
		waitUntil {
			!isNil "CBA_fnc_addKeybind"
		};
		waitUntil {
			!isNull (findDisplay 46)
		};

		if (missionNamespace getVariable ["STB73_JumpPack_KeybindsRegistered", false]) exitWith {};
		missionNamespace setVariable ["STB73_JumpPack_KeybindsRegistered", true];

		["73rd Jumpack", "STB73_JumpPack_Use", ["Jump Pack Use", "Hold this key to activate JumpPack"], {
			[true] spawn STB73_fnc_JumpPack;
		}, {
			[false] spawn STB73_fnc_JumpPack;
		}, [DIK_SPACE, [true, false, false]]] call CBA_fnc_addKeybind;

		["73rd Jumpack", "STB73_JumpPack_Toggle", ["Jump Pack Toggle", "Press this key to toggle activate the JumpPack"], {
			[!(missionNamespace getVariable ["STB73_JumpPack_ON", false])] spawn STB73_fnc_JumpPack;
		}, {}, [nil, [false, false, false]]] call CBA_fnc_addKeybind;
	};
};

// Removing fall damage

// default values
STB73_JumpPack_stuckCount = 0;
STB73_JumpPack_lastY = -1.45;
STB73_JumpPack_timesStuck = 0;
STB73_JumpPack_fallSpeed = 0; // m/s down, kept up to date while the pack is on

[] spawn {
	waitUntil {
		time > 5
	};
	if (hasInterface) then {
		waitUntil {
			sleep 1;
			player == player
		};
		waitUntil {
			sleep 1;
			alive player
		};
		player removeAllEventHandlers "HandleDamage";
		player addEventHandler ["HandleDamage", {
			private _damage = _this select 2;
			private _type = _this select 4;
			// Switched on, the pack only softens a landing slower than 5 m/s
			private _isProtected = switch (toLower backpack player) do {
				case "stb73_jumppack": {true};
				case "stb73_jumppack_on": {STB73_JumpPack_fallSpeed < 5};
				default {false};
			};
			if (_isProtected AND _type == "") then {
				if (_damage > 0.3) then {
					_this set [2, (_damage - 0.3)];
					_this call ACE_medical_engine_fnc_handleDamage;
				} else {
					0;
				};
			} else {
				_this call ACE_medical_engine_fnc_handleDamage;
			};
		}];
	};
};
