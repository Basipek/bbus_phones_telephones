/*
 * BBUS_PHONES_fnc_satUI (Client)
 * Satellite phone dialog controller (registration, relay selection, ping, call, ringtone, speaker).
 *
 * Params:
 *   0: _cmd     (String) — "OPEN" | "SET_ID" | "SELECT_RELAY" | "PING" | "DIAL" |
 *                          "ANSWER" | "HANGUP" | "CYCLE_RINGTONE" | "TOGGLE_SPEAKER"
 *   1: _arg     (Any)    — Target object on OPEN, or command argument
 *   2: _inMagId (String) — Persistent magazine ID (used on OPEN)
 *   3: _inClass (String) — Magazine classname (used on OPEN)
 */
params ["_cmd", ["_arg", ""], ["_inMagId", ""], ["_inClass", ""]];

private _targetObj = uiNamespace getVariable ["BBUS_PHONES_activeSatObj", player];
if (_cmd == "OPEN" && {typeName _arg == "OBJECT"}) then {
    _targetObj = _arg;
    uiNamespace setVariable ["BBUS_PHONES_activeSatObj", _targetObj];
};
if (_cmd == "OPEN") then {
    if (_inMagId != "") then {
        uiNamespace setVariable ["BBUS_PHONES_activeSatMagId", _inMagId];
        uiNamespace setVariable ["BBUS_PHONES_activeSatClass", _inClass];
        if (_targetObj isKindOf "bbus_phones_sat_deployed") then {
            BBUS_PHONES_phoneObjects set [_inMagId, _targetObj];
        };
    } else {
        private _wId = format ["satobj_%1", netId _targetObj];
        uiNamespace setVariable ["BBUS_PHONES_activeSatMagId", _wId];
        uiNamespace setVariable ["BBUS_PHONES_activeSatClass", "bbus_phones_sat_packable"];
        BBUS_PHONES_phoneObjects set [_wId, _targetObj];
    };
};

private _magId = uiNamespace getVariable ["BBUS_PHONES_activeSatMagId", format ["satobj_%1", netId _targetObj]];
private _class = uiNamespace getVariable ["BBUS_PHONES_activeSatClass", "bbus_phones_sat_t3"];
private _tier  = getNumber (configFile >> "CfgMagazines" >> _class >> "bbus_phones_tier");
private _brand = getText (configFile >> "CfgMagazines" >> _class >> "bbus_phones_brand");

private _satId = BBUS_PHONES_satIdCache getOrDefault [_magId, ""];
if (_satId == "") then {
    _satId = _targetObj getVariable ["BBUS_PHONES_satId", format ["SAT-%1", 100 + floor random 899]];
    BBUS_PHONES_satIdCache set [_magId, _satId];
};

