/*
 * BBUS_PHONES_fnc_sipUI (Client)
 * SIP, VoIP, and Analogue desk phone UI controller (NETWORK, SIP, PHONE tabs, hold, xfer, conference, auto-answer).
 *
 * Params:
 *   0: _cmd  (String) — "OPEN" | "SYNC_UI" | "TAB" | "KEY" | "CLR" | "REDIAL" | "SOFT_ACTION" |
 *                       "START_XFER" | "CALL_OR_SEND" | "SPEAKER_BTN" | "REFRESH_MODEMS" |
 *                       "DISCONNECT_MODEM" | "REBOOT" | "REFRESH_CLOCK" | "CONNECT_MODEM" |
 *                       "REGISTER_SIP" | "TOGGLE_AUTO_ANSWER" | "CYCLE_RINGTONE" | "SMS" |
 *                       "DIAL" | "ANSWER" | "HANGUP" | "TOGGLE_SPEAKER" | "TOGGLE_HOLD" |
 *                       "BLIND_XFER" | "ATTENDED_XFER" | "REFRESH_CALLS" | "SWITCH_CALL" |
 *                       "DROP_CALL_ID" | "CONFERENCE"
 *   1: _arg1 (Any)    — Phone object on OPEN, or command argument
 *   2: _arg2 (Any)    — Optional secondary argument
 */
// SIP / Analogue Desk Phone UI Controller (Fanvil-style console: NETWORK, SIP, PHONE tabs)
params ["_cmd", ["_arg1", ""], ["_arg2", ""]];

private _obj = uiNamespace getVariable ["BBUS_PHONES_activeSipObj", objNull];
if (_cmd == "OPEN" && {_arg1 isEqualType objNull}) then {
    _obj = _arg1;
    uiNamespace setVariable ["BBUS_PHONES_activeSipObj", _obj];
    uiNamespace setVariable ["BBUS_PHONES_activeSipMagId", format ["pbxobj_%1", netId _obj]];
    BBUS_PHONES_phoneObjects set [format ["pbxobj_%1", netId _obj], _obj];
    uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
};
if (isNull _obj) exitWith {};

private _magId      = uiNamespace getVariable ["BBUS_PHONES_activeSipMagId", format ["pbxobj_%1", netId _obj]];
private _cls        = typeOf _obj;
private _tier       = getNumber (configFile >> "CfgVehicles" >> _cls >> "bbus_phones_tier");
private _isAnalogue = (getNumber (configFile >> "CfgVehicles" >> _cls >> "bbus_phones_isAnalogue") == 1);
private _wifiCap    = (getNumber (configFile >> "CfgVehicles" >> _cls >> "bbus_phones_wifiCapable") == 1);
private _pbxId      = _obj getVariable ["BBUS_PHONES_pbxId", ""];
private _ext        = _obj getVariable ["BBUS_PHONES_pbxExt", ""];
private _myUid      = _obj getVariable ["BBUS_PHONES_uid", ""];
private _sipRegSt   = _obj getVariable ["BBUS_PHONES_sipStatus", "NONE"];
private _callCat    = if (_sipRegSt == "REGISTERED" && {_pbxId != ""} && {_ext != ""}) then { "pbx" } else { if (!_isAnalogue && {_myUid != ""}) then { "ip" } else { "pbx" } };
private _callIdSelf = if (_callCat == "ip") then { _myUid } else { _ext };
private _callNid    = if (_callCat == "ip") then { "" } else { _pbxId };

private _showTab = {
    params ["_tab"];
    private _isNet  = (_tab == "NETWORK");
    private _isSip  = (_tab == "SIP" && {!_isAnalogue});
    private _isDial = (_tab == "DIAL");
    { ctrlShow [_x, _isNet]; }  forEach [9610, 9611, 9612, 9613, 9614, 9615, 9674, 9675];
    { ctrlShow [_x, _isSip]; }  forEach [9620, 9621, 9622, 9623, 9624, 9625, 9626];
    { ctrlShow [_x, _isDial]; } forEach [
        9670, 9671,
        9630, 9631, 9649, 9632,
        9633, 9634, 9635, 9636, 9637, 9638, 9639, 9640,
        9641, 9642, 9644, 9645, 9646,
        9650, 9651, 9652, 9653, 9654, 9655, 9656, 9657, 9658, 9659, 9660, 9661,
        9662, 9663
    ];
    ctrlShow [9643, _isDial && {_tier >= 2}];
    ctrlShow [9672, _isDial && {!_isAnalogue}];
    ctrlShow [9676, _isDial];
};

private _sanitize10 = {
    params ["_str"];
    private _allowed = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
    private _out = "";
    for "_i" from 0 to ((count _str - 1) min 9) do {
        private _ch = _str select [_i, 1];
        if (_allowed find _ch >= 0) then { _out = _out + _ch; };
    };
    _out
};

