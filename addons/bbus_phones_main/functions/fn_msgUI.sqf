/*
 * BBUS_PHONES_fnc_msgUI (Client)
 * Unified messaging dialog controller for Cell, Sat, and PBX T2+ (inbox, reader, reply, delete, compose).
 *
 * Params:
 *   0: _cmd (String) — "OPEN" | "READ" | "DELETE" | "REPLY" | "DRAFT" | "SEND" | "BACK"
 *   1: _a1  (Any)    — Category ("cell" | "sat" | "pbx") on OPEN, or message index/target
 *   2: _a2  (Any)    — Optional message text or secondary arg
 */
// Unified Message App Controller (Cell, Sat & PBX T2+) — Scrollable Inbox, Delete, Scrollable Active Viewer, Larger SMTP Editbox
params ["_cmd", ["_a1", ""], ["_a2", ""]];

if (_cmd == "OPEN" && {_a1 in ["cell", "sat", "pbx"]}) then {
    uiNamespace setVariable ["BBUS_PHONES_msgCat", _a1];
};
private _cat = uiNamespace getVariable ["BBUS_PHONES_msgCat", "cell"];
private _sipObj = uiNamespace getVariable ["BBUS_PHONES_activeSipObj", objNull];

private _magId = switch (_cat) do {
    case "pbx": { uiNamespace getVariable ["BBUS_PHONES_activeSipMagId", format ["pbxobj_%1", netId _sipObj]] };
    case "sat": { uiNamespace getVariable ["BBUS_PHONES_activeSatMagId", ""] };
    default     { uiNamespace getVariable ["BBUS_PHONES_activeCellMagId", ""] };
};

private _class = switch (_cat) do {
    case "pbx": { typeOf _sipObj };
    case "sat": { uiNamespace getVariable ["BBUS_PHONES_activeSatClass", "bbus_phones_sat_t3"] };
    default     { uiNamespace getVariable ["BBUS_PHONES_activeCellClass", "bbus_phones_cell_t1"] };
};

private _cfgRoot = if (_cat == "pbx") then { "CfgVehicles" } else { "CfgMagazines" };
private _tier  = getNumber (configFile >> _cfgRoot >> _class >> "bbus_phones_tier");
private _limit = getNumber (configFile >> _cfgRoot >> _class >> "bbus_phones_msgCharLimit");
if (_cat == "pbx" && {_tier >= 2} && {_limit <= 0}) then {
    _limit = if (_tier >= 4) then { 320 } else { 160 };
};
private _isSmtp = (_tier >= 4);

private _refreshList = {
    lbClear 9402;
    {
        _x params ["_peer", "_txt", "_type", "_dir"];
        lbAdd [9402, format ["[%1 %2] %3: %4", _dir, _type, _peer, _txt select [0, 32]]];
    } forEach (BBUS_PHONES_msgCache getOrDefault [_magId, []]);
};