switch (_cmd) do {
    case "OPEN": {
        BBUS_PHONES_unreadCache set [_magId, false];
        if (_magId find "UNREG_" == 0) then {
            ["ASSIGN_ITEM_ID", player, _class, _magId] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        };
        private _regObj = if (_targetObj isKindOf "bbus_phones_sat_deployed") then { _targetObj } else { objNull };
        ["REGISTER_SAT", _satId, player, _magId, _tier, _regObj] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];

        private _dlg = if (_class == "bbus_phones_sat_packable" || {_targetObj isKindOf "bbus_phones_sat_deployed"}) then { "BBUS_PHONES_SatT3P_Dialog" } else { switch (_tier) do { case 1: {"BBUS_PHONES_SatT1_Dialog"}; case 2: {"BBUS_PHONES_SatT2_Dialog"}; case 3: {"BBUS_PHONES_SatT3_Dialog"}; default {"BBUS_PHONES_SatT4_Dialog"}; } };
        createDialog _dlg;
        playSound "click";
        ctrlSetText [9501, format ["%1 | TIER %2", toUpper _brand, _tier]];
        ctrlSetText [9507, _satId];
        private _isLockedSat = (_targetObj getVariable ["BBUS_PHONES_locked", false]) && {isNull getAssignedCuratorLogic player};
        ctrlEnable [9507, !_isLockedSat];
        ctrlSetText [9502, BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"]];
        ctrlSetText [9503, BBUS_PHONES_satLastTargetCache getOrDefault [_magId, ""]];
        private _isConn = ((BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"]) find "CONNECTED" == 0);
        if (!_isConn) then { BBUS_PHONES_speakerCache set [_magId, false]; };
        ctrlSetText [9505, format ["SPEAKER: %1", if (BBUS_PHONES_speakerCache getOrDefault [_magId, false]) then {"ON"} else {"OFF"}]];
        ctrlEnable [9505, _isConn];
        private _curR = if (_targetObj isKindOf "bbus_phones_sat_deployed") then { _targetObj getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"] } else { BBUS_PHONES_ringtoneCache getOrDefault [_magId, "bbus_phone_pbx_ringtone"] };
        private _rLbl = switch (_curR) do { case "bbus_phone_cell_turnMeOn": {"CELL"}; case "bbus_phone_altRingtone": {"ALT"}; default {"PBX"}; };
        ctrlSetText [9508, format ["RING: %1", _rLbl]];

        private _hist = BBUS_PHONES_satCallHistCache getOrDefault [_magId, []];
        ctrlSetText [9506, if (count _hist == 0) then { "(none)" } else { _hist joinString "\n" }];

        lbClear 9504;
        private _relays = allMissionObjects "bbus_phones_sat_relay" select { alive _x };
        uiNamespace setVariable ["BBUS_PHONES_satRelayList", _relays];
        {
            private _r = _x getVariable ["BBUS_PHONES_relayMaxRange", getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_relayRange")];
            private _d = _targetObj distance _x;
            private _str = if (_r > 0 && {_d > _r}) then { 0 } else {
                private _loss = (damage _x * 0.65) + (if (_r > 0) then { (_d / _r) * 0.35 } else { 0 });
                round ((1 - (_loss min 1)) * 100) max 0
            };
            lbAdd [9504, format ["%1 (%2%%)", _x getVariable ["BBUS_PHONES_relayId", format ["Relay #%1", _forEachIndex + 1]], _str]];
        } forEach _relays;
    };
    case "SET_ID": {
        if ((_targetObj getVariable ["BBUS_PHONES_locked", false]) && {isNull getAssignedCuratorLogic player}) exitWith {
            playSound "addItemFailed";
            ctrlSetText [9502, "DEVICE LOCKED"];
        };
        if (_arg == "") exitWith { ctrlSetText [9502, "INVALID SAT ID"]; };
        BBUS_PHONES_satIdCache set [_magId, _arg];
        _targetObj setVariable ["BBUS_PHONES_satId", _arg, true];
        private _regObj = if (_targetObj isKindOf "bbus_phones_sat_deployed") then { _targetObj } else { objNull };
        ["REGISTER_SAT", _arg, player, _magId, _tier, _regObj] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        playSound "ComputerInit1";
        ctrlSetText [9502, format ["ID SET: %1", _arg]];
    };
    case "SELECT_RELAY": {
        private _relays = uiNamespace getVariable ["BBUS_PHONES_satRelayList", []];
        if (_arg < 0 || {_arg >= count _relays}) exitWith {};
        private _r = _relays # _arg;
        BBUS_PHONES_satRelayCache set [_magId, _r];
        _targetObj setVariable ["BBUS_PHONES_selectedRelay", _r, true];
        if (_targetObj isKindOf "bbus_phones_sat_deployed") then { [_targetObj] call BBUS_PHONES_fnc_setDeviceScreen; };
        player setVariable ["BBUS_PHONES_selectedRelay", _r, true];
        playSound "ClickSoft";
        ctrlSetText [9502, format ["LOCKED: %1", _r getVariable ["BBUS_PHONES_relayId", "Relay"]]];
    };
    case "PING": {
        BBUS_PHONES_satLastTargetCache set [_magId, _arg];
        if (_arg == "") exitWith { ctrlSetText [9502, "ENTER TARGET SAT ID"]; };
        if (isNull (_targetObj getVariable ["BBUS_PHONES_selectedRelay", objNull])) exitWith {
            ctrlSetText [9502, "NO RELAY SELECTED"];
        };
        BBUS_PHONES_statusCache set [_magId, format ["PINGING %1...", _arg]];
        ctrlSetText [9502, format ["PINGING %1...", _arg]];
        ["PING", "sat", _satId, "", _arg] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        [{
            params ["_mId", "_tgt"];
            if ((BBUS_PHONES_statusCache getOrDefault [_mId, ""]) == format ["PINGING %1...", _tgt]) then {
                BBUS_PHONES_statusCache set [_mId, "PING TIMEOUT"];
                if (!isNull (findDisplay 9500) && {(uiNamespace getVariable ["BBUS_PHONES_activeSatMagId", ""]) == _mId}) then {
                    ctrlSetText [9502, "PING TIMEOUT"];
                };
            };
        }, [_magId, _arg], 10] call CBA_fnc_waitAndExecute;
    };
    case "DIAL": {
        private _curSt = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        if (_curSt find "CONNECTED" == 0 || {_curSt find "DIALING" == 0}) exitWith {};
        BBUS_PHONES_satLastTargetCache set [_magId, _arg];
        if (_arg == "") exitWith { ctrlSetText [9502, "ENTER TARGET SAT ID"]; };
        if (isNull (_targetObj getVariable ["BBUS_PHONES_selectedRelay", objNull])) exitWith {
            ctrlSetText [9502, "NO RELAY SELECTED"];
        };
        ctrlSetText [9502, format ["DIALING %1...", _arg]];
        ["DIAL", "sat", _satId, "", _arg] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "ANSWER": {
        if (_targetObj isKindOf "bbus_phones_sat_deployed" && {isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull])}) then {
            [_targetObj, true] call BBUS_PHONES_fnc_pickupHandsetLocal;
        };
        ["ANSWER", "sat", _satId, "", player] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "HANGUP": {
        playSound "kestrel4500_exit_button_click";
        ctrlSetText [9502, "IDLE"];
        ["STOP", _targetObj] call BBUS_PHONES_fnc_worldSpeaker;
        ["HANGUP", "sat", _satId, "", ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "CYCLE_RINGTONE": {
        private _rings = [["bbus_phone_pbx_ringtone", "PBX"], ["bbus_phone_cell_turnMeOn", "CELL"], ["bbus_phone_altRingtone", "ALT"]];
        private _cur = if (_targetObj isKindOf "bbus_phones_sat_deployed") then { _targetObj getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"] } else { BBUS_PHONES_ringtoneCache getOrDefault [_magId, "bbus_phone_pbx_ringtone"] };
        private _idx = (_rings findIf { (_x # 0) == _cur });
        private _next = _rings # ((_idx + 1) mod (count _rings));
        _next params ["_rCls", "_rLbl"];
        BBUS_PHONES_ringtoneCache set [_magId, _rCls];
        if (_targetObj isKindOf "bbus_phones_sat_deployed") then {
            _targetObj setVariable ["BBUS_PHONES_ringtone", _rCls, true];
        } else {
            ["SET_RINGTONE", _magId, _rCls] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        };
        ctrlSetText [9508, format ["RING: %1", _rLbl]];
        ["PLAY", _rCls] call BBUS_PHONES_fnc_previewRingtone;
    };
    case "TOGGLE_SPEAKER": {
        if ((BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"]) find "CONNECTED" != 0) exitWith {};
        private _sp = !(BBUS_PHONES_speakerCache getOrDefault [_magId, false]);
        BBUS_PHONES_speakerCache set [_magId, _sp];
        ctrlSetText [9505, format ["SPEAKER: %1", if (_sp) then {"ON"} else {"OFF"}]];

        // Update active TFAR SW radio speaker setting immediately if held
        private _radio = call TFAR_fnc_activeSwRadio;
        if (!isNil "_radio" && {_radio != ""} && {_radio != "TFAR_anprc152"}) then {
            if (!isNil "TFAR_fnc_setSwSpeakers") then { [_radio, _sp] call TFAR_fnc_setSwSpeakers; };
            if (!isNil "TFAR_fnc_setSwSpeaker")  then { [_radio, _sp] call TFAR_fnc_setSwSpeaker; };
            if (!isNil "TFAR_fnc_setSwVolume")   then { [_radio, if (_sp) then { 10 } else { 7 }] call TFAR_fnc_setSwVolume; };
        };

        // Both deployed CoSat-P and handheld item sat phones attach TFAR GroundWeaponHolder speaker!
        if (_sp) then {
            private _freq = _targetObj getVariable ["BBUS_PHONES_activeCallFreq", player getVariable ["BBUS_PHONES_activeCallFreq", ""]];
            if (_freq != "") then {
                ["START", _targetObj, _freq, 10] call BBUS_PHONES_fnc_worldSpeaker;
            };
        } else {
            ["STOP", _targetObj] call BBUS_PHONES_fnc_worldSpeaker;
        };
    };
};
