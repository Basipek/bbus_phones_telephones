/*
 * BBUS_PHONES_fnc_cellUI (Client)
 * Cell phone dialog controller with per-item persistent ammo-count _magId state.
 *
 * Params:
 *   0: _cmd     (String) — "OPEN" | "KEY" | "CLEAR" | "DIAL" | "ANSWER" | "HANGUP" |
 *                          "TOGGLE_SPEAKER" | "TOGGLE_DND" | "TOGGLE_VIBRATE" |
 *                          "OPEN_CONFIG" | "CYCLE_RINGTONE" | "APPLY_CONFIG"
 *   1: _arg1    (Any)    — Command argument (digit, target, etc.)
 *   2: _inMagId (String) — Persistent magazine ID (used on OPEN)
 *   3: _inClass (String) — Magazine classname (used on OPEN)
 */
// Cell Phone UI Controller — Per-Item persistent ammo-count magId State
params ["_cmd", ["_arg1", ""], ["_inMagId", ""], ["_inClass", ""]];

if (_cmd == "OPEN" && {_inMagId != ""}) then {
    uiNamespace setVariable ["BBUS_PHONES_activeCellMagId", _inMagId];
    uiNamespace setVariable ["BBUS_PHONES_activeCellClass", _inClass];
};

private _magId = uiNamespace getVariable ["BBUS_PHONES_activeCellMagId", ""];
private _class = uiNamespace getVariable ["BBUS_PHONES_activeCellClass", ""];
if (_magId == "" || {_class == ""}) exitWith { hintSilent "Select a cell phone from ACE Equipment -> Phones."; };

private _brand = getText (configFile >> "CfgMagazines" >> _class >> "bbus_phones_brand");
private _tier  = getNumber (configFile >> "CfgMagazines" >> _class >> "bbus_phones_tier");
private _netId = BBUS_PHONES_cellNetCache getOrDefault [_magId, "5G-Netpek"];
private _myNum = BBUS_PHONES_cellNumCache getOrDefault [_magId, ""];

