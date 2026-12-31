/*
 * BBUS_PHONES_fnc_zeusModules
 * Unified controller for Zeus module UIs and server-side actions.
 */
params ["_cmd", ["_a1", ""], ["_a2", ""], ["_a3", ""], ["_a4", ""], ["_a5", ""], ["_a6", ""], ["_a7", ""], ["_a8", ""]];

private _targetObj = uiNamespace getVariable ["BBUS_PHONES_zeusTargetObj", objNull];
private _phoneClasses = [
    "bbus_phones_payphone", "bbus_phones_sat_deployed",
    "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
    "bbus_phones_landline_phone"
];
private _infraClasses = _phoneClasses + [
    "bbus_phones_cell_tower", "bbus_phones_cell_datacentre", "bbus_phones_sat_relay",
    "bbus_phones_modem_vdsl", "bbus_phones_vdsl_provider", "bbus_phones_modem_5g",
    "bbus_phones_pbx_unit", "bbus_phones_router",
    "bbus_phones_jammer_cell", "bbus_phones_jammer_sat", "bbus_phones_jammer_wifi",
    "bbus_phones_listener_cell", "bbus_phones_listener_sat", "bbus_phones_listener_rf",
    "bbus_phones_fm_transmitter", "bbus_phones_fm_receiver"
];
private _listenerClasses = ["bbus_phones_listener_cell", "bbus_phones_listener_sat", "bbus_phones_listener_rf"];

private _isPhoneObj = {
    params ["_o"];
    if (isNull _o) exitWith { false };
    (count (_phoneClasses select { _o isKindOf _x }) > 0) || {(_o getVariable ["BBUS_PHONES_customPhoneCat", ""]) != ""}
};
private _isDeviceObj = {
    params ["_o"];
    if (isNull _o) exitWith { false };
    (count (_infraClasses select { _o isKindOf _x }) > 0) || {(_o getVariable ["BBUS_PHONES_customPhoneCat", ""]) != ""}
};
private _isListenerObj = {
    params ["_o"];
    if (isNull _o) exitWith { false };
    count (_listenerClasses select { _o isKindOf _x }) > 0
};