private _syncUi = {
    if (isNull (findDisplay 9600)) exitWith {};
    private _st       = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
    private _sipSt    = _obj getVariable ["BBUS_PHONES_sipStatus", "NONE"];
    private _isConn   = (_st find "CONNECTED" == 0);
    private _isHeldSt = (_st find "ON HOLD" == 0);
    private _isActive = (_isConn || _isHeldSt);
    private _isRing   = (_st find "INCOMING" == 0);
    private _isDial   = (_st find "DIALING" == 0);
    private _spOn     = BBUS_PHONES_speakerCache getOrDefault [_magId, false];
    private _heldMe   = BBUS_PHONES_sipHoldCache getOrDefault [_magId, false];
    private _xferMode = uiNamespace getVariable ["BBUS_PHONES_xferMode", ""];

    // LED bar color (Fanvil palette: green=registered, yellow=hold/incoming, red=in-call, grey=unreg)
    private _ledCtrl = (findDisplay 9600) displayCtrl 9648;
    if (!isNull _ledCtrl) then {
        private _ledCol = switch (true) do {
            case (_isRing):              { [1.00, 0.84, 0.00, 1] };
            case (_isHeldSt || _heldMe): { [1.00, 0.84, 0.00, 1] };
            case (_isConn || _isDial):   { [0.91, 0.30, 0.24, 1] };
            case (_sipSt == "REGISTERED"): { [0.18, 0.80, 0.44, 1] };
            default                      { [0.35, 0.35, 0.35, 1] };
        };
        _ledCtrl ctrlSetBackgroundColor _ledCol;
    };

    // Main LCD text & contextual subtext
    if (_xferMode != "" && {_isActive}) then {
        ctrlSetText [9631, format ["%1 XFER MODE", _xferMode]];
        ctrlSetText [9649, "Dial target extension, then press SEND / # / CALL"];
        ctrlSetText [9634, "SEND"];
        ctrlSetText [9633, "SEND"];
    } else {
        ctrlSetText [9631, if (_isHeldSt) then { _st } else { if (_st == "IDLE" && {_sipSt == "REGISTERED"}) then { "READY" } else { _st } }];
        private _sub = switch (true) do {
            case (_isRing):              { "Press ANSWER or SPEAKER to pick up" };
            case (_isHeldSt):            { "Remote party placed this call on hold" };
            case (_heldMe):              { "Call on hold — press RESUME to talk" };
            case (_isConn):              { if (_spOn) then { "Active — Speakerphone ON" } else { "Active — Handset / PTT" } };
            case (_isDial):              { "Ringing remote party..." };
            case (_sipSt != "REGISTERED"): { if (!_isAnalogue && {_myUid != ""} && {!isNull (_obj getVariable ["BBUS_PHONES_connectedModem", objNull])}) then { "IP Ready — enter MAC & press CALL" } else { "Not registered — open NETWORK / SIP" } };
            default                      { "Enter extension & press CALL or SPEAKER" };
        };
        ctrlSetText [9649, _sub];
        ctrlSetText [9634, if (_isRing) then { "ANSWER" } else { if (_isActive) then { "END" } else { "DIAL" } }];
        ctrlSetText [9633, if (_isRing) then { "ANSWER" } else { "CALL" }];
    };

    // Reset local caches cleanly when call is no longer active
    if (!_isActive) then {
        BBUS_PHONES_speakerCache set [_magId, false];
        BBUS_PHONES_sipHoldCache set [_magId, false];
        uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
        _spOn = false;
        _heldMe = false;
    };

    ctrlSetText [9636, if (_spOn) then { "SPK: ON" } else { "SPEAKER" }];
    ctrlSetText [9637, if (_heldMe) then { "RESUME" } else { "HOLD" }];
    ctrlSetText [9639, if (_xferMode == "BLIND") then { "CANCEL" } else { "BLIND XFER" }];
    private _hasPendingXfer = ((_obj getVariable ["BBUS_PHONES_pendingXferConsultCid", ""]) != "");
    ctrlSetText [9638, if (_hasPendingXfer && {_isActive}) then { "FINISH XFER" } else { if (_xferMode == "ATTENDED") then { "CANCEL" } else { "ATT XFER" } }];

    // Speaker is always enabled so it can start/answer calls like a real desk phone!
    ctrlEnable [9636, true];
    ctrlEnable [9637, _isActive];
    ctrlEnable [9638, _isActive];
    ctrlEnable [9639, _isActive];
    ctrlEnable [9640, _isActive];

    ctrlSetText [9643, if (_obj getVariable ["BBUS_PHONES_hasUnreadMsg", false]) then { "SMS / MSG (*)" } else { "SMS / MSG" }];
    private _ph = BBUS_PHONES_sipCallHistCache getOrDefault [_magId, []];
    ctrlSetText [9642, if (count _ph == 0) then { "(none)" } else { _ph joinString "\n" }];
    ["REFRESH_CALLS"] call BBUS_PHONES_fnc_sipUI;
};

// Auto-register analogue phones to the PBX connected via Var Name or the NETWORK tab
private _autoRegisterAnalogue = {
    if (!_isAnalogue) exitWith {};
    private _conn = _obj getVariable ["BBUS_PHONES_connectedModem", objNull];
    private _pbx = if (!isNull _conn && {alive _conn} && {_conn isKindOf "bbus_phones_pbx_unit"}) then {
        _conn
    } else {
        objNull
    };
    if (!isNull _pbx) then {
        private _pid = _pbx getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
        if (_ext == "") then {
            _ext = format ["A%1", 100 + floor random 899];
            _obj setVariable ["BBUS_PHONES_pbxExt", _ext, true];
        };
        _pbxId = _pid;
        _obj setVariable ["BBUS_PHONES_pbxId", _pid, true];
        _obj setVariable ["BBUS_PHONES_connectedModem", _pbx, true];
        if ((_obj getVariable ["BBUS_PHONES_connType", ""]) == "") then { _obj setVariable ["BBUS_PHONES_connType", "DIRECT_PBX", true]; };
        _obj setVariable ["BBUS_PHONES_sipStatus", "REGISTERED", true];
        ["REGISTER_PBX", _pid, _ext, _obj, player, _tier] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
    };
};