switch (_cmd) do {
    case "OPEN": {
        BBUS_PHONES_unreadCache set [_magId, false];
        if (_magId find "UNREG_" == 0) then {
            ["ASSIGN_ITEM_ID", player, _class, _magId] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        } else {
            ["REGISTER_CELL", _magId, player, _netId, _tier] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
            if (_magId in BBUS_PHONES_ringtoneCache) then {
                ["SET_RINGTONE", _magId, BBUS_PHONES_ringtoneCache get _magId] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
            };
        };
        private _dlg = switch (_tier) do { case 1: {"BBUS_PHONES_CellT1_Dialog"}; case 2: {"BBUS_PHONES_CellT2_Dialog"}; case 3: {"BBUS_PHONES_CellT3_Dialog"}; default {"BBUS_PHONES_CellT4_Dialog"}; };
        createDialog _dlg;
        playSound "click";
        (["cell", player, objNull, _netId] call BBUS_PHONES_fnc_pathfind) params ["_ok", "_str"];
        ctrlSetText [9301, format ["%1 | T%2 | %3%%", toUpper _brand, _tier, _str]];
        private _dispNum = _myNum;
        if (_myNum != "") then {
            private _dcs = (allMissionObjects "bbus_phones_cell_datacentre") select { (_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _netId };
            if (count _dcs > 0) then {
                private _pf = (_dcs # 0) getVariable ["BBUS_PHONES_globalPrefix", ""];
                if (_pf != "") then { _dispNum = format ["%1-%2", _pf, _myNum]; };
            };
        };
        ctrlSetText [9302, format ["NUM: %1 | %2", if (_dispNum == "") then {"---"} else {_dispNum}, _netId]];
        ctrlSetText [9303, BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"]];
        ctrlSetText [9305, format ["DND: %1", if (BBUS_PHONES_dndCache getOrDefault [_magId, false]) then {"ON"} else {"OFF"}]];
        ctrlSetText [9306, format ["VIBRATE: %1", if (BBUS_PHONES_vibCache getOrDefault [_magId, false]) then {"ON"} else {"OFF"}]];
        private _isConn = ((BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"]) find "CONNECTED" == 0);
        if (!_isConn) then { BBUS_PHONES_speakerCache set [_magId, false]; };
        ctrlSetText [9307, format ["SPEAKER: %1", if (BBUS_PHONES_speakerCache getOrDefault [_magId, false]) then {"ON"} else {"OFF"}]];
        ctrlEnable [9307, _isConn];
        private _curR = BBUS_PHONES_ringtoneCache getOrDefault [_magId, "bbus_phone_cell_turnMeOn"];
        private _rLbl = switch (_curR) do { case "bbus_phone_pbx_ringtone": {"PBX"}; case "bbus_phone_altRingtone": {"ALT"}; default {"CELL"}; };
        ctrlSetText [9310, format ["RING: %1", _rLbl]];
        private _hist = BBUS_PHONES_cellCallHistCache getOrDefault [_magId, []];
        ctrlSetText [9308, if (count _hist == 0) then { "(none)" } else { _hist joinString "\n" }];
        private _dt0 = daytime;
        private _hh0 = floor _dt0;
        private _mm0 = floor ((_dt0 - _hh0) * 60);
        ctrlSetText [9309, format ["%1:%2", if (_hh0 < 10) then { format ["0%1", _hh0] } else { str _hh0 }, if (_mm0 < 10) then { format ["0%1", _mm0] } else { str _mm0 }]];
        [{
            params ["_args", "_pfh"];
            if (isNull (findDisplay 9300)) exitWith { [_pfh] call CBA_fnc_removePerFrameHandler; };
            private _dt = daytime;
            private _hh = floor _dt;
            private _mm = floor ((_dt - _hh) * 60);
            ctrlSetText [9309, format ["%1:%2", if (_hh < 10) then { format ["0%1", _hh] } else { str _hh }, if (_mm < 10) then { format ["0%1", _mm] } else { str _mm }]];
        }, 1, []] call CBA_fnc_addPerFrameHandler;
    };
    case "KEY": { playSound "ClickSoft"; ctrlSetText [9304, (ctrlText 9304) + _arg1]; };
    case "CLEAR": { playSound "ClickSoft"; ctrlSetText [9304, ""]; };
    case "DIAL": {
        private _curSt = BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"];
        if (_curSt find "CONNECTED" == 0 || {_curSt find "DIALING" == 0}) exitWith {};
        ["DIAL", "cell", _myNum, _netId, _arg1] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "ANSWER": {
        ["ANSWER", "cell", _myNum, _netId, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "HANGUP": {
        BBUS_PHONES_statusCache set [_magId, "IDLE"];
        playSound "kestrel4500_exit_button_click";
        ctrlSetText [9303, "IDLE"];
        ["STOP", player] call BBUS_PHONES_fnc_worldSpeaker;
        ["HANGUP", "cell", _myNum, _netId, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "TOGGLE_SPEAKER": {
        if ((BBUS_PHONES_statusCache getOrDefault [_magId, "IDLE"]) find "CONNECTED" != 0) exitWith {};
        private _sp = !(BBUS_PHONES_speakerCache getOrDefault [_magId, false]);
        BBUS_PHONES_speakerCache set [_magId, _sp];
        ctrlSetText [9307, format ["SPEAKER: %1", if (_sp) then {"ON"} else {"OFF"}]];
        private _radio = call TFAR_fnc_activeSwRadio;
        if (!isNil "_radio" && {_radio != ""} && {!isNil "TFAR_fnc_setSwSpeaker"}) then {
            [_radio, _sp] call TFAR_fnc_setSwSpeaker;
        };
        if (_sp) then {
            private _freq = player getVariable ["BBUS_PHONES_activeCallFreq", ""];
            if (_freq != "") then { ["START", player, _freq, 10] call BBUS_PHONES_fnc_worldSpeaker; };
        } else {
            ["STOP", player] call BBUS_PHONES_fnc_worldSpeaker;
        };
    };
    case "TOGGLE_DND": {
        private _v = !(BBUS_PHONES_dndCache getOrDefault [_magId, false]);
        BBUS_PHONES_dndCache set [_magId, _v];
        ctrlSetText [9305, format ["DND: %1", if (_v) then {"ON"} else {"OFF"}]];
        ["SET_FLAG", _magId, _netId, "DND", _v] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
    };
    case "TOGGLE_VIBRATE": {
        private _v = !(BBUS_PHONES_vibCache getOrDefault [_magId, false]);
        BBUS_PHONES_vibCache set [_magId, _v];
        ctrlSetText [9306, format ["VIBRATE: %1", if (_v) then {"ON"} else {"OFF"}]];
        ["SET_FLAG", _magId, _netId, "VIBRATE", _v] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
    };
    case "OPEN_CONFIG": {
        closeDialog 0;
        createDialog "BBUS_PHONES_CellConfig_Dialog";
        ctrlSetText [9351, _netId];
    };
    case "CYCLE_RINGTONE": {
        private _rings = [["bbus_phone_cell_turnMeOn", "CELL"], ["bbus_phone_altRingtone", "ALT"], ["bbus_phone_pbx_ringtone", "PBX"]];
        private _cur = BBUS_PHONES_ringtoneCache getOrDefault [_magId, "bbus_phone_cell_turnMeOn"];
        private _idx = (_rings findIf { (_x # 0) == _cur });
        private _next = _rings # ((_idx + 1) mod (count _rings));
        _next params ["_rCls", "_rLbl"];
        BBUS_PHONES_ringtoneCache set [_magId, _rCls];
        ["SET_RINGTONE", _magId, _rCls] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        ctrlSetText [9310, format ["RING: %1", _rLbl]];
        ["PLAY", _rCls] call BBUS_PHONES_fnc_previewRingtone;
    };
    case "APPLY_CONFIG": {
        BBUS_PHONES_cellNetCache set [_magId, _arg1];
        closeDialog 0;
        ["OPEN", "", _magId, _class] call BBUS_PHONES_fnc_cellUI;
    };
};
