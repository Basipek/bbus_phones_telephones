/*
 * World-Object TFAR Speaker Helper (GroundWeaponHolder method)
 * TFAR's TS3 plugin ONLY plays 3D spatialized speaker audio from an INITIALIZED
 * radio instance (e.g. "TFAR_anprc152_7") placed inside a GroundWeaponHolder.
 *
 * Works even when player's uniform/vest/backpack are 100% full by temporarily
 * borrowing the assigned radio slot (restoring the player's original radio instance ID).
 *
 * Usage:
 *   ["START", _phoneObj, _freqStr, _vol] call BBUS_PHONES_fnc_worldSpeaker;
 *   ["STOP",  _phoneObj] call BBUS_PHONES_fnc_worldSpeaker;
 */
params ["_mode", "_phoneObj", ["_freqStr", ""], ["_vol", 9]];
if (isNull _phoneObj) exitWith {};

private _stopExisting = {
    params ["_obj"];
    private _old = _obj getVariable ["BBUS_PHONES_spkrHolder", objNull];
    if (!isNull _old) then {
        deleteVehicle _old;
    };
    _obj setVariable ["BBUS_PHONES_spkrHolder", objNull, true];
    _obj setVariable ["BBUS_PHONES_spkrRadioId", "", true];
    _obj setVariable ["BBUS_PHONES_speakerOn", false, true];
};

if (_mode == "STOP") exitWith {
    _phoneObj setVariable ["BBUS_PHONES_spkrGen", (_phoneObj getVariable ["BBUS_PHONES_spkrGen", 0]) + 1];
    [_phoneObj] call _stopExisting;
};

