/*
 * BBUS_PHONES_fnc_clientAudio (Client)
 * Handles client-side call state notifications, 3D ringtones, dial/busy tones, TFAR linking,
 * world phone screen updates, and persistent magazine ID migration.
 *
 * Params:
 *   0: _event     (String) — "SET_MAG_ID" | "REGISTERED_NUM" | "SHOW_DEVICES" | "PBX_STATUS" |
 *                            "RINGING" | "DIALING" | "NOTICE" | "PING_RESULT" | "BUSY" |
 *                            "NO_SIGNAL" | "CONNECTED" | "HOLD_STATE" | "ENDED" | "SIGNAL_LOST" | "MSG_RX"
 *   1: _targetObj (Object) — Recipient player or world phone object
 *   2: _peerId    (String) — Peer number / display label
 *   3: _data      (String) — Pipe-delimited event payload
 *   4: _loss      (Number) — Signal loss / error flag
 *   5: _quality   (String) — Voice quality ("LQ" | "HD") or message type
 */
params ["_event", "_targetObj", "_peerId", "_data", "_loss", "_quality"];
private _isWorldPhoneEvent = (_event in ["RINGING", "CONNECTED", "HOLD_STATE", "ENDED", "SIGNAL_LOST", "MSG_RX", "PING_RESULT"] && {_targetObj isEqualType objNull} && {!isNull _targetObj} && {!(isPlayer _targetObj)});
if (!hasInterface || {!(_targetObj isEqualType objNull)} || {player != _targetObj && {!_isWorldPhoneEvent}}) exitWith {};

