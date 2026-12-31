/*
 * BBUS_PHONES_fnc_pbxUI (Client)
 * PBX unit configuration dialog controller (NETWORK, PBX, CALLS tabs + analogue extension modal).
 *
 * Params:
 *   0: _cmd  (String) — "OPEN" | "TAB" | "REFRESH_NET" | "DISCONNECT_MODEM" | "CONNECT_MODEM" |
 *                       "TOGGLE_CELL" | "SAVE_PBX_ID" | "OPEN_EXT_MODAL" | "CLOSE_EXT_MODAL" |
 *                       "SAVE_ANALOGUE_EXT" | "TAP_CALL" | "STOP_TAP" | "STOP_CALL" | "XFER_CALL"
 *   1: _arg1 (Any)    — PBX object on OPEN, or command argument
 *   2: _arg2 (Any)    — Optional secondary argument
 */
// Custom Unified PBX Configuration UI Controller (NETWORK, PBX, CALLS tabs + Analogue Ext Modal)
params ["_cmd", ["_arg1", ""], ["_arg2", ""]];

private _obj = uiNamespace getVariable ["BBUS_PHONES_activePbxObj", objNull];
if (_cmd == "OPEN" && {_arg1 isEqualType objNull}) then {
    _obj = _arg1;
    uiNamespace setVariable ["BBUS_PHONES_activePbxObj", _obj];
};
if (isNull _obj && {_cmd != "STOP_TAP"}) exitWith {};

private _showModal = {
    params ["_vis"];
    { ctrlShow [_x, _vis]; } forEach [9990, 9991, 9992, 9993, 9994];
};

private _showTab = {
    params ["_tab"];
    private _isNet   = (_tab == "NETWORK");
    private _isPbx   = (_tab == "PBX");
    private _isCalls = (_tab == "CALLS");
    { ctrlShow [_x, _isNet]; }   forEach [9950, 9951, 9952, 9953, 9954, 9955, 9956, 9957, 9958];
    { ctrlShow [_x, _isPbx]; }   forEach [9960, 9961, 9962, 9963, 9964, 9965];
    { ctrlShow [_x, _isCalls]; } forEach [9970, 9971, 9972, 9973, 9974, 9975, 9976];
    [false] call _showModal;
};