if (_mode == "START") exitWith {
    if (!hasInterface || {_freqStr == ""}) exitWith {};
    private _spkrGen = (_phoneObj getVariable ["BBUS_PHONES_spkrGen", 0]) + 1;
    _phoneObj setVariable ["BBUS_PHONES_spkrGen", _spkrGen];
    [_phoneObj] call _stopExisting;

    // Remember player's current SW radios so we NEVER lose or overwrite them
    private _existing = (items player + assignedItems player) select {
        !isNil "TFAR_fnc_isRadio" && {_x call TFAR_fnc_isRadio}
    };
    private _usedSlotFallback = false;
    private _savedAssignedSw = "";

    if (player canAdd "TFAR_anprc152") then {
        player addItem "TFAR_anprc152";
    } else {
        // Inventory is full — borrow the assigned radio slot briefly to force TFAR instantiation
        _usedSlotFallback = true;
        private _curAssigned = (assignedItems player) select { !isNil "TFAR_fnc_isRadio" && {_x call TFAR_fnc_isRadio} };
        if (count _curAssigned > 0) then {
            _savedAssignedSw = _curAssigned # 0;
            player unlinkItem _savedAssignedSw;
        };
        player linkItem "TFAR_anprc152";
    };

    // Wait for TFAR to initialize the radio into a unique instance ID (e.g. TFAR_anprc152_7)
    [
        {
            params ["_before", "_obj", "", "", "", "", "_gen"];
            if (isNull _obj || {(_obj getVariable ["BBUS_PHONES_spkrGen", 0]) != _gen}) exitWith { true };
            private _tempId = player getVariable ["BBUS_PHONES_tempRadioId", ""];
            private _all = (items player + assignedItems player) select {
                !isNil "TFAR_fnc_isRadio" && {_x call TFAR_fnc_isRadio} && {_x != "TFAR_anprc152"} && {_x != _tempId} && {!(_x in _before)}
            };
            (count _all > 0)
        },
        {
            params ["_before", "_obj", "_freq", "_v", "_usedSlot", "_savedSw", "_gen"];
            if (isNull _obj || {!alive _obj} || {(_obj getVariable ["BBUS_PHONES_spkrGen", 0]) != _gen}) exitWith {
                private _tempId = player getVariable ["BBUS_PHONES_tempRadioId", ""];
                private _stale = (items player + assignedItems player) select {
                    !isNil "TFAR_fnc_isRadio" && {_x call TFAR_fnc_isRadio} && {_x != _tempId} && {!(_x in _before)}
                };
                { player removeItem _x; player unlinkItem _x; } forEach _stale;
                if ("TFAR_anprc152" in items player) then { player removeItem "TFAR_anprc152"; };
                if ("TFAR_anprc152" in assignedItems player) then { player unlinkItem "TFAR_anprc152"; };
                if (_usedSlot && {_savedSw != ""}) then { player linkItem _savedSw; };
            };
            private _tempId = player getVariable ["BBUS_PHONES_tempRadioId", ""];
            private _newRadios = (items player + assignedItems player) select {
                !isNil "TFAR_fnc_isRadio" && {_x call TFAR_fnc_isRadio} && {_x != "TFAR_anprc152"} && {_x != _tempId} && {!(_x in _before)}
            };
            if (count _newRadios == 0) exitWith {
                if (_usedSlot && {_savedSw != ""}) then { player linkItem _savedSw; };
            };
            private _rid = _newRadios # 0;

            // Claim ownership & tune ALL channels + active frequency + max volume
            if (!isNil "TFAR_fnc_setRadioOwner") then {
                [_rid, getPlayerUID player] call TFAR_fnc_setRadioOwner;
            };
            if (!isNil "TFAR_fnc_setChannelFrequency") then {
                for "_ch" from 1 to 8 do {
                    [_rid, _ch, _freq] call TFAR_fnc_setChannelFrequency;
                };
            };
            if (!isNil "TFAR_fnc_setSwFrequency") then {
                [_rid, _freq] call TFAR_fnc_setSwFrequency;
            };
            if (!isNil "TFAR_fnc_setSwVolume") then {
                [_rid, _v] call TFAR_fnc_setSwVolume;
            };

            // Enable speaker flag (support both TFAR Beta singular & v0.9.12 plural!)
            if (!isNil "TFAR_fnc_setSwSpeakers") then {
                [_rid, true] call TFAR_fnc_setSwSpeakers;
            };
            if (!isNil "TFAR_fnc_setSwSpeaker") then {
                [_rid, true] call TFAR_fnc_setSwSpeaker;
            };

            // Also ensure settings array reflects speaker=true
            private _settings = if (!isNil "TFAR_fnc_getSwSettings") then { _rid call TFAR_fnc_getSwSettings } else { [] };
            if (count _settings > 8) then {
                _settings set [8, true]; // index 8 = sw_speakers in TFAR
                if (!isNil "TFAR_fnc_setSwSettings") then {
                    [_rid, _settings] call TFAR_fnc_setSwSettings;
                };
            };

            // Remove initialized radio from player and drop it into a hidden GroundWeaponHolder on the phone
            player removeItem _rid;
            player unlinkItem _rid;

            // Restore player's original assigned radio if we borrowed the slot
            if (_usedSlot && {_savedSw != ""}) then {
                player linkItem _savedSw;
            };

            private _holder = createVehicle ["GroundWeaponHolder", getPosATL _obj, [], 0, "CAN_COLLIDE"];
            [_holder, true] remoteExecCall ["hideObjectGlobal", 2];
            _holder attachTo [_obj, [0, 0, 0.1]];
            _holder addItemCargoGlobal [_rid, 1];

            _obj setVariable ["BBUS_PHONES_spkrHolder", _holder, true];
            _obj setVariable ["BBUS_PHONES_spkrRadioId", _rid, true];
            _obj setVariable ["BBUS_PHONES_speakerOn", true, true];
        },
        [_existing, _phoneObj, _freqStr, _vol, _usedSlotFallback, _savedAssignedSw, _spkrGen],
        4,
        {
            params ["", "_obj", "", "", "_usedSlot", "_savedSw", "_gen"];
            if (!isNull _obj && {(_obj getVariable ["BBUS_PHONES_spkrGen", 0]) != _gen}) exitWith {};
            if ("TFAR_anprc152" in items player) then { player removeItem "TFAR_anprc152"; };
            if ("TFAR_anprc152" in assignedItems player) then { player unlinkItem "TFAR_anprc152"; };
            if (_usedSlot && {_savedSw != ""}) then { player linkItem _savedSw; };
            if (!isNull _obj) then { _obj setVariable ["BBUS_PHONES_speakerOn", false, true]; };
        }
    ] call CBA_fnc_waitUntilAndExecute;
};