switch (_cmd) do {
    case "OPEN": {
        if (_cat == "pbx" && {!isNull _sipObj}) then {
            _sipObj setVariable ["BBUS_PHONES_hasUnreadMsg", false, true];
            [_sipObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        if (_cat == "sat") then {
            private _sObj = uiNamespace getVariable ["BBUS_PHONES_activeSatObj", objNull];
            if (!isNull _sObj) then {
                _sObj setVariable ["BBUS_PHONES_hasUnreadMsg", false, true];
                [_sObj] call BBUS_PHONES_fnc_setDeviceScreen;
            };
        };
        closeDialog 0;
        createDialog "BBUS_PHONES_MsgApp_Dialog";
        playSound "click";
        private _modeName = if (_isSmtp) then { "SMTP / SMS" } else { "SMS" };
        ctrlSetText [9401, if (_limit > 0) then { format ["%1 %2 (MAX %3 CHARS)", toUpper _cat, _modeName, _limit] } else { "NO MESSAGING (T1)" }];

        // Give a bigger multi-line editbox when SMTP is supported
        private _draftCtrl = (findDisplay 9400) displayCtrl 9405;
        if (!isNull _draftCtrl) then {
            private _h = if (_isSmtp) then { 0.14 } else { 0.065 };
            _draftCtrl ctrlSetPosition [0.425, 0.57, 0.31, _h];
            _draftCtrl ctrlCommit 0;
        };
        call _refreshList;
    };
    case "READ": {
        private _msgs = BBUS_PHONES_msgCache getOrDefault [_magId, []];
        if (_a1 < 0 || {_a1 >= count _msgs}) exitWith {};
        (_msgs # _a1) params ["_peer", "_txt", "_type", "_dir"];
        uiNamespace setVariable ["BBUS_PHONES_replyTo", _peer];
        playSound "ClickSoft";
        ctrlSetText [9403, format ["%1 (%2 %3):\n%4", _peer, _dir, _type, _txt]];
    };
    case "DELETE": {
        private _msgs = BBUS_PHONES_msgCache getOrDefault [_magId, []];
        if (_a1 < 0 || {_a1 >= count _msgs}) exitWith { playSound "ComputerCriticalBeep"; };
        _msgs deleteAt _a1;
        BBUS_PHONES_msgCache set [_magId, _msgs];
        playSound "kestrel4500_exit_button_click";
        ctrlSetText [9403, "Message deleted."];
        call _refreshList;
    };
    case "REPLY": {
        playSound "ClickSoft";
        ctrlSetText [9404, uiNamespace getVariable ["BBUS_PHONES_replyTo", ""]];
        ctrlSetText [9405, ""];
    };
    case "DRAFT": {
        playSound "ClickSoft";
        ctrlSetText [9404, ""];
        ctrlSetText [9405, ""];
        ctrlSetText [9403, format ["New %1 draft (%2 char limit)", _cat, _limit]];
    };
    case "SEND": {
        if (_tier < 2 || {_limit <= 0}) exitWith {
            playSound "ComputerCriticalBeep";
            hintSilent "This phone does not support messaging.";
        };
        private _txt = _a2 select [0, _limit];
        private _sendCat = _cat;
        private _myId = switch (_cat) do {
            case "pbx": { _sipObj getVariable ["BBUS_PHONES_pbxExt", ""] };
            case "sat": { BBUS_PHONES_satIdCache getOrDefault [_magId, ""] };
            default     { BBUS_PHONES_cellNumCache getOrDefault [_magId, ""] };
        };
        private _netId = switch (_cat) do {
            case "pbx": { _sipObj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"] };
            case "sat": { "" };
            default     { BBUS_PHONES_cellNetCache getOrDefault [_magId, "5G-Netpek"] };
        };
        if (_cat == "pbx" && {(_sipObj getVariable ["BBUS_PHONES_sipStatus", "NONE"]) != "REGISTERED" || {_myId == ""} || {_netId == ""}}) then {
            private _mac = _sipObj getVariable ["BBUS_PHONES_uid", ""];
            if (_mac != "") then { _sendCat = "ip"; _myId = _mac; _netId = ""; };
        };
        ["MSG", _sendCat, _myId, _netId, [_a1, _txt]] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
        private _msgs = BBUS_PHONES_msgCache getOrDefault [_magId, []];
        _msgs = [[_a1, _txt, if (_isSmtp) then {"SMTP"} else {"SMS"}, "OUT"]] + _msgs;
        BBUS_PHONES_msgCache set [_magId, _msgs];
        ["OPEN", _cat] call BBUS_PHONES_fnc_msgUI;
    };
    case "BACK": {
        closeDialog 0;
        switch (_cat) do {
            case "pbx": { ["OPEN", _sipObj] call BBUS_PHONES_fnc_sipUI; };
            case "sat": { ["OPEN"] call BBUS_PHONES_fnc_satUI; };
            default     { ["OPEN"] call BBUS_PHONES_fnc_cellUI; };
        };
    };
};