private _refreshNet = {
    private _uid = _obj getVariable ["BBUS_PHONES_uid", "---"];
    private _cNum = _obj getVariable ["BBUS_PHONES_pbxCellNum", "NONE"];
    if (_cNum != "NONE" && {_cNum != ""}) then {
        private _cm = _obj getVariable ["BBUS_PHONES_connectedModem", objNull];
        private _cnid = if (!isNull _cm) then { _cm getVariable ["BBUS_PHONES_netId", "5G-Netpek"] } else { "5G-Netpek" };
        private _dcs = (allMissionObjects "bbus_phones_cell_datacentre") select { (_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _cnid };
        if (count _dcs > 0) then {
            private _pf = (_dcs # 0) getVariable ["BBUS_PHONES_globalPrefix", ""];
            if (_pf != "") then { _cNum = format ["%1-%2", _pf, _cNum]; };
        };
    };
    ctrlSetText [9950, format ["PBX UID: %1  |  CELL NUM: %2", _uid, _cNum]];

    private _conn = _obj getVariable ["BBUS_PHONES_connectedModem", objNull];
    private _cType = _obj getVariable ["BBUS_PHONES_connType", "NONE"];
    if (isNull _conn || {!alive _conn}) then {
        ctrlSetText [9951, "CONNECTED: NONE (no internet)"];
        ctrlEnable [9954, false];
    } else {
        private _brand = getText (configFile >> "CfgVehicles" >> typeOf _conn >> "bbus_phones_brand");
        private _mType = getText (configFile >> "CfgVehicles" >> typeOf _conn >> "bbus_phones_modemType");
        ctrlSetText [9951, format ["CONNECTED: %1 %2 (%3, %4m)", _brand, _mType, _cType, round (_obj distance _conn)]];
        private _is5g = (_conn isKindOf "bbus_phones_modem_5g");
        ctrlEnable [9954, _is5g];
        (findDisplay 9940 displayCtrl 9954) cbSetChecked (_is5g && {_obj getVariable ["BBUS_PHONES_allowCellCalls", false]});
    };

    lbClear 9953;
    private _list = [];
    private _syncedObjs = synchronizedObjects _obj;
    private _chainNodes = ["GET_CHAIN_NODES", _obj] call BBUS_PHONES_fnc_routerNet;

    {
        if (alive _x) then {
            private _d = _obj distance _x;
            private _isSync = (_x in _syncedObjs);
            private _inChain = (_x in _chainNodes);
            private _mType = getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_modemType");
            private _brand = getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_brand");
            if (_isSync || {_inChain} || {_d <= 20}) then {
                private _mode = if (_isSync) then { "SYNCED" } else { if (_inChain && {_d > 20}) then { "ROUTER_CHAIN" } else { "WIFI_20m" } };
                _list pushBack [_x, _mode];
                lbAdd [9953, format ["%1 %2 | %3 | %4m", _brand, _mType, _mode, round _d]];
            };
        };
    } forEach ((allMissionObjects "bbus_phones_modem_5g") + (allMissionObjects "bbus_phones_modem_vdsl"));
    uiNamespace setVariable ["BBUS_PHONES_pbxModemList", _list];
};

private _refreshPbx = {
    private _pid = _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
    ctrlSetText [9961, _pid];
    lbClear 9964;
    private _devs = [];
    {
        private _isAnalogue = (_x isKindOf "bbus_phones_phone_analogue");
        private _pPid = _x getVariable ["BBUS_PHONES_pbxId", ""];
        private _syncedHere = (_obj in (synchronizedObjects _x)) || {_x in (synchronizedObjects _obj)};
        private _connHere = ((_x getVariable ["BBUS_PHONES_connectedModem", objNull]) isEqualTo _obj);
        if (_pPid == _pid || {_syncedHere} || {_connHere}) then {
            private _ext = _x getVariable ["BBUS_PHONES_pbxExt", "---"];
            private _tier = getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_tier");
            private _link = _x getVariable ["BBUS_PHONES_connType", if (_syncedHere) then {"SYNCED"} else {"NET"}];
            _devs pushBack [_x, _isAnalogue];
            if (_isAnalogue) then {
                lbAdd [9964, format ["%1 - Analogue - %2", _ext, _link]];
            } else {
                lbAdd [9964, format ["%1 - SIP - T%2 - %3", _ext, _tier, _link]];
            };
        };
    } forEach (
        (allMissionObjects "bbus_phones_phone_analogue") +
        (allMissionObjects "bbus_phones_phone_sip_t2") +
        (allMissionObjects "bbus_phones_phone_sip_t3") +
        (allMissionObjects "bbus_phones_phone_sip_t4")
    );
    uiNamespace setVariable ["BBUS_PHONES_pbxDevList", _devs];
};

private _refreshCalls = {
    private _pid = _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
    lbClear 9971;
    private _calls = [];
    if (!isNil "BBUS_PHONES_activeCalls") then {
        {
            _y params ["_fromId", "_toId", "_freq", "_q", "_st", "_cat", "_nid"];
            if (_nid == _pid) then {
                _calls pushBack [_x, _fromId, _toId, _freq, _q, _cat, _nid];
                lbAdd [9971, format ["%1 <-> %2 [%3] (%4)", _fromId, _toId, _q, _st]];
            };
        } forEach BBUS_PHONES_activeCalls;
    };
    uiNamespace setVariable ["BBUS_PHONES_pbxCallsList", _calls];
    if (count _calls == 0) then { lbAdd [9971, "(no active calls)"]; };
};

switch (_cmd) do {
    case "OPEN": {
        createDialog "BBUS_PHONES_PbxConfig_Dialog";
        playSound "click";
        ctrlSetText [9941, format ["UNIFIED PBX — %1", _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]]];
        call _refreshNet;
        call _refreshPbx;
        call _refreshCalls;
        ["NETWORK"] call _showTab;
    };
    case "TAB": {
        playSound "ClickSoft";
        [_arg1] call _showTab;
        if (_arg1 == "NETWORK") then { call _refreshNet; };
        if (_arg1 == "PBX") then { call _refreshPbx; };
        if (_arg1 == "CALLS") then { call _refreshCalls; };
    };
    case "REFRESH_NET": {
        playSound "ClickSoft";
        call _refreshNet;
    };
    case "DISCONNECT_MODEM": {
        private _conn = _obj getVariable ["BBUS_PHONES_connectedModem", objNull];
        if (!isNull _conn && {_conn isKindOf "bbus_phones_modem_5g"}) then {
            ["SET_PBX_CELL_MODEM", _obj, _conn, false] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        };
        _obj setVariable ["BBUS_PHONES_connectedModem", objNull, true];
        _obj setVariable ["BBUS_PHONES_connType", "", true];
        _obj setVariable ["BBUS_PHONES_allowCellCalls", false, true];
        _obj setVariable ["BBUS_PHONES_pbxCellNum", "NONE", true];
        playSound "kestrel4500_exit_button_click";
        call _refreshNet;
    };
    case "CONNECT_MODEM": {
        private _list = uiNamespace getVariable ["BBUS_PHONES_pbxModemList", []];
        if (_arg1 < 0 || {_arg1 >= count _list}) exitWith { ctrlSetText [9951, "SELECT A MODEM FIRST"]; };
        (_list # _arg1) params ["_modem", "_mode"];
        _obj setVariable ["BBUS_PHONES_connectedModem", _modem, true];
        _obj setVariable ["BBUS_PHONES_connType", _mode, true];
        if (_modem isKindOf "bbus_phones_modem_5g") then {
            private _allow = _obj getVariable ["BBUS_PHONES_allowCellCalls", false];
            ["SET_PBX_CELL_MODEM", _obj, _modem, _allow] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        } else {
            _obj setVariable ["BBUS_PHONES_allowCellCalls", false, true];
            _obj setVariable ["BBUS_PHONES_pbxCellNum", "NONE", true];
        };
        playSound "ComputerInit1";
        call _refreshNet;
    };
    case "TOGGLE_CELL": {
        private _conn = _obj getVariable ["BBUS_PHONES_connectedModem", objNull];
        if (isNull _conn || {!(_conn isKindOf "bbus_phones_modem_5g")}) exitWith {};
        _obj setVariable ["BBUS_PHONES_allowCellCalls", _arg1, true];
        ["SET_PBX_CELL_MODEM", _obj, _conn, _arg1] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        playSound "click";
        [{ call _refreshNet; }, [], 0.3] call CBA_fnc_waitAndExecute;
    };
    case "SAVE_PBX_ID": {
        private _newId = _arg1;
        if (_newId == "") exitWith {};
        _obj setVariable ["BBUS_PHONES_pbxId", _newId, true];
        ctrlSetText [9941, format ["UNIFIED PBX — %1", _newId]];
        playSound "ComputerInit1";
        call _refreshPbx;
    };
    case "OPEN_EXT_MODAL": {
        private _devs = uiNamespace getVariable ["BBUS_PHONES_pbxDevList", []];
        if (_arg1 < 0 || {_arg1 >= count _devs}) exitWith {};
        (_devs # _arg1) params ["_dev", "_isAna"];
        if (!_isAna) exitWith { hintSilent "Only Analogue phone extensions are edited from the PBX."; };
        uiNamespace setVariable ["BBUS_PHONES_pbxModalPhone", _dev];
        ctrlSetText [9992, _dev getVariable ["BBUS_PHONES_pbxExt", ""]];
        [true] call _showModal;
    };
    case "CLOSE_EXT_MODAL": {
        [false] call _showModal;
    };
    case "SAVE_ANALOGUE_EXT": {
        private _dev = uiNamespace getVariable ["BBUS_PHONES_pbxModalPhone", objNull];
        if (isNull _dev || {_arg1 == ""}) exitWith { [false] call _showModal; };
        private _pid = _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
        _dev setVariable ["BBUS_PHONES_pbxExt", _arg1, true];
        _dev setVariable ["BBUS_PHONES_pbxId", _pid, true];
        private _tier = getNumber (configFile >> "CfgVehicles" >> typeOf _dev >> "bbus_phones_tier");
        ["REGISTER_PBX", _pid, _arg1, _dev, objNull, _tier] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        [_dev] call BBUS_PHONES_fnc_setDeviceScreen;
        playSound "ComputerInit1";
        [false] call _showModal;
        call _refreshPbx;
    };
    case "TAP_CALL": {
        private _calls = uiNamespace getVariable ["BBUS_PHONES_pbxCallsList", []];
        if (_arg1 < 0 || {_arg1 >= count _calls}) exitWith { ctrlSetText [9972, "SELECT A CALL"]; };
        (_calls # _arg1) params ["_cid", "_f", "_t", "_freq"];
        ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
        ["LINK", _freq, 8, false, false] call BBUS_PHONES_fnc_linkPhoneRadio;
        player setVariable ["BBUS_PHONES_pbxTapActive", true];
        playSound "ComputerInit2";
        ctrlSetText [9972, format ["TAPPED: %1 <-> %2", _f, _t]];
    };
    case "STOP_TAP": {
        if (player getVariable ["BBUS_PHONES_pbxTapActive", false]) then {
            player setVariable ["BBUS_PHONES_pbxTapActive", false];
            ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
        };
    };
    case "STOP_CALL": {
        private _calls = uiNamespace getVariable ["BBUS_PHONES_pbxCallsList", []];
        if (_arg1 < 0 || {_arg1 >= count _calls}) exitWith { ctrlSetText [9972, "SELECT A CALL"]; };
        (_calls # _arg1) params ["_cid", "_f", "_t", "_freq", "_q", "_cat", "_nid"];
        ["HANGUP", _cat, _f, _nid, "PBX_ADMIN_STOP"] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        playSound "kestrel4500_exit_button_click";
        ctrlSetText [9972, format ["STOPPED: %1 <-> %2", _f, _t]];
        [{ call _refreshCalls; }, [], 0.3] call CBA_fnc_waitAndExecute;
    };
    case "XFER_CALL": {
        private _calls = uiNamespace getVariable ["BBUS_PHONES_pbxCallsList", []];
        if (_arg1 < 0 || {_arg1 >= count _calls}) exitWith { ctrlSetText [9972, "SELECT A CALL"]; };
        private _target = _arg2;
        if (_target == "") exitWith { ctrlSetText [9972, "ENTER TARGET EXT/NUM"]; };
        (_calls # _arg1) params ["_cid", "_f", "_t", "_freq", "_q", "_cat", "_nid"];
        ["ATTENDED_XFER", _cat, _f, _nid, _target] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        playSound "ComputerInit1";
        ctrlSetText [9972, format ["RINGING %1 (XFER %2 -> %3)", _target, _f, _t]];
    };
};