private _parts   = _data splitString "|";
private _magId   = if (count _parts > 0) then { _parts # 0 } else { "" };
private _payload = if (count _parts > 1) then { _parts # 1 } else { _data };
private _extra2  = if (count _parts > 2) then { _parts # 2 } else { "" };
private _extra3  = if (count _parts > 3) then { _parts # 3 } else { "" };

private _phoneLabel = {
    params ["_id"];
    if (_id in BBUS_PHONES_cellNumCache) exitWith { format ["Cell %1", BBUS_PHONES_cellNumCache get _id] };
    if (_id in BBUS_PHONES_satIdCache)   exitWith { format ["Sat %1", BBUS_PHONES_satIdCache get _id] };
    if (_id find "pbxobj_" == 0)  exitWith { "Desk Phone" };
    "Phone"
};

private _isUsingPhone = {
    params ["_mId"];
    private _hsBase = player getVariable ["BBUS_PHONES_handsetBase", objNull];
    if (!isNull _hsBase && {(_mId == format ["pbxobj_%1", netId _hsBase]) || {_mId == format ["payobj_%1", netId _hsBase]} || {_mId == format ["satobj_%1", netId _hsBase]}}) exitWith { true };
    if (!isNull (findDisplay 9300) && {_mId == (uiNamespace getVariable ["BBUS_PHONES_activeCellMagId", ""])}) exitWith { true };
    if (!isNull (findDisplay 9500) && {_mId == (uiNamespace getVariable ["BBUS_PHONES_activeSatMagId", ""])}) exitWith { true };
    if (!isNull (findDisplay 9600) && {_mId == (uiNamespace getVariable ["BBUS_PHONES_activeSipMagId", ""])}) exitWith { true };
    if (!isNull (findDisplay 9800) && {_mId == (uiNamespace getVariable ["BBUS_PHONES_activePayphoneMagId", ""])}) exitWith { true };
    private _pObjDist = BBUS_PHONES_phoneObjects getOrDefault [_mId, objNull];
    if (isNull _pObjDist && {(_mId find "pbxobj_" == 0) || {_mId find "payobj_" == 0} || {_mId find "satobj_" == 0}}) then {
        _pObjDist = objectFromNetId (_mId select [7]);
        if (!isNull _pObjDist) then { BBUS_PHONES_phoneObjects set [_mId, _pObjDist]; };
    };
    if (!isNull _pObjDist && {(player distance _pObjDist) <= 2}) exitWith { true };
    false
};

private _stopRing = {
    if (BBUS_PHONES_ringLoopHandle != -1) then {
        [BBUS_PHONES_ringLoopHandle] call CBA_fnc_removePerFrameHandler;
        BBUS_PHONES_ringLoopHandle = -1;
    };
    if (BBUS_PHONES_dialToneHandle != -1) then {
        [BBUS_PHONES_dialToneHandle] call CBA_fnc_removePerFrameHandler;
        BBUS_PHONES_dialToneHandle = -1;
    };
    private _em = player getVariable ["BBUS_PHONES_ringEmitter", objNull];
    if (!isNull _em) then { deleteVehicle _em; };
    player setVariable ["BBUS_PHONES_ringEmitter", objNull];
};

switch (_event) do {
    case "SET_MAG_ID": {
        // Replaces fresh 999-ammo magazine with its persistent ammo-count ID (1..998)
        private _cls = _peerId;
        private _oldId = _magId;
        private _newId = parseNumber _payload;
        if (_newId >= 1 && {_newId < 999} && {_cls in magazines player}) then {
            player removeMagazine _cls;
            player addMagazine [_cls, _newId];
            if ((uiNamespace getVariable ["BBUS_PHONES_activeCellMagId", ""]) == _oldId) then {
                uiNamespace setVariable ["BBUS_PHONES_activeCellMagId", str _newId];
                private _cNet = BBUS_PHONES_cellNetCache getOrDefault [_oldId, "5G-Netpek"];
                BBUS_PHONES_cellNetCache set [str _newId, _cNet];
                private _cTier = getNumber (configFile >> "CfgMagazines" >> _cls >> "bbus_phones_tier");
                ["REGISTER_CELL", str _newId, player, _cNet, _cTier] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
            };
            if ((uiNamespace getVariable ["BBUS_PHONES_activeSatMagId", ""]) == _oldId) then {
                uiNamespace setVariable ["BBUS_PHONES_activeSatMagId", str _newId];
            };
            if (_oldId in BBUS_PHONES_satIdCache) then {
                BBUS_PHONES_satIdCache set [str _newId, BBUS_PHONES_satIdCache get _oldId];
                BBUS_PHONES_satIdCache deleteAt _oldId;
            };
            if (_oldId in BBUS_PHONES_ringtoneCache) then {
                private _migratedRing = BBUS_PHONES_ringtoneCache get _oldId;
                BBUS_PHONES_ringtoneCache set [str _newId, _migratedRing];
                BBUS_PHONES_ringtoneCache deleteAt _oldId;
                ["SET_RINGTONE", str _newId, _migratedRing] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
            };
        };
    };

    case "REGISTERED_NUM": {
        if (_magId != "") then {
            BBUS_PHONES_cellNumCache set [_magId, _payload];
            BBUS_PHONES_cellNetCache set [_magId, _peerId];
        };
        if (_magId == (uiNamespace getVariable ["BBUS_PHONES_activeCellMagId", ""]) && {!isNull (findDisplay 9300)}) then {
            private _dispNum = _payload;
            private _dcs = (allMissionObjects "bbus_phones_cell_datacentre") select { (_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _peerId };
            if (count _dcs > 0) then {
                private _pf = (_dcs # 0) getVariable ["BBUS_PHONES_globalPrefix", ""];
                if (_pf != "") then { _dispNum = format ["%1-%2", _pf, _payload]; };
            };
            ctrlSetText [9302, format ["NUM: %1 | %2", _dispNum, _peerId]];
        };
    };

    case "SHOW_DEVICES": {
        uiNamespace setVariable ["BBUS_PHONES_activeDevicesNetId", _peerId];
        if (isNull (findDisplay 9850)) then { createDialog "BBUS_PHONES_Devices_Dialog"; };
        ctrlSetText [9851, format ["DEVICES | %1", _peerId]];
        lbClear 9852;
        {
            private _ri = lbAdd [9852, _x];
            if ((_x find "  ") == 0) then {
                private _parts = (_x select [2]) splitString "|";
                if (count _parts > 0) then {
                    private _rawN = ((_parts # 0) splitString " ") joinString "";
                    if (_rawN != "" && {_rawN != "(nonumber)"}) then {
                        lbSetData [9852, _ri, _rawN];
                    };
                };
            };
        } forEach (_data splitString "|");
    };

    case "PBX_STATUS": {
        if (_magId != "") then {
            private _pObj = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
            if (!isNull _pObj) then {
                _pObj setVariable ["BBUS_PHONES_sipStatus", _payload, true];
                [_pObj] call BBUS_PHONES_fnc_setDeviceScreen;
            };
        };
        if (!isNull (findDisplay 9600) && {_magId == (uiNamespace getVariable ["BBUS_PHONES_activeSipMagId", ""])}) then {
            private _pObjAud = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
            private _isAnalogueAud = (!isNull _pObjAud && {(getNumber (configFile >> "CfgVehicles" >> typeOf _pObjAud >> "bbus_phones_isAnalogue")) == 1});
            if (!_isAnalogueAud) then {
                playSound (if (_payload == "REGISTERED") then {"ComputerInit1"} else {"ComputerCriticalBeep"});
            };
            ctrlSetText [9620, format ["STATUS: %1", _payload]];
        };
    };

    case "RINGING": {
        playSound "communicationMenuItemAdded";
        private _vibrate = (_payload == "true");
        BBUS_PHONES_statusCache set [_magId, format ["INCOMING: %1", _peerId]];
        BBUS_PHONES_unreadCache set [_magId, true];
        private _isHandsetRing = (_magId find "pbxobj_" == 0 || {_magId find "payobj_" == 0 || {_magId find "satobj_" == 0}});
        private _isDroppedHolder = (!_isHandsetRing && {!(_targetObj isEqualTo player)});
        private _attachObj = if (_extra2 != "" && {_extra2 != "NONE"}) then { objectFromNetId _extra2 } else { objNull };
        if (isNull _attachObj && {_isDroppedHolder}) then { _attachObj = _targetObj; };
        if (isNull _attachObj) then { _attachObj = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull]; };
        if (isNull _attachObj && {_isHandsetRing}) then { _attachObj = objectFromNetId (_magId select [7]); };

        private _showRingHint = if (_isDroppedHolder) then {
            (!isNull _attachObj && {(player distance _attachObj) <= 2})
        } else {
            if (_isHandsetRing) then {
                [_magId] call _isUsingPhone
            } else {
                (_targetObj isEqualTo player)
            }
        };
        if (_showRingHint) then {
            [format ["[%1] INCOMING call from %2", [_magId] call _phoneLabel, _peerId], 5] call BBUS_PHONES_fnc_showHint;
        };

        if (!isNull _attachObj && {(!alive _attachObj) || {_attachObj getVariable ["BBUS_PHONES_damaged", false]}}) exitWith {};
        if (!_vibrate) then {
            if (BBUS_PHONES_ringLoopHandle != -1) exitWith {};
            if (isNull _attachObj) then { _attachObj = player; };

            private _useLocalSay = (_isHandsetRing || {_isDroppedHolder});
            private _em = if (_useLocalSay) then {
                "Land_HelipadEmpty_F" createVehicleLocal (getPosATL _attachObj)
            } else {
                createVehicle ["Land_HelipadEmpty_F", getPosATL _attachObj, [], 0, "CAN_COLLIDE"]
            };
            private _offset = if (_attachObj isEqualTo player) then { [0, 0, 1.2] } else { [0, 0, 0.15] };
            _em attachTo [_attachObj, _offset];
            player setVariable ["BBUS_PHONES_ringEmitter", _em];

            private _ringSound = if (_extra3 != "" && {_extra3 != "NONE"}) then {
                _extra3
            } else {
                if (_isHandsetRing || {_magId in BBUS_PHONES_satIdCache}) then { "bbus_phone_pbx_ringtone" } else { "bbus_phone_cell_turnMeOn" }
            };
            private _ringDist = if (_ringSound == "bbus_phone_pbx_ringtone") then { 33 } else { 28 };
            if (_useLocalSay) then {
                _em say3D [_ringSound, _ringDist];
            } else {
                [_em, [_ringSound, _ringDist]] remoteExecCall ["say3D", 0];
            };

            if (_isHandsetRing && {!(_attachObj isEqualTo player)} && {!(_attachObj isKindOf "CAManBase")}) then {
                _attachObj setVariable ["BBUS_PHONES_displayStatus", "INCOMING", true];
                _attachObj setVariable ["BBUS_PHONES_displayPeer", _peerId, true];
                [_attachObj] call BBUS_PHONES_fnc_setDeviceScreen;
            };

            if (_ringSound == "bbus_phone_pbx_ringtone") then {
                BBUS_PHONES_ringLoopHandle = [{
                    params ["_args", "_handle"];
                    _args params ["_mId", "_emitter", "_snd", "_dist", "_localOnly"];
                    private _st = BBUS_PHONES_statusCache getOrDefault [_mId, ""];
                    if (_st find "INCOMING" != 0 || {isNull _emitter}) exitWith {
                        if (!isNull _emitter) then { deleteVehicle _emitter; };
                        [_handle] call CBA_fnc_removePerFrameHandler;
                        BBUS_PHONES_ringLoopHandle = -1;
                    };
                    if (_localOnly) then {
                        _emitter say3D [_snd, _dist];
                    } else {
                        [_emitter, [_snd, _dist]] remoteExecCall ["say3D", 0];
                    };
                }, 6, [_magId, _em, _ringSound, _ringDist, _useLocalSay]] call CBA_fnc_addPerFrameHandler;
            };
        };
    };

    case "DIALING": {
        BBUS_PHONES_statusCache set [_magId, format ["DIALING %1...", _peerId]];
        private _po = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
        if (!isNull _po) then {
            _po setVariable ["BBUS_PHONES_displayStatus", "DIALING", true];
            _po setVariable ["BBUS_PHONES_displayPeer", _peerId, true];
            [_po] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        // International standard ringback cadence (ITU-T): 1s tone / 4s silence (5s cycle), lowered-pitch beep
        if (BBUS_PHONES_dialToneHandle != -1) then {
            [BBUS_PHONES_dialToneHandle] call CBA_fnc_removePerFrameHandler;
            BBUS_PHONES_dialToneHandle = -1;
        };
        playSoundUI ["Beep_Target", 0.35, 0.35];
        BBUS_PHONES_dialToneHandle = [{
            params ["_args", "_handle"];
            _args params ["_mId"];
            private _st = BBUS_PHONES_statusCache getOrDefault [_mId, ""];
            if (_st find "DIALING" != 0) exitWith {
                [_handle] call CBA_fnc_removePerFrameHandler;
                BBUS_PHONES_dialToneHandle = -1;
            };
            playSoundUI ["Beep_Target", 0.35, 0.35];
        }, 5, [_magId]] call CBA_fnc_addPerFrameHandler;
    };
    case "NOTICE": {
        playSound "ComputerCriticalBeep";
        if ([_magId] call _isUsingPhone) then {
            [format ["[%1] %2", [_magId] call _phoneLabel, _payload], 4] call BBUS_PHONES_fnc_showHint;
        };
    };
    case "PING_RESULT": {
        playSound "Beep_Target";
        BBUS_PHONES_statusCache set [_magId, format ["PING %1: %2", _peerId, _payload]];
        if ([_magId] call _isUsingPhone) then { [format ["[%1] Ping %2: %3", [_magId] call _phoneLabel, _peerId, _payload], 5] call BBUS_PHONES_fnc_showHint; };
    };
    case "BUSY": {
        playSound "ComputerCriticalBeep";
        call _stopRing;
        BBUS_PHONES_statusCache set [_magId, format ["BUSY (%1)", _payload]];
        private _po = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
        if (!isNull _po) then {
            _po setVariable ["BBUS_PHONES_displayStatus", "BUSY", true];
            _po setVariable ["BBUS_PHONES_displayPeer", _peerId, true];
            [_po] call BBUS_PHONES_fnc_setDeviceScreen;
        };
    };
    case "NO_SIGNAL": {
        playSound "ComputerCriticalBeep";
        call _stopRing;
        BBUS_PHONES_statusCache set [_magId, format ["NO SIGNAL (%1)", _payload]];
        private _po = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
        if (!isNull _po) then {
            _po setVariable ["BBUS_PHONES_displayStatus", "UNABLE", true];
            _po setVariable ["BBUS_PHONES_displayPeer", "", true];
            [_po] call BBUS_PHONES_fnc_setDeviceScreen;
        };
    };
    case "CONNECTED": {
        playSound "click";
        call _stopRing;
        private _vol = ((if (_quality == "HD") then { 7 } else { 4 }) - round (_loss * 3)) max 1;
        private _sp = BBUS_PHONES_speakerCache getOrDefault [_magId, false];
        private _phoneObj = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
        private _isHandsetPhone = (_magId find "satobj_" == 0 || {_magId find "pbxobj_" == 0 || {_magId find "payobj_" == 0}});

        player setVariable ["BBUS_PHONES_activeCallFreq", _payload];
        if (!isNull _phoneObj) then {
            _phoneObj setVariable ["BBUS_PHONES_activeCallFreq", _payload, true];
            _phoneObj setVariable ["BBUS_PHONES_activeCallVol", _vol, true];
            _phoneObj setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
            _phoneObj setVariable ["BBUS_PHONES_displayPeer", _peerId, true];
            [_phoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };

        // Handset-based phones do NOT grant radio on answer — ONLY on Pick Up Handset (or Speaker)!
        if (!_isHandsetPhone || {_sp} || {!isNull _phoneObj && {(player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _phoneObj}}) then {
            ["LINK", _payload, _vol, _sp, true] call BBUS_PHONES_fnc_linkPhoneRadio;
        };
        if (_isHandsetPhone && {_sp} && {!isNull _phoneObj}) then {
            [
                { !(player getVariable ["BBUS_PHONES_tempRadioGiven", false]) || {(player getVariable ["BBUS_PHONES_tempRadioId", ""]) != ""} },
                { params ["_pObj", "_freq"]; if (!isNull _pObj && {alive _pObj}) then { ["START", _pObj, _freq, 10] call BBUS_PHONES_fnc_worldSpeaker; }; },
                [_phoneObj, _payload],
                3.5,
                { params ["_pObj", "_freq"]; if (!isNull _pObj && {alive _pObj}) then { ["START", _pObj, _freq, 10] call BBUS_PHONES_fnc_worldSpeaker; }; }
            ] call CBA_fnc_waitUntilAndExecute;
        };

        BBUS_PHONES_sipHoldCache set [_magId, false];
        BBUS_PHONES_statusCache set [_magId, format ["CONNECTED (%1 %2): %3", _quality, _payload, _peerId]];
        if ([_magId] call _isUsingPhone) then { [format ["[%1] Connected to %2", [_magId] call _phoneLabel, _peerId], 2] call BBUS_PHONES_fnc_showHint; };

        if (_magId find "pbxobj_" == 0) then {
            private _hist = BBUS_PHONES_sipCallHistCache getOrDefault [_magId, []];
            _hist = [format ["CALL: %1", _peerId]] + _hist;
            if (count _hist > 5) then { _hist deleteAt (count _hist - 1); };
            BBUS_PHONES_sipCallHistCache set [_magId, _hist];
        } else {
            if (_magId in BBUS_PHONES_satIdCache || {_magId find "satobj_" == 0}) then {
                private _hist = BBUS_PHONES_satCallHistCache getOrDefault [_magId, []];
                _hist = [format ["CALL: %1", _peerId]] + _hist;
                if (count _hist > 3) then { _hist deleteAt (count _hist - 1); };
                BBUS_PHONES_satCallHistCache set [_magId, _hist];
            } else {
                private _hist = BBUS_PHONES_cellCallHistCache getOrDefault [_magId, []];
                _hist = [format ["CALL: %1", _peerId]] + _hist;
                if (count _hist > 3) then { _hist deleteAt (count _hist - 1); };
                BBUS_PHONES_cellCallHistCache set [_magId, _hist];
            };
        };
    };
    case "HOLD_STATE": {
        private _isHeld = (_payload == "true");
        private _phoneObj = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
        if (!isNull _phoneObj) then {
            _phoneObj setVariable ["BBUS_PHONES_displayStatus", if (_isHeld) then { "ON HOLD" } else { "ACTIVE CALL" }, true];
            [_phoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        if (_isHeld) then {
            BBUS_PHONES_statusCache set [_magId, format ["ON HOLD: %1", _peerId]];
        } else {
            private _prev = BBUS_PHONES_statusCache getOrDefault [_magId, ""];
            if (_prev find "ON HOLD" == 0) then {
                BBUS_PHONES_statusCache set [_magId, format ["CONNECTED: %1", _peerId]];
            };
        };
        if ([_magId] call _isUsingPhone) then {
            [format ["[%1] %2", [_magId] call _phoneLabel, if (_isHeld) then { "Placed ON HOLD" } else { "Call RESUMED" }], 3] call BBUS_PHONES_fnc_showHint;
        };
    };
    case "ENDED";
    case "SIGNAL_LOST": {
        playSound (if (_event == "SIGNAL_LOST") then {"ComputerCriticalBeep"} else {"kestrel4500_exit_button_click"});
        call _stopRing;
        private _phoneObj = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
        if (!isNull _phoneObj) then {
            _phoneObj setVariable ["BBUS_PHONES_activeCallFreq", "", true];
            _phoneObj setVariable ["BBUS_PHONES_displayStatus", "", true];
            _phoneObj setVariable ["BBUS_PHONES_displayPeer", "", true];
            [_phoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
            ["STOP", _phoneObj] call BBUS_PHONES_fnc_worldSpeaker;
        };
        ["STOP", player] call BBUS_PHONES_fnc_worldSpeaker;
        player setVariable ["BBUS_PHONES_activeCallFreq", ""];
        ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
        private _prevSt = BBUS_PHONES_statusCache getOrDefault [_magId, ""];
        if (_prevSt find "INCOMING: " == 0 || {_prevSt find "DIALING" == 0}) then {
            private _noAnsPeer = if (_peerId != "") then { _peerId } else {
                private _raw = _prevSt select [8];
                if (_raw find "..." >= 0) then { _raw select [0, _raw find "..."] } else { _raw }
            };
            private _logTag = if (_payload == "DECLINED") then {
                private _decPeer = if (_prevSt find "INCOMING: " == 0) then { _prevSt select [10] } else { _noAnsPeer };
                format ["DECLINED: %1", _decPeer]
            } else {
                if (_prevSt find "INCOMING: " == 0) then { format ["MISSED: %1", _prevSt select [10]] } else { format ["NO ANS: %1", _noAnsPeer] }
            };
            if (_magId find "pbxobj_" == 0) then {
                private _h = BBUS_PHONES_sipCallHistCache getOrDefault [_magId, []];
                _h = [_logTag] + _h;
                if (count _h > 5) then { _h deleteAt (count _h - 1); };
                BBUS_PHONES_sipCallHistCache set [_magId, _h];
            } else {
                if (_magId in BBUS_PHONES_satIdCache || {_magId find "satobj_" == 0}) then {
                    private _h = BBUS_PHONES_satCallHistCache getOrDefault [_magId, []];
                    _h = [_logTag] + _h;
                    if (count _h > 3) then { _h deleteAt (count _h - 1); };
                    BBUS_PHONES_satCallHistCache set [_magId, _h];
                } else {
                    private _h = BBUS_PHONES_cellCallHistCache getOrDefault [_magId, []];
                    _h = [_logTag] + _h;
                    if (count _h > 3) then { _h deleteAt (count _h - 1); };
                    BBUS_PHONES_cellCallHistCache set [_magId, _h];
                };
            };
        };
        BBUS_PHONES_statusCache set [_magId, if (_event == "SIGNAL_LOST") then { format ["DROPPED (%1)", _payload] } else { "IDLE" }];
        if (_event == "SIGNAL_LOST") then {
            if ([_magId] call _isUsingPhone) then { [format ["[%1] Connection lost (FAILED)", [_magId] call _phoneLabel], 2] call BBUS_PHONES_fnc_showHint; };
        };
    };
    case "MSG_RX": {
        private _msgs = BBUS_PHONES_msgCache getOrDefault [_magId, []];
        _msgs = [[_peerId, _payload, _quality, "IN"]] + _msgs;
        BBUS_PHONES_msgCache set [_magId, _msgs];
        BBUS_PHONES_unreadCache set [_magId, true];
        if (_magId find "pbxobj_" == 0 || {_magId find "satobj_" == 0}) then {
            private _mwiObj = BBUS_PHONES_phoneObjects getOrDefault [_magId, objNull];
            if (isNull _mwiObj) then { _mwiObj = objectFromNetId (_magId select [7]); };
            if (!isNull _mwiObj) then {
                _mwiObj setVariable ["BBUS_PHONES_hasUnreadMsg", true, true];
                [_mwiObj] call BBUS_PHONES_fnc_setDeviceScreen;
            };
        };
        private _isInvSms = (_magId find "pbxobj_" != 0 && {_magId find "payobj_" != 0} && {_magId find "satobj_" != 0} && {_targetObj isEqualTo player});
        if (_isInvSms || {[_magId] call _isUsingPhone}) then { [format ["[%1] New %2 from %3", [_magId] call _phoneLabel, _quality, _peerId], 5] call BBUS_PHONES_fnc_showHint; };
    };
};

// Live refresh open dialogs
private _activeCell = uiNamespace getVariable ["BBUS_PHONES_activeCellMagId", ""];
if (!isNull (findDisplay 9300) && {_magId == _activeCell}) then {
    private _cst = BBUS_PHONES_statusCache getOrDefault [_activeCell, "IDLE"];
    ctrlSetText [9303, _cst];
    private _cActive = (_cst find "CONNECTED" == 0);
    ctrlEnable [9307, _cActive];
    if (!_cActive) then { BBUS_PHONES_speakerCache set [_activeCell, false]; ctrlSetText [9307, "SPEAKER: OFF"]; };
    private _ch = BBUS_PHONES_cellCallHistCache getOrDefault [_activeCell, []];
    ctrlSetText [9308, if (count _ch == 0) then { "(none)" } else { _ch joinString "\n" }];
};
private _activeSat = uiNamespace getVariable ["BBUS_PHONES_activeSatMagId", ""];
if (!isNull (findDisplay 9500) && {_magId == _activeSat}) then {
    private _sst = BBUS_PHONES_statusCache getOrDefault [_activeSat, "IDLE"];
    ctrlSetText [9502, _sst];
    private _sActive = (_sst find "CONNECTED" == 0);
    ctrlEnable [9505, _sActive];
    if (!_sActive) then { BBUS_PHONES_speakerCache set [_activeSat, false]; ctrlSetText [9505, "SPEAKER: OFF"]; };
    private _sh = BBUS_PHONES_satCallHistCache getOrDefault [_activeSat, []];
    ctrlSetText [9506, if (count _sh == 0) then { "(none)" } else { _sh joinString "\n" }];
};
private _activeSip = uiNamespace getVariable ["BBUS_PHONES_activeSipMagId", ""];
if (!isNull (findDisplay 9600) && {_magId == _activeSip}) then {
    ["SYNC_UI"] call BBUS_PHONES_fnc_sipUI;
};

private _activePay = uiNamespace getVariable ["BBUS_PHONES_activePayphoneMagId", ""];
if (!isNull (findDisplay 9800) && {_magId == _activePay}) then {
    private _pstRaw = BBUS_PHONES_statusCache getOrDefault [_activePay, "ENDED"];
    private _pstSimple = if (_pstRaw find "CONNECTED" == 0) then { "CONNECTED" } else {
        if (_pstRaw find "DIALING" == 0) then { "DIALING" } else {
            if (_pstRaw find "INCOMING" == 0 || {_pstRaw find "RINGING" == 0}) then { "RINGING" } else { "ENDED" };
        };
    };
    ctrlSetText [9802, _pstSimple];
};
