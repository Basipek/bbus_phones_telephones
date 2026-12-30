/*
 * BBUS_PHONES_fnc_zeusModules
 * Unified controller for Zeus module UIs and server-side actions.
 */
params ["_cmd", ["_a1", ""], ["_a2", ""], ["_a3", ""], ["_a4", ""], ["_a5", ""], ["_a6", ""], ["_a7", ""]];

private _targetObj = uiNamespace getVariable ["BBUS_PHONES_zeusTargetObj", objNull];

switch (_cmd) do {
    // ---- 1. Repair Phone Device ----
    case "REPAIR": {
        private _obj = _a1;
        if (isNull _obj) exitWith { ["Attach to a phone device to repair.", 4] call BBUS_PHONES_fnc_showHint; };
        _obj setVariable ["BBUS_PHONES_damaged", false, true];
        _obj setDamage 0;
        [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
        ["BBUS_PHONES_DeviceRepaired", [_obj, player]] call CBA_fnc_globalEvent;
        playSound "ComputerInit1";
        ["Device repaired (Zeus).", 4] call BBUS_PHONES_fnc_showHint;
    };

    // ---- 2. Send SMS (Zeus magic — no network needed) ----
    case "OPEN_SEND_SMS": {
        uiNamespace setVariable ["BBUS_PHONES_zeusTargetObj", _a1];
        createDialog "BBUS_PHONES_ZeusSms_Dialog";
        if (!isNull _a1) then {
            private _st = [_a1] call BBUS_PHONES_fnc_getPhoneState;
            private _src = _st getOrDefault ["number", ""];
            if (_src == "") then { _src = _st getOrDefault ["ext", ""]; };
            if (_src == "") then { _src = _st getOrDefault ["satId", ""]; };
            if (_src == "") then { _src = _st getOrDefault ["mac", ""]; };
            if (_src != "") then { ctrlSetText [9772, _src]; };
        };
    };
    case "DO_SEND_SMS": {
        private _src = if (_a1 == "") then { "UNKNOWN" } else { _a1 };
        private _dst = _a2;
        private _msg = _a3;
        if (_dst == "" || {_msg == ""}) exitWith { ["Enter target and message.", 4] call BBUS_PHONES_fnc_showHint; };
        ["ZEUS_SMS", _src, _dst, _msg, player] remoteExecCall ["BBUS_PHONES_fnc_zeusModules", 2];
        closeDialog 0;
    };
    case "ZEUS_SMS": {
        if (!isServer) exitWith {};
        private _src = _a1; private _dst = _a2; private _msg = _a3; private _z = _a4;
        private _delivered = false;
        // Search cell DBs
        if (!isNil "BBUS_PHONES_cellDatabases") then {
            {
                private _e = _y getOrDefault [_dst, []];
                if !(_e isEqualTo []) exitWith {
                    ["STORE_MSG", _e # 0, _src, _msg, "SMS", "IN"] call BBUS_PHONES_fnc_dbPhones;
                    if (!isNull (_e # 1)) then {
                        private _t = if (isPlayer (_e # 1)) then { _e # 1 } else { 0 };
                        ["MSG_RX", _e # 1, _src, format ["%1|%2", _e # 0, _msg], 0, "SMS"] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _t];
                    };
                    _delivered = true;
                };
            } forEach BBUS_PHONES_cellDatabases;
        };
        // Search PBX DBs
        if (!_delivered && {!isNil "BBUS_PHONES_pbxDatabases"}) then {
            {
                private _e = _y getOrDefault [_dst, []];
                if !(_e isEqualTo []) exitWith {
                    ["STORE_MSG", _e # 0, _src, _msg, "SMS", "IN"] call BBUS_PHONES_fnc_dbPhones;
                    if (!isNull (_e # 1)) then {
                        private _t = if (isPlayer (_e # 1)) then { _e # 1 } else { 0 };
                        ["MSG_RX", _e # 1, _src, format ["%1|%2", _e # 0, _msg], 0, "SMS"] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _t];
                    };
                    _delivered = true;
                };
            } forEach BBUS_PHONES_pbxDatabases;
        };
        // Search SAT registry
        if (!_delivered && {!isNil "BBUS_PHONES_satRegistry"}) then {
            private _e = BBUS_PHONES_satRegistry getOrDefault [_dst, []];
            if !(_e isEqualTo []) then {
                ["STORE_MSG", _e # 0, _src, _msg, "SMS", "IN"] call BBUS_PHONES_fnc_dbPhones;
                if (!isNull (_e # 1)) then {
                    private _t = if (isPlayer (_e # 1)) then { _e # 1 } else { 0 };
                    ["MSG_RX", _e # 1, _src, format ["%1|%2", _e # 0, _msg], 0, "SMS"] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _t];
                };
                _delivered = true;
            };
        };
        ["BBUS_PHONES_MsgSent", [_src, _dst, _msg, "ZEUS_SMS", ""]] call CBA_fnc_globalEvent;
        if (!isNull _z) then {
            [if (_delivered) then { format ["Zeus SMS sent: %1 -> %2", _src, _dst] } else { format ["Target '%1' not found in DB.", _dst] }, 5] remoteExecCall ["BBUS_PHONES_fnc_showHint", _z];
        };
    };

    // ---- 3. Place a Call ----
    case "OPEN_PLACE_CALL": {
        uiNamespace setVariable ["BBUS_PHONES_zeusTargetObj", _a1];
        createDialog "BBUS_PHONES_ZeusCall_Dialog";
        lbClear 9777;
        { lbAdd [9777, _x]; } forEach ["cell", "pbx", "sat", "ip"];
        lbSetCurSel [9777, 0];
        if (!isNull _a1) then {
            private _st = [_a1] call BBUS_PHONES_fnc_getPhoneState;
            private _src = _st getOrDefault ["number", ""];
            if (_src == "") then { _src = _st getOrDefault ["ext", ""]; };
            if (_src == "") then { _src = _st getOrDefault ["satId", ""]; };
            if (_src == "") then { _src = _st getOrDefault ["mac", ""]; };
            if (_src != "") then { ctrlSetText [9778, _src]; };
        };
    };
    case "DO_PLACE_CALL": {
        private _cats = ["cell", "pbx", "sat", "ip"];
        private _cat = _cats param [_a1 max 0, "cell"];
        private _src = if (_a2 == "") then { "ANON" } else { _a2 };
        private _dst = _a3;
        if (_dst == "") exitWith { ["Enter a target number.", 4] call BBUS_PHONES_fnc_showHint; };
        private _nid = if (_cat == "pbx" && {!isNull _targetObj}) then {
            _targetObj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]
        } else {
            if (_cat == "cell") then { "5G-Netpek" } else { "" }
        };
        if (_cat == "ip" && {(_dst find "MAC-") != 0}) then { _dst = format ["MAC-%1", _dst]; };
        ["DIAL", _cat, _src, _nid, [_dst, player]] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        playSound "click";
        [format ["Zeus placing %1 call: %2 -> %3", toUpper _cat, _src, _dst], 5] call BBUS_PHONES_fnc_showHint;
        closeDialog 0;
    };

    // ---- 4 & 5. Answer Call (Normal / Speaker) ----
    case "ANSWER_CALL": {
        private _obj = _a1;
        private _speaker = _a2 isEqualTo true;
        if (isNull _obj) exitWith { ["Attach to a ringing phone.", 4] call BBUS_PHONES_fnc_showHint; };
        private _st = [_obj] call BBUS_PHONES_fnc_getPhoneState;
        if !(_st getOrDefault ["ringing", false]) exitWith { ["Phone has no incoming call.", 4] call BBUS_PHONES_fnc_showHint; };
        private _ext = _st getOrDefault ["ext", ""];
        private _pid = _st getOrDefault ["pbxId", "PBX-MAIN"];
        private _num = _st getOrDefault ["number", ""];
        private _sat = _st getOrDefault ["satId", ""];
        private _cat = if (_ext != "") then { "pbx" } else { if (_sat != "") then { "sat" } else { "cell" } };
        private _id  = if (_ext != "") then { _ext } else { if (_sat != "") then { _sat } else { _num } };
        private _nid = if (_cat == "pbx") then { _pid } else { _st getOrDefault ["netId", "5G-Netpek"] };
        if (_speaker) then {
            private _cid = _st getOrDefault ["callId", ""];
            private _ac = if (_cid != "" && {!isNil "BBUS_PHONES_activeCalls"}) then { BBUS_PHONES_activeCalls getOrDefault [_cid, []] } else { [] };
            if !(_ac isEqualTo []) then {
                ["START", _obj, _ac # 2, 8, false] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0];
            };
        };
        ["ANSWER", _cat, _id, _nid, player] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        playSound "ComputerInit2";
        [if (_speaker) then { "Answered incoming call on SPEAKER." } else { "Answered incoming call." }, 4] call BBUS_PHONES_fnc_showHint;
    };

    // ---- 6. Turn Any Object Into Phone ----
    case "OPEN_TURN_PHONE": {
        if (isNull _a1) exitWith { ["Attach to an object first.", 4] call BBUS_PHONES_fnc_showHint; };
        uiNamespace setVariable ["BBUS_PHONES_zeusTargetObj", _a1];
        createDialog "BBUS_PHONES_ZeusTurnPhone_Dialog";
        lbClear 9781;
        { lbAdd [9781, _x]; } forEach ["cell", "sat", "pbx"];
        lbSetCurSel [9781, 0];
    };
    case "DO_TURN_PHONE": {
        if (isNull _targetObj) exitWith { closeDialog 0; };
        private _cats = ["cell", "sat", "pbx"];
        private _cat = _cats param [_a1 max 0, "cell"];
        private _num = _a2;
        private _tier = ((parseNumber _a3) min 4) max 1;
        private _hasScreen = _a4 isEqualTo true;
        private _mac = _a5;
        private _pbxId = if (_a6 == "") then { "PBX-MAIN" } else { _a6 };
        private _netVar = if (_a7 == "") then { "5G-Netpek" } else { _a7 };
        ["SERVER_TURN_PHONE", _targetObj, _cat, _num, _tier, _hasScreen, _mac, _pbxId, _netVar] remoteExecCall ["BBUS_PHONES_fnc_zeusModules", 2];
        closeDialog 0;
        [format ["Converted object to %1 T%2 phone.", toUpper _cat, _tier], 5] call BBUS_PHONES_fnc_showHint;
    };
    case "SERVER_TURN_PHONE": {
        if (!isServer) exitWith {};
        private _obj = _a1; private _cat = _a2; private _num = _a3; private _tier = _a4;
        private _hasScreen = _a5; private _mac = _a6; private _pbxId = _a7;
        // _netVar passed in _this param 8 if present
        private _netVar = param [8, "5G-Netpek"];
        if (isNull _obj) exitWith {};
        if (_num == "") then { _num = str (100 + floor random 899); };
        _obj setVariable ["BBUS_PHONES_customPhoneCat", _cat, true];
        _obj setVariable ["BBUS_PHONES_customPhoneTier", _tier, true];
        _obj setVariable ["BBUS_PHONES_customHasScreen", _hasScreen, true];
        if (_cat == "cell") then {
            _obj setVariable ["BBUS_PHONES_netId", _netVar, true];
            _obj setVariable ["BBUS_PHONES_payphoneNum", _num, true];
            ["REGISTER_PAYPHONE", format ["payobj_%1", netId _obj], _obj, _netVar, _obj, _num] call BBUS_PHONES_fnc_dbPhones;
        };
        if (_cat == "sat") then {
            _obj setVariable ["BBUS_PHONES_satId", _num, true];
            ["REGISTER_SAT", _num, _obj, format ["satobj_%1", netId _obj], _tier, _obj] call BBUS_PHONES_fnc_dbPhones;
        };
        if (_cat == "pbx") then {
            if (_mac != "") then { _obj setVariable ["BBUS_PHONES_uid", _mac, true]; };
            _obj setVariable ["BBUS_PHONES_pbxId", _pbxId, true];
            _obj setVariable ["BBUS_PHONES_pbxExt", _num, true];
            _obj setVariable ["BBUS_PHONES_connectedModemVar", _netVar, true];
            ["REGISTER_PBX", _pbxId, _num, _obj, objNull, _tier] call BBUS_PHONES_fnc_dbPhones;
        };
        [_obj, _cat] remoteExecCall ["BBUS_PHONES_fnc_addCustomPhoneAction", 0, true];
        if (_hasScreen) then { [_obj] call BBUS_PHONES_fnc_setDeviceScreen; };
        ["BBUS_PHONES_DeviceReconfigured", [_obj, "TURN_INTO_PHONE", _cat]] call CBA_fnc_globalEvent;
    };

    // ---- 7. Open Panel ----
    case "OPEN_PANEL": {
        private _obj = _a1;
        if (isNull _obj) exitWith { ["Attach to a phone object.", 4] call BBUS_PHONES_fnc_showHint; };
        switch (true) do {
            case (_obj isKindOf "bbus_phones_pbx_unit"): { ["OPEN", _obj] call BBUS_PHONES_fnc_pbxUI; };
            case (_obj isKindOf "bbus_phones_payphone"): { ["OPEN", _obj] call BBUS_PHONES_fnc_payphoneUI; };
            case (_obj isKindOf "bbus_phones_sat_deployed"): { ["OPEN", _obj] call BBUS_PHONES_fnc_satUI; };
            case (_obj isKindOf "bbus_phones_listener_cell" || {_obj isKindOf "bbus_phones_listener_sat"} || {_obj isKindOf "bbus_phones_listener_rf"}): {
                ["OPEN", _obj] call BBUS_PHONES_fnc_listenerUI;
            };
            default {
                private _cc = _obj getVariable ["BBUS_PHONES_customPhoneCat", ""];
                switch (_cc) do {
                    case "cell": { ["OPEN", _obj] call BBUS_PHONES_fnc_payphoneUI; };
                    case "sat":  { ["OPEN", _obj] call BBUS_PHONES_fnc_satUI; };
                    default      { ["OPEN", _obj] call BBUS_PHONES_fnc_sipUI; };
                };
            };
        };
    };

    // ---- 8. Show Item Phones ----
    case "OPEN_SHOW_ITEMS": {
        private _obj = _a1;
        if (isNull _obj) exitWith { ["Attach to a unit or container.", 4] call BBUS_PHONES_fnc_showHint; };
        uiNamespace setVariable ["BBUS_PHONES_zeusTargetObj", _obj];
        createDialog "BBUS_PHONES_ZeusShowItems_Dialog";
        lbClear 9790;
        private _rows = [];
        private _mags = if (_obj isKindOf "CAManBase") then {
            (magazinesAmmoFull _obj) apply { [_x # 0, _x # 1] }
        } else {
            magazinesAmmoCargo _obj
        };
        {
            _x params ["_cls", "_ammo"];
            if (_cls find "bbus_phones_" == 0 && {!(_cls in ["bbus_phones_ew_tap", "bbus_phones_ew_tap_receiver"])}) then {
                private _dName = getText (configFile >> "CfgMagazines" >> _cls >> "displayName");
                private _cat = toUpper (getText (configFile >> "CfgMagazines" >> _cls >> "bbus_phones_category"));
                private _idStr = if (_ammo >= 1 && {_ammo <= 998}) then { str _ammo } else { "UNINIT" };
                private _st = if (_idStr != "UNINIT") then { [_idStr] call BBUS_PHONES_fnc_getPhoneState } else { createHashMap };
                private _num = _st getOrDefault ["number", _st getOrDefault ["satId", "---"]];
                private _mac = _st getOrDefault ["mac", ""];
                private _cSt = _st getOrDefault ["state", "IDLE"];
                private _macTxt = if (_mac != "") then { format [" | MAC-%1", _mac] } else { "" };
                private _ri = lbAdd [9790, format ["[%1] %2 — %3%4 — %5 (ID:%6)", _cat, _dName, _num, _macTxt, _cSt, _idStr]];
                lbSetData [9790, _ri, format ["%1|%2", _cls, _ammo]];
                _rows pushBack [_cls, _ammo];
            };
        } forEach _mags;
        if (count _rows == 0) then { lbAdd [9790, "(no phone items found in inventory)"]; };
    };
    case "OPEN_EDIT_ITEM": {
        private _idx = _a1;
        if (_idx < 0) exitWith {};
        private _raw = lbData [9790, _idx];
        if (_raw == "") exitWith {};
        (_raw splitString "|") params ["_cls", "_idStr"];
        uiNamespace setVariable ["BBUS_PHONES_zeusEditItemCtx", [_cls, parseNumber _idStr]];
        createDialog "BBUS_PHONES_ZeusEditItem_Dialog";
        ctrlSetText [9792, format ["EDIT %1 (ID: %2)", _cls, _idStr]];
        private _st = [_idStr] call BBUS_PHONES_fnc_getPhoneState;
        ctrlSetText [9793, _st getOrDefault ["number", _st getOrDefault ["satId", ""]]];
        ctrlSetText [9794, _st getOrDefault ["netId", "5G-Netpek"]];
        ctrlSetText [9795, _st getOrDefault ["ringtone", ""]];
    };
    case "DO_EDIT_ITEM": {
        private _ctx = uiNamespace getVariable ["BBUS_PHONES_zeusEditItemCtx", []];
        if (count _ctx < 2) exitWith { closeDialog 0; };
        _ctx params ["_cls", "_idNum"];
        private _num = _a1; private _net = _a2; private _ring = _a3; private _msg = _a4;
        private _opts = [["netId", _net]];
        private _cat = getText (configFile >> "CfgMagazines" >> _cls >> "bbus_phones_category");
        if (_num != "") then {
            if (_cat == "sat") then { _opts pushBack ["satId", _num]; } else { _opts pushBack ["number", _num]; };
        };
        if (_ring != "") then { _opts pushBack ["ringtone", _ring]; };
        if (_msg != "") then { _opts pushBack ["messages", [["UNKNOWN", _msg, "SMS", "IN"]]]; };
        [objNull, _cls, _idNum, _opts] remoteExecCall ["BBUS_PHONES_fnc_initPhoneItem", 2];
        playSound "ComputerInit1";
        [format ["Updated phone ID %1.", _idNum], 4] call BBUS_PHONES_fnc_showHint;
        closeDialog 0;
    };

    // ---- 9. Clear Listener Cache ----
    case "CLEAR_LISTENER": {
        if (isNull _a1) exitWith { ["Attach to a listener.", 4] call BBUS_PHONES_fnc_showHint; };
        _a1 setVariable ["BBUS_PHONES_capturedSms", [], true];
        _a1 setVariable ["BBUS_PHONES_callLog", [], true];
        _a1 setVariable ["BBUS_PHONES_scanResults", [], true];
        playSound "ClickSoft";
        ["Listener cache cleared.", 4] call BBUS_PHONES_fnc_showHint;
    };

    // ---- 10. Recharge Listener ----
    case "RECHARGE_LISTENER": {
        if (isNull _a1) exitWith { ["Attach to a listener.", 4] call BBUS_PHONES_fnc_showHint; };
        _a1 setVariable ["BBUS_PHONES_battery", 600, true];
        _a1 setVariable ["BBUS_PHONES_batteryTs", time, true];
        playSound "ComputerInit1";
        ["Listener battery recharged to 100%.", 4] call BBUS_PHONES_fnc_showHint;
    };

    // ---- 11. Inject Record into Listener ----
    case "OPEN_INJECT_LISTENER": {
        if (isNull _a1) exitWith { ["Attach to a listener.", 4] call BBUS_PHONES_fnc_showHint; };
        uiNamespace setVariable ["BBUS_PHONES_zeusTargetObj", _a1];
        createDialog "BBUS_PHONES_ZeusInjectListener_Dialog";
        lbClear 9798;
        lbAdd [9798, "SMS"];
        lbAdd [9798, "CALL"];
        lbSetCurSel [9798, 0];
    };
    case "DO_INJECT_LISTENER": {
        if (isNull _targetObj) exitWith { closeDialog 0; };
        private _isCall = (_a1 == 1);
        private _parts = _a2 splitString "|";
        private _f = _parts param [0, "UNKNOWN"];
        private _t = _parts param [1, "TARGET"];
        private _band = getText (configFile >> "CfgVehicles" >> typeOf _targetObj >> "bbus_phones_listenBand");
        if (_isCall) then {
            private _dur = (parseNumber _a3) max 1;
            private _cl = +(_targetObj getVariable ["BBUS_PHONES_callLog", []]);
            _cl = [[time, _f, _t, _band, "LQ", floor random 360, round _dur]] + _cl;
            _targetObj setVariable ["BBUS_PHONES_callLog", _cl, true];
        } else {
            private _sl = +(_targetObj getVariable ["BBUS_PHONES_capturedSms", []]);
            _sl = [[_f, _t, _a3, "SMS", "LQ", _band, objNull, diag_tickTime]] + _sl;
            _targetObj setVariable ["BBUS_PHONES_capturedSms", _sl, true];
        };
        playSound "ComputerInit2";
        ["Injected record into listener.", 4] call BBUS_PHONES_fnc_showHint;
        closeDialog 0;
    };
};