// Populate nearby modems (10m wired / 20m wireless), direct PBXs (10m wired), and routers
private _refreshModems = {
    lbClear 9612;
    private _list = [];
    private _chainNodes = ["GET_CHAIN_NODES", _obj] call BBUS_PHONES_fnc_routerNet;

    {
        private _d = _obj distance _x;
        private _mType = getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_modemType");
        private _brand = getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_brand");
        private _inChain = (_x in _chainNodes);
        if (_inChain && {_d > 10}) then {
            _list pushBack [_x, "ROUTER_CHAIN"];
            lbAdd [9612, format ["%1 %2 | ROUTER CHAIN | %3m", _brand, _mType, round _d]];
        } else {
            if (_d <= 10) then {
                _list pushBack [_x, "WIRED"];
                lbAdd [9612, format ["%1 %2 | WIRED | %3m", _brand, _mType, round _d]];
            } else {
                if (_wifiCap && {_d <= 20}) then {
                    _list pushBack [_x, "WIRELESS"];
                    lbAdd [9612, format ["%1 %2 | WIRELESS | %3m", _brand, _mType, round _d]];
                };
            };
        };
    } forEach ((allMissionObjects "bbus_phones_modem_5g") + (allMissionObjects "bbus_phones_modem_vdsl"));

    {
        private _d = _obj distance _x;
        if (alive _x && {_x getVariable ["BBUS_PHONES_powerOn", true]} && {_d <= 10}) then {
            private _pid = _x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
            _list pushBack [_x, "DIRECT_PBX"];
            lbAdd [9612, format ["PBX %1 | WIRED DIRECT | %2m", _pid, round _d]];
        };
    } forEach (allMissionObjects "bbus_phones_pbx_unit");

    {
        private _d = _obj distance _x;
        if (alive _x && {_d <= 10 || {_wifiCap && {_d <= 20}}}) then {
            private _mode = if (_d <= 10) then { "WIRED_ROUTER" } else { "WIFI_ROUTER" };
            _list pushBack [_x, _mode];
            lbAdd [9612, format ["ROUTER | %1 | %2m", _mode, round _d]];
        };
    } forEach (allMissionObjects "bbus_phones_router");

    uiNamespace setVariable ["BBUS_PHONES_sipModemList", _list];

    private _conn = _obj getVariable ["BBUS_PHONES_connectedModem", objNull];
    private _cType = _obj getVariable ["BBUS_PHONES_connType", "NONE"];
    private _myUid = _obj getVariable ["BBUS_PHONES_uid", ""];
    ctrlSetText [9615, format ["MAC: %1", if (_myUid != "") then {_myUid} else {"N/A"}]];
    ctrlSetText [9610, if (isNull _conn || {!alive _conn}) then {
        "CONNECTED: NONE"
    } else {
        if (_conn isKindOf "bbus_phones_pbx_unit") then {
            format ["CONNECTED: PBX %1 (%2, %3m)", _conn getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"], _cType, round (_obj distance _conn)]
        } else {
            format ["CONNECTED: %1 (%2, %3m)", getText (configFile >> "CfgVehicles" >> typeOf _conn >> "bbus_phones_brand"), _cType, round (_obj distance _conn)]
        }
    }];
};

switch (_cmd) do {
    case "OPEN": {
        BBUS_PHONES_unreadCache set [_magId, false];
        if (_isAnalogue) then { call _autoRegisterAnalogue; };

        createDialog "BBUS_PHONES_SipPhone_Dialog";
        private _itemCls = uiNamespace getVariable ["BBUS_PHONES_activeSipItemCls", ""];
        if (_itemCls == "bbus_phones_voip_t2") then {
            (findDisplay 9600 displayCtrl 9601) ctrlSetText "CHADNET T2 VoIP";
            { (findDisplay 9600 displayCtrl _x) ctrlSetBackgroundColor [0.03, 0.03, 0.04, 0.98]; } forEach [9601];
        };
        if (_itemCls == "bbus_phones_voip_t4") then {
            (findDisplay 9600 displayCtrl 9601) ctrlSetText "DENWA T4 VoIP";
            { (findDisplay 9600 displayCtrl _x) ctrlSetBackgroundColor [0.32, 0.04, 0.05, 0.98]; } forEach [9601];
        };
        playSound "click";
        ctrlSetText [9601, if (_isAnalogue) then { "ANALOGUE | T1" } else { format ["BBUS-SIP | T%1 (%2)", _tier, if (_wifiCap) then {"WI-FI"} else {"WIRED"}] }];
        ctrlShow [9603, !_isAnalogue];
        ctrlSetText [9620, format ["STATUS: %1", _obj getVariable ["BBUS_PHONES_sipStatus", "NONE"]]];
        ctrlSetText [9622, if (_pbxId == "") then { "PBX-MAIN" } else { _pbxId }];
        ctrlSetText [9624, _ext];
        ctrlSetText [9630, format ["EXT: %1 | PBX: %2", if (_ext == "") then {"---"} else {_ext}, if (_pbxId == "") then {"---"} else {_pbxId}]];
        private _curR = _obj getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"];
        private _rLbl = switch (_curR) do { case "bbus_phone_cell_turnMeOn": {"CELL"}; case "bbus_phone_altRingtone": {"ALT"}; default {"PBX"}; };
        ctrlSetText [9672, format ["RING: %1", _rLbl]];
        ctrlSetText [9676, if (_obj getVariable ["BBUS_PHONES_autoAnswer", false]) then { "AUTO: ON" } else { "AUTO: OFF" }];
        call _syncUi;

        private _fmtSipClk = {
            private _dt = daytime;
            private _hh = floor _dt;
            private _mm = floor ((_dt - _hh) * 60);
            format ["%1:%2", if (_hh < 10) then { format ["0%1", _hh] } else { str _hh }, if (_mm < 10) then { format ["0%1", _mm] } else { str _mm }]
        };
        ctrlSetText [9647, call _fmtSipClk];
        [{
            params ["_args", "_pfh"];
            if (isNull (findDisplay 9600)) exitWith { [_pfh] call CBA_fnc_removePerFrameHandler; };
            private _dt = daytime;
            private _hh = floor _dt;
            private _mm = floor ((_dt - _hh) * 60);
            ctrlSetText [9647, format ["%1:%2", if (_hh < 10) then { format ["0%1", _hh] } else { str _hh }, if (_mm < 10) then { format ["0%1", _mm] } else { str _mm }]];
        }, 1, []] call CBA_fnc_addPerFrameHandler;

        call _refreshModems;
        ["DIAL"] call _showTab;
    };
    case "SYNC_UI": {
        call _syncUi;
    };
    case "TAB": {
        playSound "ClickSoft";
        [_arg1] call _showTab;
        if (_arg1 == "NETWORK") then { call _refreshModems; };
        if (_arg1 == "DIAL") then { call _syncUi; };
    };
    case "KEY": {
        playSound "ClickSoft";
        ctrlSetText [9632, (ctrlText 9632) + _arg1];
    };
    case "CLR": {
        playSound "ClickSoft";
        private _cur = ctrlText 9632;
        if (count _cur > 0) then {
            ctrlSetText [9632, _cur select [0, (count _cur) - 1]];
        } else {
            if ((uiNamespace getVariable ["BBUS_PHONES_xferMode", ""]) != "") then {
                uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
                call _syncUi;
            };
        };
    };
    case "REDIAL": {
        private _last = uiNamespace getVariable ["BBUS_PHONES_lastSipDial", ""];
        if (_last != "") then {
            ctrlSetText [9632, _last];
            ["CALL_OR_SEND", _last] call BBUS_PHONES_fnc_sipUI;
        } else {
            playSound "ComputerCriticalBeep";
        };
    };
    case "SOFT_ACTION": {
        private _st = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        private _xm = uiNamespace getVariable ["BBUS_PHONES_xferMode", ""];
        if (_xm != "") exitWith {
            ["CALL_OR_SEND", ctrlText 9632] call BBUS_PHONES_fnc_sipUI;
        };
        if (_st find "INCOMING" == 0) exitWith {
            ["ANSWER"] call BBUS_PHONES_fnc_sipUI;
        };
        if (_st find "CONNECTED" == 0 || {_st find "ON HOLD" == 0}) exitWith {
            ["HANGUP"] call BBUS_PHONES_fnc_sipUI;
        };
        ["CALL_OR_SEND", ctrlText 9632] call BBUS_PHONES_fnc_sipUI;
    };
    case "START_XFER": {
        private _st = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        if (_arg1 == "ATTENDED" && {(_obj getVariable ["BBUS_PHONES_pendingXferConsultCid", ""]) != ""} && {_st find "CONNECTED" == 0}) exitWith {
            playSound "click";
            ["COMPLETE_XFER", "pbx", _ext, _pbxId, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        };
        if (_st find "CONNECTED" != 0 && {_st find "ON HOLD" != 0}) exitWith {
            playSound "ComputerCriticalBeep";
        };
        private _curMode = uiNamespace getVariable ["BBUS_PHONES_xferMode", ""];
        if (_curMode == _arg1) exitWith {
            uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
            ctrlSetText [9632, ""];
            playSound "kestrel4500_exit_button_click";
            call _syncUi;
        };
        // If target field is already filled, use it directly without flushing it
        private _prefill = ctrlText 9632;
        if (_prefill != "") exitWith {
            uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
            playSound "click";
            if (_arg1 == "ATTENDED") then {
                ["ATTENDED_XFER", "pbx", _ext, _pbxId, _prefill] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
            } else {
                ["BLIND_XFER", "pbx", _ext, _pbxId, _prefill] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
            };
            call _syncUi;
        };

        // Transfer-then-dial workflow: enter transfer dial mode
        uiNamespace setVariable ["BBUS_PHONES_xferMode", _arg1];
        ctrlSetText [9632, ""];
        playSound "ClickSoft";
        if (_arg1 == "ATTENDED" && {!(BBUS_PHONES_sipHoldCache getOrDefault [_magId, false])}) then {
            BBUS_PHONES_sipHoldCache set [_magId, true];
            ["HOLD", _callCat, _callIdSelf, _callNid, true] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
            if (!isNil "TFAR_fnc_onSwTangentReleased") then { call TFAR_fnc_onSwTangentReleased; };
        };
        call _syncUi;
    };
    case "CALL_OR_SEND": {
        private _target = _arg1;
        private _st = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        private _xm = uiNamespace getVariable ["BBUS_PHONES_xferMode", ""];

        if (_xm != "") exitWith {
            if (_target == "") exitWith {
                playSound "ComputerCriticalBeep";
                ctrlSetText [9649, "Type an extension first, then press SEND"];
            };
            uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
            if (_xm == "BLIND") then {
                ["BLIND_XFER", "pbx", _ext, _pbxId, _target] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
            } else {
                ["ATTENDED_XFER", "pbx", _ext, _pbxId, _target] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
            };
            ctrlSetText [9632, ""];
            playSound "click";
            call _syncUi;
        };

        if (_st find "INCOMING" == 0) exitWith {
            ["ANSWER"] call BBUS_PHONES_fnc_sipUI;
        };

        if (_callIdSelf == "" || {_callCat == "pbx" && {_pbxId == ""}}) exitWith { ctrlSetText [9631, "REGISTER SIP FIRST"]; };
        if (_target == "") exitWith { playSound "ComputerCriticalBeep"; };
        // On PBX phones, pressing CALL during an active call holds it and dials the new target
        if (_st find "CONNECTED" == 0) then {
            BBUS_PHONES_sipHoldCache set [_magId, true];
            ["HOLD", _callCat, _callIdSelf, _callNid, true] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
            if (!isNil "TFAR_fnc_onSwTangentReleased") then { call TFAR_fnc_onSwTangentReleased; };
        };
        uiNamespace setVariable ["BBUS_PHONES_lastSipDial", _target];
        playSound "click";
        ctrlSetText [9631, format ["DIALING %1...", _target]];
        ctrlSetText [9649, "Ringing remote party..."];
        ["DIAL", _callCat, _callIdSelf, _callNid, if (_callCat == "ip") then { [_target, player] } else { _target }] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "SPEAKER_BTN": {
        private _st = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        private _xm = uiNamespace getVariable ["BBUS_PHONES_xferMode", ""];
        // Transfer mode: SPEAKER also acts as send
        if (_xm != "") exitWith {
            ["CALL_OR_SEND", ctrlText 9632] call BBUS_PHONES_fnc_sipUI;
        };
        // Incoming: SPEAKER answers AND enables speakerphone
        if (_st find "INCOMING" == 0) exitWith {
            BBUS_PHONES_speakerCache set [_magId, true];
            ["ANSWER"] call BBUS_PHONES_fnc_sipUI;
        };
        // Idle + number typed: SPEAKER starts call on speakerphone
        if (_st find "CONNECTED" != 0 && {_st find "ON HOLD" != 0} && {_st find "DIALING" != 0}) exitWith {
            private _t = ctrlText 9632;
            if (_t != "") then {
                BBUS_PHONES_speakerCache set [_magId, true];
                ["CALL_OR_SEND", _t] call BBUS_PHONES_fnc_sipUI;
            } else {
                playSound "ClickSoft";
                ctrlSetText [9649, "Enter a number first to dial on speaker"];
            };
        };
        // Active call: toggle speakerphone
        ["TOGGLE_SPEAKER"] call BBUS_PHONES_fnc_sipUI;
    };
    case "REFRESH_MODEMS": {
        playSound "ClickSoft";
        call _refreshModems;
    };
    case "DISCONNECT_MODEM": {
        playSound "kestrel4500_exit_button_click";
        if (_pbxId != "" && {_ext != ""}) then {
            ["UNREGISTER_PBX", _pbxId, _ext, _obj] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        };
        _obj setVariable ["BBUS_PHONES_connectedModem", objNull, true];
        _obj setVariable ["BBUS_PHONES_connType", "", true];
        _obj setVariable ["BBUS_PHONES_sipStatus", "NONE", true];
        ctrlSetText [9620, "STATUS: NONE"];
        [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
        call _refreshModems;
        call _syncUi;
    };
    case "REBOOT": {
        playSound "ComputerInit1";
        ["STOP", _obj] call BBUS_PHONES_fnc_worldSpeaker;
        ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
        if (!isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull]) && {(player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _obj}) then {
            call BBUS_PHONES_fnc_putdownHandsetLocal;
        };
        BBUS_PHONES_statusCache set [_magId, "IDLE"];
        BBUS_PHONES_speakerCache set [_magId, false];
        BBUS_PHONES_sipHoldCache set [_magId, false];
        uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
        uiNamespace setVariable ["BBUS_PHONES_sipSelectedCallId", ""];
        ["REBOOT_PHONE", _callCat, _callIdSelf, _callNid, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        _obj setVariable ["BBUS_PHONES_activeCallFreq", "", true];
        _obj setVariable ["BBUS_PHONES_displayStatus", "", true];
        _obj setVariable ["BBUS_PHONES_displayPeer", "", true];
        _obj setVariable ["BBUS_PHONES_pendingXferOrigCid", "", true];
        _obj setVariable ["BBUS_PHONES_pendingXferConsultCid", "", true];
        _obj setVariable ["BBUS_PHONES_speakerOn", false, true];
        if (_pbxId != "" && {_ext != ""}) then {
            ["REGISTER_PBX", _pbxId, _ext, _obj, player, _tier] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        };
        [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
        call _refreshModems;
        call _syncUi;
        ctrlSetText [9610, "REBOOTED — STATE RESET"];
    };
    case "REFRESH_CLOCK": {
        playSound "ClickSoft";
        private _dt = daytime;
        private _hh = floor _dt;
        private _mm = floor ((_dt - _hh) * 60);
        private _clk = format ["%1:%2", if (_hh < 10) then { format ["0%1", _hh] } else { str _hh }, if (_mm < 10) then { format ["0%1", _mm] } else { str _mm }];
        ctrlSetText [9647, _clk];
        [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
    };
    case "CONNECT_MODEM": {
        private _list = uiNamespace getVariable ["BBUS_PHONES_sipModemList", []];
        if (_arg1 < 0 || {_arg1 >= count _list}) exitWith { ctrlSetText [9610, "SELECT A MODEM OR PBX FIRST"]; };
        (_list # _arg1) params ["_modem", "_mode"];
        _obj setVariable ["BBUS_PHONES_connectedModem", _modem, true];
        _obj setVariable ["BBUS_PHONES_connType", _mode, true];
        if (_mode == "DIRECT_PBX") then {
            ctrlSetText [9622, _modem getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]];
            if (_isAnalogue) then { call _autoRegisterAnalogue; };
        } else {
            if (_modem isKindOf "bbus_phones_router") then {
                private _chain = ["GET_CHAIN_NODES", _modem] call BBUS_PHONES_fnc_routerNet;
                private _pbxNodes = _chain select { _x isKindOf "bbus_phones_pbx_unit" && {alive _x} };
                if (count _pbxNodes > 0) then {
                    private _pNode = _pbxNodes # 0;
                    _obj setVariable ["BBUS_PHONES_connectedModem", _pNode, true];
                    ctrlSetText [9622, _pNode getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]];
                    if (_isAnalogue) then { call _autoRegisterAnalogue; };
                };
            };
        };
        private _connNoNet = false;
        if (_mode != "DIRECT_PBX") then {
            private _gwC = ["GET_GATEWAY_MODEM", _obj] call BBUS_PHONES_fnc_routerNet;
            if (!isNull _gwC) then {
                if (!alive _gwC || {!(_gwC getVariable ["BBUS_PHONES_powerOn", true])}) then {
                    _connNoNet = true;
                } else {
                    if (_gwC isKindOf "bbus_phones_modem_vdsl") then {
                        private _vpC = _gwC getVariable ["BBUS_PHONES_vdslProvider", objNull];
                        if (isNull _vpC || {!alive _vpC} || {!(_vpC getVariable ["BBUS_PHONES_powerOn", true])}) then { _connNoNet = true; };
                    };
                    if (_gwC isKindOf "bbus_phones_modem_5g") then {
                        private _mNetC = _gwC getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                        (["cell", _gwC, objNull, _mNetC] call BBUS_PHONES_fnc_pathfind) params ["_mOkC"];
                        if (!_mOkC) then { _connNoNet = true; };
                    };
                };
            };
        };
        if (_connNoNet) then {
            _obj setVariable ["BBUS_PHONES_sipStatus", "NO INTERNET ACCESS", true];
            ctrlSetText [9620, "STATUS: NO INTERNET ACCESS"];
            playSound "ComputerCriticalBeep";
        } else {
            playSound "ComputerInit1";
        };
        [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
        call _refreshModems;
        if (_connNoNet) then { ctrlSetText [9610, (ctrlText 9610) + " [NO INTERNET]"]; };
    };
    case "REGISTER_SIP": {
        if (_isAnalogue) exitWith {};
        private _cleanPbx = [_arg1] call _sanitize10;
        private _cleanExt = [_arg2] call _sanitize10;
        ctrlSetText [9622, _cleanPbx];
        ctrlSetText [9624, _cleanExt];
        if (_cleanPbx == "" || {_cleanExt == ""}) exitWith {
            _obj setVariable ["BBUS_PHONES_sipStatus", "FAILED", true];
            playSound "ComputerCriticalBeep";
            ctrlSetText [9620, "STATUS: FAILED"];
        };

        private _hasNet = false;
        private _m = _obj getVariable ["BBUS_PHONES_connectedModem", objNull];
        private _cType = _obj getVariable ["BBUS_PHONES_connType", ""];
        if (!isNull _m && {alive _m} && {_cType == "EDEN_VAR"}) then {
            _hasNet = true;
        } else {
            if (!isNull _m && {alive _m} && {_m isKindOf "bbus_phones_pbx_unit"} && {(_m getVariable ["BBUS_PHONES_powerOn", true])} && {(_obj distance _m) <= 10}) then {
                _hasNet = true;
            } else {
                private _maxD = if (_cType == "WIRELESS") then { 20 } else { 10 };
                if (!isNull _m && {alive _m} && {(_obj distance _m) <= _maxD}) then {
                    if (_cType == "WIRELESS" && {["IS_JAMMED", "wifi", getPosATL _obj] call BBUS_PHONES_fnc_ewSystem}) then {
                        _hasNet = false;
                    } else {
                        _hasNet = true;
                    };
                };
            };
        };

        // Verify upstream Internet on gateway modem (VDSL provider / 5G tower coverage)
        if (_hasNet && {!isNull _m} && {!(_m isKindOf "bbus_phones_pbx_unit")}) then {
            private _gw = ["GET_GATEWAY_MODEM", _obj] call BBUS_PHONES_fnc_routerNet;
            if (!isNull _gw) then {
                if (!alive _gw || {!(_gw getVariable ["BBUS_PHONES_powerOn", true])}) then {
                    _hasNet = false;
                } else {
                    if (_gw isKindOf "bbus_phones_modem_vdsl") then {
                        private _vp = _gw getVariable ["BBUS_PHONES_vdslProvider", objNull];
                        if (isNull _vp || {!alive _vp} || {!(_vp getVariable ["BBUS_PHONES_powerOn", true])}) then {
                            _hasNet = false;
                        };
                    };
                    if (_gw isKindOf "bbus_phones_modem_5g") then {
                        private _mNet = _gw getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                        (["cell", _gw, objNull, _mNet] call BBUS_PHONES_fnc_pathfind) params ["_mOk"];
                        if (!_mOk) then { _hasNet = false; };
                    };
                };
            };
        };

        if (!_hasNet) exitWith {
            _obj setVariable ["BBUS_PHONES_sipStatus", "NO INTERNET ACCESS", true];
            [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
            playSound "ComputerCriticalBeep";
            ctrlSetText [9620, "STATUS: NO INTERNET ACCESS"];
        };

        ctrlSetText [9630, format ["EXT: %1 | PBX: %2", _cleanExt, _cleanPbx]];
        ["REGISTER_PBX", _cleanPbx, _cleanExt, _obj, player, _tier] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
    };
    case "TOGGLE_AUTO_ANSWER": {
        private _cur = _obj getVariable ["BBUS_PHONES_autoAnswer", false];
        private _nxt = !_cur;
        _obj setVariable ["BBUS_PHONES_autoAnswer", _nxt, true];
        ctrlSetText [9676, if (_nxt) then { "AUTO: ON" } else { "AUTO: OFF" }];
        playSound "ClickSoft";
    };
    case "CYCLE_RINGTONE": {
        if (_isAnalogue) exitWith {};
        private _rings = [["bbus_phone_pbx_ringtone", "PBX"], ["bbus_phone_cell_turnMeOn", "CELL"], ["bbus_phone_altRingtone", "ALT"]];
        private _cur = _obj getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"];
        private _idx = (_rings findIf { (_x # 0) == _cur });
        private _next = _rings # ((_idx + 1) mod (count _rings));
        _next params ["_rCls", "_rLbl"];
        _obj setVariable ["BBUS_PHONES_ringtone", _rCls, true];
        ctrlSetText [9672, format ["RING: %1", _rLbl]];
        ["PLAY", _rCls] call BBUS_PHONES_fnc_previewRingtone;
    };
    case "SMS": {
        if (_tier < 2) exitWith {};
        ["OPEN", "pbx"] call BBUS_PHONES_fnc_msgUI;
    };
    case "DIAL": {
        ["CALL_OR_SEND", _arg1] call BBUS_PHONES_fnc_sipUI;
    };
    case "ANSWER": {
        if (isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull]) && {!(BBUS_PHONES_speakerCache getOrDefault [_magId, false])}) then {
            [_obj, false] call BBUS_PHONES_fnc_pickupHandsetLocal;
        };
        ["ANSWER", _callCat, _callIdSelf, _callNid, player] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "HANGUP": {
        if ((uiNamespace getVariable ["BBUS_PHONES_xferMode", ""]) != "") exitWith {
            uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
            ctrlSetText [9632, ""];
            playSound "kestrel4500_exit_button_click";
            call _syncUi;
        };
        BBUS_PHONES_statusCache set [_magId, "IDLE"];
        playSound "kestrel4500_exit_button_click";
        ["STOP", _obj] call BBUS_PHONES_fnc_worldSpeaker;
        ["HANGUP", _callCat, _callIdSelf, _callNid, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        call _syncUi;
    };
    case "TOGGLE_SPEAKER": {
        private _st = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        if (_st find "CONNECTED" != 0 && {_st find "ON HOLD" != 0}) exitWith {};
        private _sp = !(BBUS_PHONES_speakerCache getOrDefault [_magId, false]);
        BBUS_PHONES_speakerCache set [_magId, _sp];
        playSound "ClickSoft";
        private _radio = call TFAR_fnc_activeSwRadio;
        if (!isNil "_radio" && {_radio != ""} && {!isNil "TFAR_fnc_setSwSpeakers"}) then {
            [_radio, _sp] call TFAR_fnc_setSwSpeakers;
        };
        if (!isNil "_radio" && {_radio != ""} && {!isNil "TFAR_fnc_setSwSpeaker"}) then {
            [_radio, _sp] call TFAR_fnc_setSwSpeaker;
        };
        if (_sp) then {
            private _freq = _obj getVariable ["BBUS_PHONES_activeCallFreq", player getVariable ["BBUS_PHONES_activeCallFreq", ""]];
            if (_freq != "") then { ["START", _obj, _freq, 10] call BBUS_PHONES_fnc_worldSpeaker; };
        } else {
            ["STOP", _obj] call BBUS_PHONES_fnc_worldSpeaker;
        };
        call _syncUi;
    };
    case "TOGGLE_HOLD": {
        private _st = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        if (_st find "CONNECTED" != 0 && {_st find "ON HOLD" != 0}) exitWith {};
        private _h = !(BBUS_PHONES_sipHoldCache getOrDefault [_magId, false]);
        BBUS_PHONES_sipHoldCache set [_magId, _h];
        playSound "ClickSoft";
        if (_h) then {
            if (!isNil "TFAR_fnc_onSwTangentReleased") then { call TFAR_fnc_onSwTangentReleased; };
        } else {
            if (!isNil "TFAR_fnc_onSwTangentPressed") then { call TFAR_fnc_onSwTangentPressed; };
        };
        ["HOLD", _callCat, _callIdSelf, _callNid, _h] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        call _syncUi;
    };
    case "BLIND_XFER": {
        ["BLIND_XFER", "pbx", _ext, _pbxId, _arg1] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "ATTENDED_XFER": {
        ["ATTENDED_XFER", "pbx", _ext, _pbxId, _arg1] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "REFRESH_CALLS": {
        if (isNull (findDisplay 9600)) exitWith {};
        private _prevSel = lbCurSel 9644;
        private _prevList = uiNamespace getVariable ["BBUS_PHONES_sipActiveCallList", []];
        private _selCid = if (_prevSel >= 0 && {_prevSel < count _prevList}) then { (_prevList # _prevSel) # 0 } else { uiNamespace getVariable ["BBUS_PHONES_sipSelectedCallId", ""] };

        lbClear 9644;
        private _myCalls = [];
        private _restoreIdx = -1;
        private _activeFreq = _obj getVariable ["BBUS_PHONES_activeCallFreq", ""];
        {
            private _cid = _x;
            _y params ["_caller", "_callee", "_freq", "_q", "_st", ["_fCat", ""], ["_fNid", ""], ["_rt", []], ["_t0", 0], ["_tCat", ""], ["_tNid", ""], ["_calleeDisp", ""]];
            private _isMine = (_fCat == _callCat && {_fNid == _callNid} && {_caller == _callIdSelf}) || {_tCat == _callCat && {_tNid == _callNid} && {_callee == _callIdSelf}};
            if (_isMine) then {
                private _isCallerSide = (_caller == _callIdSelf && {_fCat == _callCat} && {_fNid == _callNid});
                private _peer = if (_isCallerSide) then { if (_calleeDisp != "") then { _calleeDisp } else { _callee } } else { _caller };
                private _badge = switch (_st) do {
                    case "RINGING":   { "RING" };
                    case "CONNECTED": { "ACTIVE" };
                    case "HOLD":      { "HOLD" };
                    case "DIALING":   { "DIAL" };
                    default           { _st };
                };
                private _mark = if (_activeFreq != "" && {_freq == _activeFreq} && {_st == "CONNECTED"}) then { "* " } else { "" };
                private _idx = lbAdd [9644, format ["%1[%2] %3", _mark, _badge, _peer]];
                _myCalls pushBack [_cid, _peer, _freq, _q, _st];
                if (_cid == _selCid) then { _restoreIdx = _idx; };
            };
        } forEach (missionNamespace getVariable ["BBUS_PHONES_activeCalls", createHashMap]);
        uiNamespace setVariable ["BBUS_PHONES_sipActiveCallList", _myCalls];
        if (_restoreIdx >= 0) then {
            lbSetCurSel [9644, _restoreIdx];
        } else {
            if (count _myCalls > 0) then { lbSetCurSel [9644, 0]; };
        };
        ctrlEnable [9645, count _myCalls > 0];
        ctrlEnable [9646, count _myCalls > 0];
    };
    case "SWITCH_CALL": {
        private _list = uiNamespace getVariable ["BBUS_PHONES_sipActiveCallList", []];
        if (_arg1 < 0 || {_arg1 >= count _list}) exitWith {};
        (_list # _arg1) params ["_cid", "_peer", "_freq", "_q", "_st"];
        uiNamespace setVariable ["BBUS_PHONES_sipSelectedCallId", _cid];
        uiNamespace setVariable ["BBUS_PHONES_xferMode", ""];
        BBUS_PHONES_sipHoldCache set [_magId, false];
        _obj setVariable ["BBUS_PHONES_activeCallFreq", _freq, true];
        player setVariable ["BBUS_PHONES_activeCallFreq", _freq];
        if (_st == "CONNECTED" || {_st == "HOLD"}) then {
            BBUS_PHONES_statusCache set [_magId, format ["CONNECTED (%1 %2): %3", _q, _freq, _peer]];
            ["LINK", _freq, 7, BBUS_PHONES_speakerCache getOrDefault [_magId, false], true] call BBUS_PHONES_fnc_linkPhoneRadio;
            ["SWITCH_CALL", _callCat, _callIdSelf, _callNid, _cid] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        } else {
            if (_st == "RINGING") then {
                BBUS_PHONES_statusCache set [_magId, format ["INCOMING: %1", _peer]];
                ["SWITCH_CALL", _callCat, _callIdSelf, _callNid, _cid] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
            };
        };
        playSound "ClickSoft";
        call _syncUi;
    };
    case "DROP_CALL_ID": {
        private _list = uiNamespace getVariable ["BBUS_PHONES_sipActiveCallList", []];
        if (_arg1 < 0 || {_arg1 >= count _list}) exitWith {};
        (_list # _arg1) params ["_cid"];
        ["END_CALL_ID", _callCat, _callIdSelf, _callNid, _cid] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        playSound "kestrel4500_exit_button_click";
    };
    case "CONFERENCE": {
        if (_arg1 == "") exitWith { playSound "ComputerCriticalBeep"; };
        ["CONFERENCE", "pbx", _ext, _pbxId, _arg1] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
};