// Prefix-first resolver (server): Intercell <PP>-<Num>, MAC-<id>, SAT-<id>, attached PBX phone/server
private _resolveZeusTarget = {
    params ["_dst", ["_prefCat", ""], ["_srcObj", objNull]];
    private _res = []; // [_entry, _cat, _netId, _key]
    if (_dst == "") exitWith { _res };

    // 1. Intercell prefix "<Prefix>-<Number>"
    private _dash = _dst find "-";
    if (_dash > 0 && {(_dst find "MAC-") != 0} && {(_dst find "SAT-") != 0}) then {
        private _pfx = _dst select [0, _dash];
        private _num = _dst select [_dash + 1];
        private _dcs = (allMissionObjects "bbus_phones_cell_datacentre") select {
            (_x getVariable ["BBUS_PHONES_globalPrefix", ""]) == _pfx
        };
        if (count _dcs > 0) then {
            private _nid = (_dcs # 0) getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
            private _db = BBUS_PHONES_cellDatabases getOrDefault [_nid, createHashMap];
            private _e = _db getOrDefault [_num, []];
            if !(_e isEqualTo []) exitWith { _res = [_e, "cell", _nid, _num]; };
        };
    };
    if !(_res isEqualTo []) exitWith { _res };

    // 2. MAC-<id>
    if ((_dst find "MAC-") == 0) then {
        private _mac = _dst select [4];
        if (!isNil "BBUS_PHONES_ipRegistry" && {_mac in BBUS_PHONES_ipRegistry}) then {
            _res = [BBUS_PHONES_ipRegistry get _mac, "ip", "", _mac];
        } else {
            private _hits = ((allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4")) select {
                alive _x && {(_x getVariable ["BBUS_PHONES_uid", ""]) == _mac}
            };
            if (count _hits > 0) then {
                private _ph = _hits # 0;
                private _pid = _ph getVariable ["BBUS_PHONES_pbxId", ""];
                private _ext = _ph getVariable ["BBUS_PHONES_pbxExt", ""];
                if (_pid != "" && {_ext != ""}) then {
                    private _pdb = BBUS_PHONES_pbxDatabases getOrDefault [_pid, createHashMap];
                    private _e = _pdb getOrDefault [_ext, []];
                    if !(_e isEqualTo []) then { _res = [_e, "pbx", _pid, _ext]; };
                };
            };
        };
    };
    if !(_res isEqualTo []) exitWith { _res };

    // 3. SAT-<id> or explicit satRegistry hit
    if ((_dst find "SAT-") == 0 || {_prefCat == "sat"}) then {
        if (!isNil "BBUS_PHONES_satRegistry" && {_dst in BBUS_PHONES_satRegistry}) then {
            _res = [BBUS_PHONES_satRegistry get _dst, "sat", "", _dst];
        };
    };
    if !(_res isEqualTo []) exitWith { _res };

    // 4. PBX (if attached to PBX phone or PBX server, or preferred)
    if (!isNull _srcObj && {(_srcObj isKindOf "bbus_phones_pbx_unit") || {(_srcObj getVariable ["BBUS_PHONES_pbxId", ""]) != ""}}) then {
        private _pid = _srcObj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
        private _pdb = BBUS_PHONES_pbxDatabases getOrDefault [_pid, createHashMap];
        private _e = _pdb getOrDefault [_dst, []];
        if !(_e isEqualTo []) then { _res = [_e, "pbx", _pid, _dst]; };
    };
    if !(_res isEqualTo []) exitWith { _res };

    // 5. Fallback scan: cell DBs -> PBX DBs -> SAT registry
    if (!isNil "BBUS_PHONES_cellDatabases") then {
        {
            private _e = _y getOrDefault [_dst, []];
            if !(_e isEqualTo []) exitWith { _res = [_e, "cell", _x, _dst]; };
        } forEach BBUS_PHONES_cellDatabases;
    };
    if (_res isEqualTo [] && {!isNil "BBUS_PHONES_pbxDatabases"}) then {
        {
            private _e = _y getOrDefault [_dst, []];
            if !(_e isEqualTo []) exitWith { _res = [_e, "pbx", _x, _dst]; };
        } forEach BBUS_PHONES_pbxDatabases;
    };
    if (_res isEqualTo [] && {!isNil "BBUS_PHONES_satRegistry"}) then {
        private _e = BBUS_PHONES_satRegistry getOrDefault [_dst, []];
        if !(_e isEqualTo []) then { _res = [_e, "sat", "", _dst]; };
    };
    _res
};

switch (_cmd) do {
    // ---- 1. Repair Phone Device ----
    case "REPAIR": {
        private _obj = _a1;
        if !([_obj] call _isDeviceObj) exitWith { ["Attach to a BBUS phone or infrastructure device to repair.", 4] call BBUS_PHONES_fnc_showHint; };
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
        if ([_a1] call _isPhoneObj) then {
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
        ["ZEUS_SMS", _src, _dst, _msg, player, _targetObj] remoteExecCall ["BBUS_PHONES_fnc_zeusModules", 2];
        closeDialog 0;
    };
    case "ZEUS_SMS": {
        if (!isServer) exitWith {};
        private _src = _a1; private _dst = _a2; private _msg = _a3; private _z = _a4;
        private _srcObj = if (_a5 isEqualType objNull) then { _a5 } else { objNull };
        private _resolved = [_dst, "", _srcObj] call _resolveZeusTarget;
        private _delivered = false;
        if !(_resolved isEqualTo []) then {
            _resolved params ["_e"];
            ["STORE_MSG", _e # 0, _src, _msg, "SMS", "IN"] call BBUS_PHONES_fnc_dbPhones;
            if (!isNull (_e # 1)) then {
                private _t = if (isPlayer (_e # 1)) then { _e # 1 } else { 0 };
                ["MSG_RX", _e # 1, _src, format ["%1|%2", _e # 0, _msg], 0, "SMS"] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _t];
            };
            _delivered = true;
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
        if ([_a1] call _isPhoneObj) then {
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
        ["ZEUS_CALL", _cat, _src, _dst, player, _targetObj] remoteExecCall ["BBUS_PHONES_fnc_zeusModules", 2];
        playSound "click";
        closeDialog 0;
    };
    case "ZEUS_CALL": {
        if (!isServer) exitWith {};
        private _prefCat = _a1; private _src = _a2; private _dst = _a3; private _z = _a4;
        private _srcObj = if (_a5 isEqualType objNull) then { _a5 } else { objNull };
        if (_prefCat == "ip" && {(_dst find "MAC-") != 0}) then { _dst = format ["MAC-%1", _dst]; };
        private _resolved = [_dst, _prefCat, _srcObj] call _resolveZeusTarget;
        if (_resolved isEqualTo []) exitWith {
            if (!isNull _z) then {
                [format ["Target '%1' not found in DB.", _dst], 5] remoteExecCall ["BBUS_PHONES_fnc_showHint", _z];
            };
        };
        _resolved params ["_toEnt", "_toCat", "_toNid", "_toKey"];
        private _dialTarget = if (_toCat == "ip") then { format ["MAC-%1", _toKey] } else { _toKey };
        if (_toCat == "sat" && {isNull (_toEnt # 1)}) then {
            if (count _toEnt > 8 && {!isNull (_toEnt # 8)}) then { _toEnt set [1, _toEnt # 8]; };
        };
        if (!isNull _z) then {
            [format ["Zeus placing %1 call: %2 -> %3", toUpper _toCat, _src, _dst], 5] remoteExecCall ["BBUS_PHONES_fnc_showHint", _z];
        };
        ["DIAL", _toCat, _src, _toNid, [_dialTarget, _z]] call BBUS_PHONES_fnc_callRouter;
    };

    // ---- 4 & 5. Answer Call (Normal / Speaker) ----
    case "ANSWER_CALL": {
        private _obj = _a1;
        private _speaker = _a2 isEqualTo true;
        if !([_obj] call _isPhoneObj) exitWith { ["Attach to a ringing phone device.", 4] call BBUS_PHONES_fnc_showHint; };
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
        private _netId = if (_a7 == "") then { "5G-Netpek" } else { _a7 };
        private _netObjVar = _a8;
        ["SERVER_TURN_PHONE", _targetObj, _cat, _num, _tier, _hasScreen, _mac, _pbxId, _netId, _netObjVar] remoteExecCall ["BBUS_PHONES_fnc_zeusModules", 2];
        closeDialog 0;
        [format ["Converted object to %1 T%2 phone.", toUpper _cat, _tier], 5] call BBUS_PHONES_fnc_showHint;
    };
    case "SERVER_TURN_PHONE": {
        if (!isServer) exitWith {};
        private _obj = _a1; private _cat = _a2; private _num = _a3; private _tier = _a4;
        private _hasScreen = _a5; private _mac = _a6; private _pbxId = _a7;
        private _netId = if (_a8 != "") then { _a8 } else { "5G-Netpek" };
        private _netObjVar = param [9, ""];
        if (isNull _obj) exitWith {};
        if (_num == "") then { _num = str (100 + floor random 899); };
        _obj setVariable ["BBUS_PHONES_customPhoneCat", _cat, true];
        _obj setVariable ["BBUS_PHONES_customPhoneTier", _tier, true];
        _obj setVariable ["BBUS_PHONES_customHasScreen", _hasScreen, true];
        if (_cat == "cell") then {
            _obj setVariable ["BBUS_PHONES_netId", _netId, true];
            _obj setVariable ["BBUS_PHONES_payphoneNum", _num, true];
            ["REGISTER_PAYPHONE", format ["payobj_%1", netId _obj], _obj, _netId, _obj, _num] call BBUS_PHONES_fnc_dbPhones;
        };
        if (_cat == "sat") then {
            _obj setVariable ["BBUS_PHONES_satId", _num, true];
            ["REGISTER_SAT", _num, _obj, format ["satobj_%1", netId _obj], _tier, _obj] call BBUS_PHONES_fnc_dbPhones;
        };
        if (_cat == "pbx") then {
            if (_mac != "") then { _obj setVariable ["BBUS_PHONES_uid", _mac, true]; };
            _obj setVariable ["BBUS_PHONES_pbxId", _pbxId, true];
            _obj setVariable ["BBUS_PHONES_pbxExt", _num, true];
            if (_netObjVar != "") then {
                _obj setVariable ["BBUS_PHONES_connectedModemVar", _netObjVar, true];
                private _no = missionNamespace getVariable [_netObjVar, objNull];
                if (!isNull _no) then { _obj setVariable ["BBUS_PHONES_connectedModem", _no, true]; };
            };
            ["REGISTER_PBX", _pbxId, _num, _obj, objNull, _tier] call BBUS_PHONES_fnc_dbPhones;
        };
        [_obj, _cat] remoteExecCall ["BBUS_PHONES_fnc_addCustomPhoneAction", 0, true];
        if (_hasScreen) then { [_obj] call BBUS_PHONES_fnc_setDeviceScreen; };
        ["BBUS_PHONES_DeviceReconfigured", [_obj, "TURN_INTO_PHONE", _cat]] call CBA_fnc_globalEvent;
    };

    // ---- 7. Open Panel ----
    case "OPEN_PANEL": {
        private _obj = _a1;
        if (isNull _obj) exitWith { ["Attach to a phone or listener object.", 4] call BBUS_PHONES_fnc_showHint; };
        switch (true) do {
            case (_obj isKindOf "bbus_phones_pbx_unit"): { ["OPEN", _obj] call BBUS_PHONES_fnc_pbxUI; };
            case (_obj isKindOf "bbus_phones_payphone"): { ["OPEN", _obj] call BBUS_PHONES_fnc_payphoneUI; };
            case (_obj isKindOf "bbus_phones_sat_deployed"): { ["OPEN", _obj] call BBUS_PHONES_fnc_satUI; };
            case ([_obj] call _isListenerObj): { ["OPEN", _obj] call BBUS_PHONES_fnc_listenerUI; };
            case (_obj isKindOf "bbus_phones_phone_analogue" || {_obj isKindOf "bbus_phones_phone_sip_t2"} || {_obj isKindOf "bbus_phones_phone_sip_t3"} || {_obj isKindOf "bbus_phones_phone_sip_t4"} || {_obj isKindOf "bbus_phones_landline_phone"}): {
                ["OPEN", _obj] call BBUS_PHONES_fnc_sipUI;
            };
            default {
                private _cc = _obj getVariable ["BBUS_PHONES_customPhoneCat", ""];
                switch (_cc) do {
                    case "cell": { ["OPEN", _obj] call BBUS_PHONES_fnc_payphoneUI; };
                    case "sat":  { ["OPEN", _obj] call BBUS_PHONES_fnc_satUI; };
                    case "pbx":  { ["OPEN", _obj] call BBUS_PHONES_fnc_sipUI; };
                    default      { ["Not a phone or listener device.", 4] call BBUS_PHONES_fnc_showHint; };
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
        lbClear 9766;
        { lbAdd [9766, _x]; } forEach ["KEEP EXISTING", "PBX (GTA 3 Pager)", "CELL (Turn Me On)", "ALT (Saints Row 3)", "CUSTOM (Sound Class)"];
        lbSetCurSel [9766, 0];
        ctrlSetText [9795, ""];
    };
    case "DO_EDIT_ITEM": {
        private _ctx = uiNamespace getVariable ["BBUS_PHONES_zeusEditItemCtx", []];
        if (count _ctx < 2) exitWith { closeDialog 0; };
        _ctx params ["_cls", "_idNum"];
        private _num = _a1; private _net = _a2; private _ringCustom = _a3; private _msg = _a4;
        private _ringIdx = if (_a5 isEqualType 0) then { _a5 } else { 0 };
        private _opts = [];
        if (_net != "") then { _opts pushBack ["netId", _net]; };
        private _cat = getText (configFile >> "CfgMagazines" >> _cls >> "bbus_phones_category");
        if (_num != "") then {
            if (_cat == "sat") then { _opts pushBack ["satId", _num]; } else { _opts pushBack ["number", _num]; };
        };
        private _ringPresets = ["", "bbus_phone_pbx_ringtone", "bbus_phone_cell_turnMeOn", "bbus_phone_altRingtone", "CUSTOM"];
        private _chosenRing = _ringPresets param [_ringIdx max 0, ""];
        if (_chosenRing == "CUSTOM") then {
            if (_ringCustom != "") then { _opts pushBack ["ringtone", _ringCustom]; };
        } else {
            if (_chosenRing != "") then { _opts pushBack ["ringtone", _chosenRing]; };
        };
        if (_msg != "") then { _opts pushBack ["messages", [["UNKNOWN", _msg, "SMS", "IN"]]]; };
        [objNull, _cls, _idNum, _opts] remoteExecCall ["BBUS_PHONES_fnc_initPhoneItem", 2];
        playSound "ComputerInit1";
        [format ["Updated phone ID %1.", _idNum], 4] call BBUS_PHONES_fnc_showHint;
        closeDialog 0;
    };

    // ---- 9. Clear Listener Cache ----
    case "CLEAR_LISTENER": {
        if !([_a1] call _isListenerObj) exitWith { ["Attach to a SIGINT listener laptop.", 4] call BBUS_PHONES_fnc_showHint; };
        _a1 setVariable ["BBUS_PHONES_capturedSms", [], true];
        _a1 setVariable ["BBUS_PHONES_callLog", [], true];
        _a1 setVariable ["BBUS_PHONES_scanResults", [], true];
        playSound "ClickSoft";
        ["Listener cache cleared.", 4] call BBUS_PHONES_fnc_showHint;
    };

    // ---- 10. Recharge Listener ----
    case "RECHARGE_LISTENER": {
        if !([_a1] call _isListenerObj) exitWith { ["Attach to a SIGINT listener laptop.", 4] call BBUS_PHONES_fnc_showHint; };
        _a1 setVariable ["BBUS_PHONES_battery", 600, true];
        _a1 setVariable ["BBUS_PHONES_batteryTs", time, true];
        playSound "ComputerInit1";
        ["Battery: 100%", 4] call BBUS_PHONES_fnc_showHint;
    };

    // ---- 11. Inject Record into Listener ----
    case "OPEN_INJECT_LISTENER": {
        if !([_a1] call _isListenerObj) exitWith { ["Attach to a SIGINT listener laptop.", 4] call BBUS_PHONES_fnc_showHint; };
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
        private _brg = if (_a4 != "") then { ((round (parseNumber _a4)) mod 360 + 360) mod 360 } else { floor random 360 };
        private _band = getText (configFile >> "CfgVehicles" >> typeOf _targetObj >> "bbus_phones_listenBand");
        if (_isCall) then {
            private _dur = (parseNumber _a3) max 1;
            private _cl = +(_targetObj getVariable ["BBUS_PHONES_callLog", []]);
            _cl = [[time, _f, _t, _band, "LQ", _brg, round _dur]] + _cl;
            _targetObj setVariable ["BBUS_PHONES_callLog", _cl, true];
        } else {
            private _sl = +(_targetObj getVariable ["BBUS_PHONES_capturedSms", []]);
            _sl = [[_f, _t, _a3, "SMS", "LQ", _band, objNull, diag_tickTime, _brg]] + _sl;
            _targetObj setVariable ["BBUS_PHONES_capturedSms", _sl, true];
        };
        playSound "ComputerInit2";
        [format ["Injected record (BRG %1 deg).", _brg], 4] call BBUS_PHONES_fnc_showHint;
        closeDialog 0;
    };
};
