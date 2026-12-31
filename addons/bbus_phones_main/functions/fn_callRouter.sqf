/*
 * BBUS_PHONES_fnc_callRouter (Server)
 * Central server-side router for calls, messaging, transfers, hold, conference, and pings
 * across Cell, Sat, PBX/SIP, LAN MAC, and wired IP/landline networks.
 *
 * Params:
 *   0: _action (String) — "PING" | "DIAL" | "ANSWER" | "HOLD" | "SWITCH_CALL" | "HANGUP" | "DROP_CALL" |
 *                         "END_CALL_ID" | "BLIND_XFER" | "ATTENDED_XFER" | "COMPLETE_XFER" |
 *                         "REBOOT_PHONE" | "CONFERENCE" | "MSG"
 *   1: _cat    (String) — "cell" | "sat" | "pbx" | "ip"
 *   2: _fromId (String) — Caller number / satId / extension / MAC id
 *   3: _netId  (String) — Network ID or PBX ID (optional)
 *   4: _extra  (Any)    — Action-specific payload (target, [target, msg], caller obj, bool, etc.)
 */
params ["_action", "_cat", "_fromId", ["_netId", ""], ["_extra", ""]];
if (!isServer) exitWith {};

if (isNil "BBUS_PHONES_ipRegistry") then { BBUS_PHONES_ipRegistry = createHashMap; };
private _db = switch (_cat) do {
    case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_netId, createHashMap] };
    case "sat":  { BBUS_PHONES_satRegistry };
    case "pbx":  { BBUS_PHONES_pbxDatabases getOrDefault [_netId, createHashMap] };
    case "ip":   { BBUS_PHONES_ipRegistry };
    default      { createHashMap };
};

private _from = _db getOrDefault [_fromId, []];
if (_from isEqualTo [] && {_cat == "ip"} && {_fromId != ""}) then {
    private _ipHits = ((allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4")) select {
        alive _x && {(_x getVariable ["BBUS_PHONES_uid", ""]) == _fromId}
    };
    if (count _ipHits > 0) then {
        private _ipObj = _ipHits # 0;
        private _ipTier = getNumber (configFile >> "CfgVehicles" >> typeOf _ipObj >> "bbus_phones_tier");
        _from = [format ["pbxobj_%1", netId _ipObj], _ipObj, _ipTier, "IDLE", "", "", false, false, _ipObj];
        BBUS_PHONES_ipRegistry set [_fromId, _from];
    };
};
if (_from isEqualTo []) exitWith {};

_from params ["_fMag", "_fObj", "_fTier", "_fState", "_fFreq", "_fCallId"];
private _fPhoneObj = if (count _from > 8) then { _from # 8 } else { objNull };

switch (_action) do {
    case "PING": {
        private _toId = if (_extra isEqualType []) then { _extra # 0 } else { _extra };
        private _replyObj = if (_extra isEqualType [] && {count _extra > 1} && {!isNull (_extra # 1)}) then { _extra # 1 } else { _fObj };
        private _replyTgt = if (!isNull _replyObj && {isPlayer _replyObj}) then { _replyObj } else { 0 };
        private _to = _db getOrDefault [_toId, []];
        if (!(_to isEqualTo []) && {!isNull (_to # 1)}) then {
            ([_cat, _replyObj, _to # 1, _netId] call BBUS_PHONES_fnc_pathfind) params ["_ok", "_str"];
            ["PING_RESULT", _replyObj, _toId, format ["%1|%2 (%3%%)", _fMag, if (_ok) then {"ONLINE"} else {"UNABLE"}, _str], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _replyTgt];
        } else {
            ["PING_RESULT", _replyObj, _toId, format ["%1|OFFLINE / INVALID", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _replyTgt];
        };
    };

    case "DIAL": {
        private _toId = if (_extra isEqualType []) then { _extra # 0 } else { _extra };
        if (_extra isEqualType [] && {count _extra > 1} && {!isNull (_extra # 1)} && {isPlayer (_extra # 1)}) then {
            _fObj = _extra # 1;
            _from set [1, _fObj];
        };
        private _toCat = _cat;
        private _toNetId = _netId;
        private _toKey = _toId;
        private _callerDisplay = _fromId;
        private _calleeDisplay = _toId;
        private _to = _db getOrDefault [_toId, []];

        // Intercell routing: "<Prefix>-<Number>" jumps to the Cell Centre matching Global Prefix
        // Support MAC-<id> prefix for direct IP calls (including one-way Cell -> MAC)
        if (_toId find "MAC-" == 0) then {
            private _macRaw = _toId select [4];
            if (_cat == "ip" || {_cat == "cell"}) then {
                if (!isNil "BBUS_PHONES_ipRegistry" && {_macRaw in BBUS_PHONES_ipRegistry}) then {
                    _toId = _macRaw;
                    _toCat = "ip";
                    _toNetId = "";
                };
            };
        };
        private _dashIdx = _toId find "-";
        if (_to isEqualTo [] && {_dashIdx > 0} && {_cat == "cell" || {_cat == "pbx"}}) then {
            private _icPfx = _toId select [0, _dashIdx];
            private _icNum = _toId select [_dashIdx + 1];
            private _canIc = (_cat == "cell");
            if (_cat == "pbx") then {
                private _pbxSrc = (allMissionObjects "bbus_phones_pbx_unit") select {
                    alive _x && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _netId} && {(_x getVariable ["BBUS_PHONES_pbxCellNum", "NONE"]) != "NONE"} && {(_x getVariable ["BBUS_PHONES_pbxCellNum", ""]) != ""}
                };
                if (count _pbxSrc > 0) then {
                    _canIc = true;
                    private _pObj = _pbxSrc # 0;
                    private _pNum = _pObj getVariable ["BBUS_PHONES_pbxCellNum", ""];
                    private _pConn = _pObj getVariable ["BBUS_PHONES_connectedModem", objNull];
                    private _pNid = if (!isNull _pConn) then { _pConn getVariable ["BBUS_PHONES_netId", "5G-Netpek"] } else { "5G-Netpek" };
                    private _pDcs = (allMissionObjects "bbus_phones_cell_datacentre") select { (_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _pNid };
                    private _myPfx = if (count _pDcs > 0) then { (_pDcs # 0) getVariable ["BBUS_PHONES_globalPrefix", ""] } else { "" };
                    _callerDisplay = if (_myPfx != "") then { format ["%1-%2", _myPfx, _pNum] } else { _pNum };
                };
            };
            if (_canIc) then {
                private _tgtDcs = (allMissionObjects "bbus_phones_cell_datacentre") select {
                    alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_globalPrefix", ""]) == _icPfx}
                };
                if (count _tgtDcs > 0) then {
                    private _tNid = (_tgtDcs # 0) getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                    private _tCellDb = BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap];
                    private _icHit = _tCellDb getOrDefault [_icNum, []];
                    if (!(_icHit isEqualTo [])) then {
                        _to = _icHit; _toCat = "cell"; _toNetId = _tNid; _toKey = _icNum;
                    };
                };
            };
        };
        // Cell -> PBX with Allow Cell ON: redirect to PBX ext "s" even if the 5G modem entry already exists in cell DB
        private _didLookupNum = if (_dashIdx > 0 && {_toCat == "cell"}) then { _toId select [_dashIdx + 1] } else { _toId };
        if (_cat == "cell" && {_to isEqualTo [] || {(_to # 0) find "modem_" == 0}}) then {
            private _matchPbx = (allMissionObjects "bbus_phones_pbx_unit") select {
                alive _x && {(_x getVariable ["BBUS_PHONES_allowCellCalls", false])} && {((_x getVariable ["BBUS_PHONES_pbxCellNum", ""]) == _toId) || {(_x getVariable ["BBUS_PHONES_pbxCellNum", ""]) == _didLookupNum}}
            };
            if (count _matchPbx > 0) then {
                private _pbxTgt = _matchPbx # 0;
                private _pidTgt = _pbxTgt getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                private _pDb = BBUS_PHONES_pbxDatabases getOrDefault [_pidTgt, createHashMap];
                private _sEntry = _pDb getOrDefault ["s", []];
                if (!(_sEntry isEqualTo [])) then { _to = _sEntry; _toCat = "pbx"; _toNetId = _pidTgt; _toKey = "s"; };
            };
        };
        // SIP / PBX Internet UID lookup across T2+ SIP desk phones (registered OR unregistered IP direct)
        private _isMacCall = false;
        if ((_cat == "pbx" || {_cat == "ip"}) && {_to isEqualTo []}) then {
            private _uidHits = ((allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4")) select {
                alive _x && {(_x getVariable ["BBUS_PHONES_uid", ""]) == _toId}
            };
            if (count _uidHits > 0) then {
                _isMacCall = true;
                private _uPhone = _uidHits # 0;
                private _uPid = _uPhone getVariable ["BBUS_PHONES_pbxId", ""];
                private _uExt = _uPhone getVariable ["BBUS_PHONES_pbxExt", ""];
                private _uEntry = [];
                if (_uPid != "" && {_uExt != ""}) then {
                    private _uDb = BBUS_PHONES_pbxDatabases getOrDefault [_uPid, createHashMap];
                    _uEntry = _uDb getOrDefault [_uExt, []];
                };
                if (!(_uEntry isEqualTo [])) then {
                    _to = _uEntry; _toCat = "pbx"; _toNetId = _uPid; _toKey = _uExt;
                } else {
                    private _ipEnt = BBUS_PHONES_ipRegistry getOrDefault [_toId, []];
                    private _uTier = getNumber (configFile >> "CfgVehicles" >> typeOf _uPhone >> "bbus_phones_tier");
                    if (_ipEnt isEqualTo []) then {
                        _ipEnt = [format ["pbxobj_%1", netId _uPhone], _uPhone, _uTier, "IDLE", "", "", false, false, _uPhone];
                        BBUS_PHONES_ipRegistry set [_toId, _ipEnt];
                    } else {
                        _ipEnt set [8, _uPhone];
                        _ipEnt set [2, _uTier];
                    };
                    _to = _ipEnt; _toCat = "ip"; _toNetId = ""; _toKey = _toId;
                };
            };
        };
        // PBX MAC lookup over Internet -> rings extension "s" (works from both registered PBX and unregistered IP phones)
        if ((_cat == "pbx" || {_cat == "ip"}) && {_to isEqualTo []}) then {
            private _pbxMacHits = (allMissionObjects "bbus_phones_pbx_unit") select {
                alive _x && {(_x getVariable ["BBUS_PHONES_uid", ""]) == _toId}
            };
            if (count _pbxMacHits > 0) then {
                _isMacCall = true;
                private _mPid = (_pbxMacHits # 0) getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                private _mDb = BBUS_PHONES_pbxDatabases getOrDefault [_mPid, createHashMap];
                private _sEnt = _mDb getOrDefault ["s", []];
                if (!(_sEnt isEqualTo [])) then { _to = _sEnt; _toCat = "pbx"; _toNetId = _mPid; _toKey = "s"; };
            };
        };
        private _toPhoneChk = if (count _to > 8) then { _to # 8 } else { objNull };
        if ((!isNull _fPhoneObj && {(!alive _fPhoneObj) || {_fPhoneObj getVariable ["BBUS_PHONES_damaged", false]}}) || {!isNull _toPhoneChk && {(!alive _toPhoneChk) || {_toPhoneChk getVariable ["BBUS_PHONES_damaged", false]}}}) exitWith {
            ["NO_SIGNAL", _fObj, _toId, format ["%1|DAMAGED", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };
        if (_to isEqualTo [] || {isNull (_to # 1)} || {(_to # 3) != "IDLE"} || {(_to # 6)}) exitWith {
            ["BUSY", _fObj, _toId, format ["%1|UNAVAILABLE/DND", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };

        private _route = [];
        private _loss = 0;
        private _phoneHasInternet = {
            params ["_ph"];
            if (isNull _ph || {!alive _ph}) exitWith { false };
            private _gw = ["GET_GATEWAY_MODEM", _ph] call BBUS_PHONES_fnc_routerNet;
            if (isNull _gw || {!alive _gw} || {!(_gw getVariable ["BBUS_PHONES_powerOn", true])}) exitWith { false };
            if (_gw isKindOf "bbus_phones_modem_vdsl") exitWith {
                private _vp = _gw getVariable ["BBUS_PHONES_vdslProvider", objNull];
                (!isNull _vp && {alive _vp} && {_vp getVariable ["BBUS_PHONES_powerOn", true]})
            };
            if (_gw isKindOf "bbus_phones_modem_5g") exitWith {
                private _mNet = _gw getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                ((["cell", _gw, objNull, _mNet] call BBUS_PHONES_fnc_pathfind) # 0)
            };
            true
        };
        if (_cat == "ip") then {
            private _toPhone = if (count _to > 8) then { _to # 8 } else { objNull };
            private _sameLan = (!isNull _fPhoneObj && {!isNull _toPhone} && {["SAME_LAN", _fPhoneObj, _toPhone] call BBUS_PHONES_fnc_routerNet});
            private _ipBad = isNull _fPhoneObj || {!_sameLan && {!([_fPhoneObj] call _phoneHasInternet)}};
            {
                private _ph = _x;
                if (!isNull _ph) then {
                    if (!_sameLan) then {
                        private _gw = ["GET_GATEWAY_MODEM", _ph] call BBUS_PHONES_fnc_routerNet;
                        if (isNull _gw || {!alive _gw} || {!(_gw getVariable ["BBUS_PHONES_powerOn", true])}) then {
                            _ipBad = true;
                        } else {
                            _route pushBackUnique _gw;
                            if (_gw isKindOf "bbus_phones_modem_vdsl") then {
                                private _vp = _gw getVariable ["BBUS_PHONES_vdslProvider", objNull];
                                if (isNull _vp || {!alive _vp} || {!(_vp getVariable ["BBUS_PHONES_powerOn", true])}) then {
                                    _ipBad = true;
                                } else {
                                    _route pushBackUnique _vp;
                                };
                            };
                            if (_gw isKindOf "bbus_phones_modem_5g") then {
                                private _mNet = _gw getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                                (["cell", _gw, objNull, _mNet] call BBUS_PHONES_fnc_pathfind) params ["_mOk"];
                                if (!_mOk) then { _ipBad = true; };
                            };
                        };
                    } else {
                        private _lr = ["GET_LAN_ROOT", _ph] call BBUS_PHONES_fnc_routerNet;
                        if (!isNull _lr) then { _route pushBackUnique _lr; };
                    };
                    private _m = _ph getVariable ["BBUS_PHONES_connectedModem", objNull];
                    if (isNull _m || {!alive _m} || {!(_m getVariable ["BBUS_PHONES_powerOn", true])}) then {
                        _ipBad = true;
                    } else {
                        _route pushBackUnique _m;
                        private _ct = _ph getVariable ["BBUS_PHONES_connType", ""];
                        if (_ct != "EDEN_VAR") then {
                            private _maxD = if (_ct in ["WIRELESS", "WIFI_ROUTER"]) then { 20 } else { 10 };
                            if ((_ph distance _m) > _maxD) then { _ipBad = true; };
                        };
                    };
                };
            } forEach [_fPhoneObj, _toPhone];
            if (_ipBad) exitWith {
                ["NO_SIGNAL", _fObj, _toId, format ["%1|NO INTERNET", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
            };
            if (_toCat == "pbx") then {
                private _tPbxUnits = (allMissionObjects "bbus_phones_pbx_unit") select {
                    alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _toNetId}
                };
                if (count _tPbxUnits == 0) exitWith {
                    ["NO_SIGNAL", _fObj, _toId, format ["%1|PBX OFFLINE", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
                };
                _route pushBackUnique (_tPbxUnits # 0);
            };
        } else { if (_cat == "pbx") then {
            // Attach gateway modems (including via router chain) so 5G modems appear in _route for Cell Listeners
            private _gwFrom = ["GET_GATEWAY_MODEM", _fPhoneObj] call BBUS_PHONES_fnc_routerNet;
            if (!isNull _gwFrom) then {
                _route pushBackUnique _gwFrom;
                if (_gwFrom isKindOf "bbus_phones_modem_vdsl") then {
                    private _vp = _gwFrom getVariable ["BBUS_PHONES_vdslProvider", objNull];
                    if (isNull _vp || {!alive _vp} || {!(_vp getVariable ["BBUS_PHONES_powerOn", true])}) exitWith {
                        ["NO_SIGNAL", _fObj, _toId, format ["%1|NO INTERNET", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
                    };
                    _route pushBackUnique _vp;
                };
                if (_gwFrom isKindOf "bbus_phones_modem_5g") then {
                    private _mNet = _gwFrom getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                    (["cell", _gwFrom, objNull, _mNet] call BBUS_PHONES_fnc_pathfind) params ["_mOk"];
                    if (!_mOk || {!(_gwFrom getVariable ["BBUS_PHONES_powerOn", true])}) exitWith {
                        ["NO_SIGNAL", _fObj, _toId, format ["%1|NO INTERNET", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
                    };
                };
            };
            private _pbxUnits = (allMissionObjects "bbus_phones_pbx_unit") select {
                alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _netId}
            };
            if (count _pbxUnits == 0) exitWith {
                ["NO_SIGNAL", _fObj, _toId, format ["%1|FAILED", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
            };
            private _toPhone = if (count _to > 8) then { _to # 8 } else { objNull };
            // Allow MAC/UID calls within the same LAN even without Internet; otherwise require live gateway Internet on both sides
            if (_isMacCall) then {
                private _sameLanPbx = (!isNull _fPhoneObj && {!isNull _toPhone} && {["SAME_LAN", _fPhoneObj, _toPhone] call BBUS_PHONES_fnc_routerNet});
                if (!_sameLanPbx) then {
                    private _callerNet = (!isNull _fPhoneObj && {[_fPhoneObj] call _phoneHasInternet});
                    private _calleeNet = (!isNull _toPhone && {[_toPhone] call _phoneHasInternet});
                    if (!_callerNet || {!_calleeNet}) exitWith {
                        ["NO_SIGNAL", _fObj, _toId, format ["%1|NO INTERNET", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
                    };
                };
            };
            // Challenge live registration & modem state on both endpoints (never blindly trust cached status)
            private _modemBad = false;
            {
                if (!isNull _x) then {
                    private _m = _x getVariable ["BBUS_PHONES_connectedModem", objNull];
                    if (!isNull _m && {!alive _m}) then { _modemBad = true; };
                    if (isNull _m && {!(alive _x)} || {(_x getVariable ["BBUS_PHONES_sipStatus", "NONE"]) != "REGISTERED"}) then { _modemBad = true; };
                    if (!isNull _m && {alive _m}) then { _route pushBackUnique _m; };
                    private _gw = ["GET_GATEWAY_MODEM", _x] call BBUS_PHONES_fnc_routerNet;
                    if (!isNull _gw) then { _route pushBackUnique _gw; };
                };
            } forEach [_fPhoneObj, _toPhone];
            if (_modemBad) exitWith {
                ["NO_SIGNAL", _fObj, _toId, format ["%1|FAILED", _fMag], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
            };
            _route = [_pbxUnits # 0] + _route;
        } else {
            private _isPayCall = (_fMag find "payobj_" == 0 || {(_to # 0) find "payobj_" == 0});
            if (_isPayCall) then {
                private _centres = (allMissionObjects "bbus_phones_cell_datacentre") select { alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _netId} };
                if (count _centres > 0) then { _route = [_centres # 0]; };
                _loss = 0;
            } else {
                private _pfFrom = if (_cat == "sat" && {!isNull _fPhoneObj} && {isNull (_fObj getVariable ["BBUS_PHONES_selectedRelay", objNull])}) then { _fPhoneObj } else { _fObj };
                ([_cat, _pfFrom, _to # 1, _netId] call BBUS_PHONES_fnc_pathfind) params ["_ok", "_str", "_l", "_r", "_reason"];
                if (!_ok) exitWith {
                    ["NO_SIGNAL", _fObj, _toId, format ["%1|%2", _fMag, _reason], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
                };
                _route = _r;
                _loss = _l;
            };
        }; };

        private _callId = format ["%1_%2_%3_%4", _cat select [0,1], _fromId, _toId, round diag_tickTime];
        private _freq = ["ALLOC_FREQ", _callId] call BBUS_PHONES_fnc_dbPhones;
        if (_freq == "") exitWith {
            ["BUSY", _fObj, _toId, format ["%1|FREQ_POOL_FULL", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };
        private _q = if ((_fTier min (_to # 2)) >= 3) then { "HD" } else { "LQ" };

        _from set [3, "DIALING"]; _from set [4, _freq]; _from set [5, _callId];
        _to   set [3, "RINGING"]; _to   set [4, _freq]; _to   set [5, _callId];
        BBUS_PHONES_activeCalls set [_callId, [_fromId, _toKey, _freq, _q, "RINGING", _cat, _netId, _route, diag_tickTime, _toCat, _toNetId, _calleeDisplay]];
        publicVariable "BBUS_PHONES_activeCalls";
        ["LOG_CDR", _callerDisplay, _toId, _cat, _route, _callId] call BBUS_PHONES_fnc_dbPhones;
        ["BBUS_PHONES_CallStarted", [_callId, _callerDisplay, _toId, _cat, _toCat, _route]] call CBA_fnc_globalEvent;

        private _toPhoneObj = if (count _to > 8) then { _to # 8 } else { objNull };
        if (!isNull _fPhoneObj) then { _route pushBackUnique _fPhoneObj; };
        if (!isNull _toPhoneObj) then { _route pushBackUnique _toPhoneObj; };
        private _ringTargetNet = if (!isNull _toPhoneObj && {_toPhoneObj != (_to # 1)}) then { netId _toPhoneObj } else { "" };

        // Resolve chosen ringtone (payphone/analogue fixed to PBX tone; others customizable)
        private _defaultRing = if (_toCat == "cell" && {(_to # 0) find "payobj_" != 0}) then { "bbus_phone_cell_turnMeOn" } else { "bbus_phone_pbx_ringtone" };
        private _chosenRing = if (!isNull _toPhoneObj) then {
            _toPhoneObj getVariable ["BBUS_PHONES_ringtone", _defaultRing]
        } else {
            (missionNamespace getVariable ["BBUS_PHONES_ringtoneMap", createHashMap]) getOrDefault [_to # 0, _defaultRing]
        };

        // Live inventory check for portable cell/sat phones so dropped phones ring on the ground & don't ping old owner
        private _isPortableMag = (isNull _toPhoneObj && {(_to # 0) find "pbxobj_" != 0} && {(_to # 0) find "payobj_" != 0} && {(_to # 0) find "satobj_" != 0});
        private _ringObj = _to # 1;
        private _broadcastGround = false;
        if (_isPortableMag) then {
            private _wantAmmo = parseNumber (_to # 0);
            private _foundPlayer = objNull;
            if (_wantAmmo >= 1 && {_wantAmmo < 999}) then {
                {
                    private _p = _x;
                    if (count ((magazinesAmmo _p) select { ((_x # 1) == _wantAmmo) && {((_x # 0) find "bbus_phones_cell_" == 0) || {(_x # 0) find "bbus_phones_sat_" == 0}} }) > 0) exitWith {
                        _foundPlayer = _p;
                    };
                } forEach allPlayers;
            };
            if (!isNull _foundPlayer) then {
                _ringObj = _foundPlayer;
                _to set [1, _foundPlayer];
            } else {
                private _foundHolder = objNull;
                if (_wantAmmo >= 1 && {_wantAmmo < 999}) then {
                    {
                        if (count ((magazinesAmmoCargo _x) select { ((_x # 1) == _wantAmmo) && {((_x # 0) find "bbus_phones_cell_" == 0) || {(_x # 0) find "bbus_phones_sat_" == 0}} }) > 0) exitWith {
                            _foundHolder = _x;
                        };
                    } forEach ((allMissionObjects "GroundWeaponHolder") + (allMissionObjects "WeaponHolderSimulated"));
                };
                if (!isNull _foundHolder) then {
                    _ringObj = _foundHolder;
                    _ringTargetNet = netId _foundHolder;
                    _broadcastGround = true;
                };
            };
        };

        private _safeRingNet = if (_ringTargetNet == "") then { "NONE" } else { _ringTargetNet };
        ["DIALING", _fObj, _toId, format ["%1|%2", _fMag, _freq], _loss, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        if (_broadcastGround) then {
            ["RINGING", _ringObj, _callerDisplay, format ["%1|%2|%3|%4", _to # 0, _to # 7, _safeRingNet, _chosenRing], _loss, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", 0];
        } else {
            if (!isNull _toPhoneObj && {isNull _ringObj || {_ringObj isEqualTo _toPhoneObj}}) then {
                ["RINGING", _toPhoneObj, _callerDisplay, format ["%1|%2|%3|%4", _to # 0, _to # 7, netId _toPhoneObj, _chosenRing], _loss, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", 0];
                if (_toCat == "pbx" && {_toPhoneObj getVariable ["BBUS_PHONES_autoAnswer", false]}) then {
                    [{
                        params ["_ph", "_cId", "_tCat", "_tId", "_tNid", "_cFreq"];
                        if (isNull _ph || {!alive _ph} || {_ph getVariable ["BBUS_PHONES_damaged", false]} || {!(_ph getVariable ["BBUS_PHONES_autoAnswer", false])}) exitWith {};
                        private _ac = BBUS_PHONES_activeCalls getOrDefault [_cId, []];
                        if (_ac isEqualTo [] || {(_ac # 4) != "RINGING"}) exitWith {};
                        ["START", _ph, _cFreq, 8, false] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0];
                        ["ANSWER", _tCat, _tId, _tNid, _ph] call BBUS_PHONES_fnc_callRouter;
                    }, [_toPhoneObj, _callId, _toCat, _toKey, _toNetId, _freq], 3] call CBA_fnc_waitAndExecute;
                };
            } else {
                ["RINGING", _ringObj, _callerDisplay, format ["%1|%2|%3|%4", _to # 0, _to # 7, _safeRingNet, _chosenRing], _loss, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _ringObj];
            };
        };
    };

    case "ANSWER": {
        if (_fState != "RINGING") exitWith {};
        private _call = BBUS_PHONES_activeCalls getOrDefault [_fCallId, []];
        if (_call isEqualTo []) exitWith {};
        _call params ["_callerId", "_calleeId", "_freq", "_q", "_st", "_fCat", "_fNid", "_rt", "_t0", ["_tCat", _cat], ["_tNid", _netId], ["_calleeDisp", _calleeId]];
        if (_calleeDisp == "") then { _calleeDisp = _calleeId; };
        // Conference join: if the call is already CONNECTED and a 3rd party answers, only connect the joining party
        private _isConfJoin = (_st == "CONNECTED" && {(_fromId != _callerId) || {(_cat != _fCat) || {_netId != _fNid}}} && {(_fromId != _calleeId) || {(_cat != _tCat) || {_netId != _tNid}}});
        if (_isConfJoin) exitWith {
            if (_extra isEqualType objNull && {!isNull _extra}) then {
                _from set [1, _extra];
            };
            _from set [3, "CONNECTED"];
            if (!isNull _fPhoneObj) then {
                _fPhoneObj setVariable ["BBUS_PHONES_activeCallFreq", _freq, true];
                _fPhoneObj setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
                _fPhoneObj setVariable ["BBUS_PHONES_displayPeer", _callerId, true];
                [_fPhoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
            };
            private _jTgt = if (!isNull (_from # 1) && {isPlayer (_from # 1)}) then { _from # 1 } else { 0 };
            ["CONNECTED", _from # 1, _callerId, format ["%1|%2", _from # 0, _freq], 0, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _jTgt];
        };

        _call set [4, "CONNECTED"];
        publicVariable "BBUS_PHONES_activeCalls";
        if (isNil "BBUS_PHONES_callAnswerTs") then { BBUS_PHONES_callAnswerTs = createHashMap; };
        BBUS_PHONES_callAnswerTs set [_fCallId, time];
        ["UPDATE_CDR", _fCallId, "ACCEPTED"] call BBUS_PHONES_fnc_dbPhones;
        ["BBUS_PHONES_CallAnswered", [_fCallId, _callerId, _calleeId, _fCat, _tCat]] call CBA_fnc_globalEvent;

        private _fDb = switch (_fCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_fNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_fNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _tDb = switch (_tCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_tNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _caller = _fDb getOrDefault [_callerId, []];
        private _callee = _tDb getOrDefault [_calleeId, []];
        if (_caller isEqualTo [] || {_callee isEqualTo []}) exitWith {};
        if (_extra isEqualType objNull && {!isNull _extra}) then {
            _callee set [1, _extra];
        };
        _caller set [3, "CONNECTED"];
        _callee set [3, "CONNECTED"];

        private _callerPh = if (count _caller > 8) then { _caller # 8 } else { objNull };
        private _calleePh = if (count _callee > 8) then { _callee # 8 } else { objNull };
        if (!isNull _callerPh) then {
            _callerPh setVariable ["BBUS_PHONES_activeCallFreq", _freq, true];
            _callerPh setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
            _callerPh setVariable ["BBUS_PHONES_displayPeer", _calleeDisp, true];
            [_callerPh] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        if (!isNull _calleePh) then {
            _calleePh setVariable ["BBUS_PHONES_activeCallFreq", _freq, true];
            _calleePh setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
            _calleePh setVariable ["BBUS_PHONES_displayPeer", _callerId, true];
            [_calleePh] call BBUS_PHONES_fnc_setDeviceScreen;
        };

        private _cTgt = if (!isNull (_caller # 1) && {isPlayer (_caller # 1)}) then { _caller # 1 } else { 0 };
        private _eTgt = if (!isNull (_callee # 1) && {isPlayer (_callee # 1)}) then { _callee # 1 } else { 0 };
        ["CONNECTED", _caller # 1, _calleeDisp, format ["%1|%2", _caller # 0, _freq], 0, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _cTgt];
        ["CONNECTED", _callee # 1, _callerId, format ["%1|%2", _callee # 0, _freq], 0, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _eTgt];
    };

    case "HOLD": {
        private _isHeld = false;
        private _targetCid = _fCallId;
        if (_extra isEqualType []) then {
            _isHeld = (_extra # 0 isEqualTo true || {_extra # 0 isEqualTo "true"});
            if (count _extra > 1 && {(_extra # 1) != ""}) then { _targetCid = _extra # 1; };
        } else {
            _isHeld = (_extra isEqualTo true || {_extra isEqualTo "true"});
        };
        if (_targetCid == "") exitWith {};
        private _call = BBUS_PHONES_activeCalls getOrDefault [_targetCid, []];
        if (_call isEqualTo []) exitWith {};
        _call params ["_callerId", "_calleeId", "_freq", "_q", "_st", ["_fCat", _cat], ["_fNid", _netId], ["_rt", []], ["_t0", 0], ["_tCat", _cat], ["_tNid", _netId]];

        _call set [4, if (_isHeld) then { "HOLD" } else { "CONNECTED" }];
        publicVariable "BBUS_PHONES_activeCalls";

        if (!isNull _fPhoneObj && {_targetCid == _fCallId}) then {
            _fPhoneObj setVariable ["BBUS_PHONES_displayStatus", if (_isHeld) then { "ON HOLD" } else { "ACTIVE CALL" }, true];
            [_fPhoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };

        private _fDb = switch (_fCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_fNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_fNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _tDb = switch (_tCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_tNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _isCallerSide = (_fCat == _cat && {_fNid == _netId} && {_callerId == _fromId});
        private _peerDb = if (_isCallerSide) then { _tDb } else { _fDb };
        private _peerId = if (_isCallerSide) then { _calleeId } else { _callerId };
        private _peer = _peerDb getOrDefault [_peerId, []];
        if (!(_peer isEqualTo [])) then {
            private _peerPh = if (count _peer > 8) then { _peer # 8 } else { objNull };
            if (!isNull _peerPh) then {
                _peerPh setVariable ["BBUS_PHONES_displayStatus", if (_isHeld) then { "ON HOLD" } else { "ACTIVE CALL" }, true];
                [_peerPh] call BBUS_PHONES_fnc_setDeviceScreen;
            };
            private _pTgt = if (!isNull (_peer # 1) && {isPlayer (_peer # 1)}) then { _peer # 1 } else { 0 };
            ["HOLD_STATE", _peer # 1, _fromId, format ["%1|%2", _peer # 0, _isHeld], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _pTgt];
        };
    };

    case "SWITCH_CALL": {
        private _newCid = _extra;
        if (_newCid == "") exitWith {};
        private _newCall = BBUS_PHONES_activeCalls getOrDefault [_newCid, []];
        if (_newCall isEqualTo []) exitWith {};
        _newCall params ["_nCallerId", "_nCalleeId", "_nFreq", "_nQ", "_nSt", ["_nFCat", _cat], ["_nFNid", _netId], ["_nRt", []], ["_nT0", 0], ["_nTCat", _cat], ["_nTNid", _netId]];

        // 1. Put the previous active call on HOLD (if different from the target call)
        if (_fCallId != "" && {_fCallId != _newCid}) then {
            private _oldCall = BBUS_PHONES_activeCalls getOrDefault [_fCallId, []];
            if (!(_oldCall isEqualTo [])) then {
                _oldCall params ["_oCallerId", "_oCalleeId", "_oFreq", "_oQ", "_oSt", ["_oFCat", _cat], ["_oFNid", _netId], ["_oRt", []], ["_oT0", 0], ["_oTCat", _cat], ["_oTNid", _netId]];
                if (_oSt == "CONNECTED") then {
                    _oldCall set [4, "HOLD"];
                    private _oFDb = switch (_oFCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_oFNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_oFNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
                    private _oTDb = switch (_oTCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_oTNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_oTNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
                    private _oIsCaller = (_oFCat == _cat && {_oFNid == _netId} && {_oCallerId == _fromId});
                    private _oPeerDb = if (_oIsCaller) then { _oTDb } else { _oFDb };
                    private _oPeerId = if (_oIsCaller) then { _oCalleeId } else { _oCallerId };
                    private _oPeer = _oPeerDb getOrDefault [_oPeerId, []];
                    if (!(_oPeer isEqualTo [])) then {
                        private _oPeerPh = if (count _oPeer > 8) then { _oPeer # 8 } else { objNull };
                        if (!isNull _oPeerPh) then {
                            _oPeerPh setVariable ["BBUS_PHONES_displayStatus", "ON HOLD", true];
                            [_oPeerPh] call BBUS_PHONES_fnc_setDeviceScreen;
                        };
                        private _oPTgt = if (!isNull (_oPeer # 1) && {isPlayer (_oPeer # 1)}) then { _oPeer # 1 } else { 0 };
                        ["HOLD_STATE", _oPeer # 1, _fromId, format ["%1|%2", _oPeer # 0, true], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _oPTgt];
                    };
                };
            };
        };

        // 2. Point this extension's DB entry to the newly selected call (preserve RINGING state!)
        private _nCalleeDisp = if (count _newCall > 11 && {(_newCall # 11) != ""}) then { _newCall # 11 } else { _nCalleeId };
        private _nFDb = switch (_nFCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_nFNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_nFNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _nTDb = switch (_nTCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_nTNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_nTNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _nIsCaller = (_nFCat == _cat && {_nFNid == _netId} && {_nCallerId == _fromId});
        private _nPeerDb = if (_nIsCaller) then { _nTDb } else { _nFDb };
        private _nPeerId = if (_nIsCaller) then { _nCalleeId } else { _nCallerId };
        private _nPeerDisp = if (_nIsCaller) then { _nCalleeDisp } else { _nCallerId };
        private _nPeer = _nPeerDb getOrDefault [_nPeerId, []];

        if (_nSt == "RINGING") then {
            _from set [3, "RINGING"];
            _from set [4, _nFreq];
            _from set [5, _newCid];
            publicVariable "BBUS_PHONES_activeCalls";
            if (!isNull _fPhoneObj) then {
                _fPhoneObj setVariable ["BBUS_PHONES_displayStatus", "INCOMING", true];
                _fPhoneObj setVariable ["BBUS_PHONES_displayPeer", _nPeerDisp, true];
                [_fPhoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
            };
        } else {
            _from set [3, "CONNECTED"];
            _from set [4, _nFreq];
            _from set [5, _newCid];
            _newCall set [4, "CONNECTED"];
            publicVariable "BBUS_PHONES_activeCalls";

            if (!isNull _fPhoneObj) then {
                _fPhoneObj setVariable ["BBUS_PHONES_activeCallFreq", _nFreq, true];
                _fPhoneObj setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
                _fPhoneObj setVariable ["BBUS_PHONES_displayPeer", _nPeerDisp, true];
                [_fPhoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
            };

            // 3. Resume the selected peer and confirm CONNECTED on the switching phone
            if (!(_nPeer isEqualTo [])) then {
                private _nPeerPh = if (count _nPeer > 8) then { _nPeer # 8 } else { objNull };
                if (!isNull _nPeerPh) then {
                    _nPeerPh setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
                    [_nPeerPh] call BBUS_PHONES_fnc_setDeviceScreen;
                };
                private _nPTgt = if (!isNull (_nPeer # 1) && {isPlayer (_nPeer # 1)}) then { _nPeer # 1 } else { 0 };
                ["HOLD_STATE", _nPeer # 1, _fromId, format ["%1|%2", _nPeer # 0, false], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _nPTgt];
            };
            private _swTgt = if (!isNull _fObj && {isPlayer _fObj}) then { _fObj } else { 0 };
            ["CONNECTED", _fObj, _nPeerDisp, format ["%1|%2", _fMag, _nFreq], 0, _nQ] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _swTgt];
        };
    };

    case "HANGUP";
    case "DROP_CALL";
    case "END_CALL_ID": {
        private _cid = if (_action == "END_CALL_ID") then { _extra } else { _fCallId };
        if (_cid == "") exitWith {};
        private _call = BBUS_PHONES_activeCalls getOrDefault [_cid, []];
        if (_call isEqualTo []) exitWith {};
        _call params ["_callerId", "_calleeId", "_freq", "_q", "_st", ["_fCat", _cat], ["_fNid", _netId], ["_rt", []], ["_t0", 0], ["_tCat", _cat], ["_tNid", _netId]];
        private _evt = if (_action == "DROP_CALL") then { "SIGNAL_LOST" } else { "ENDED" };
        private _endPayload = _extra;
        if (_st in ["DIALING", "RINGING"]) then {
            if (_action == "HANGUP") then {
                ["UPDATE_CDR", _cid, "DECLINED"] call BBUS_PHONES_fnc_dbPhones;
                _endPayload = "DECLINED";
            } else {
                ["UPDATE_CDR", _cid, "UNANSWERED"] call BBUS_PHONES_fnc_dbPhones;
            };
        } else {
            if (_st == "CONNECTED") then {
                ["UPDATE_CDR", _cid, "DURATION"] call BBUS_PHONES_fnc_dbPhones;
            };
        };
        private _ansTs = if (!isNil "BBUS_PHONES_callAnswerTs") then { BBUS_PHONES_callAnswerTs getOrDefault [_cid, 0] } else { 0 };
        if (!isNil "BBUS_PHONES_callAnswerTs") then { BBUS_PHONES_callAnswerTs deleteAt _cid; };
        private _callDur = if (_ansTs > 0) then { round ((time - _ansTs) max 0) } else { if (_t0 > 0) then { round ((diag_tickTime - _t0) max 0) } else { 0 } };
        private _towerRngLog = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
        {
            private _lis = _x;
            if (alive _lis && {_lis getVariable ["BBUS_PHONES_powerOn", false]}) then {
                private _lBat = [_lis] call BBUS_PHONES_fnc_updateListenerBattery;
                if (_lBat > 0 && {_lis getVariable ["BBUS_PHONES_powerOn", false]}) then {
                    private _lBand = getText (configFile >> "CfgVehicles" >> typeOf _lis >> "bbus_phones_listenBand");
                    private _lRng = (getNumber (configFile >> "CfgVehicles" >> typeOf _lis >> "bbus_phones_listenRange")) max _towerRngLog;
                    private _bandOk = (_lBand == "rf") || {_lBand == _fCat} || {_lBand == _tCat} || {(_lBand == "cell" && {_fCat == "pbx" && {count (_rt select { !isNull _x && {_x isKindOf "bbus_phones_modem_5g"} }) > 0}})};
                    if (_bandOk) then {
                        private _hit = _rt select { !isNull _x && {(_lis distance _x) <= _lRng} };
                        if (count _hit > 0) then {
                            private _brg = round (_lis getDir (_hit # 0));
                            private _cLog = +(_lis getVariable ["BBUS_PHONES_callLog", []]);
                            _cLog = [[time, _callerId, _calleeId, _fCat, _q, _brg, _callDur]] + _cLog;
                            if (count _cLog > 30) then { _cLog deleteAt (count _cLog - 1); };
                            _lis setVariable ["BBUS_PHONES_callLog", _cLog, true];
                        };
                    };
                };
            };
        } forEach ((allMissionObjects "bbus_phones_listener_cell") + (allMissionObjects "bbus_phones_listener_sat") + (allMissionObjects "bbus_phones_listener_rf"));
        private _fDb = switch (_fCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_fNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_fNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _tDb = switch (_tCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_tNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };

        {
            _x params ["_sideDb", "_sideId"];
            private _e = _sideDb getOrDefault [_sideId, []];
            if !(_e isEqualTo []) then {
                if ((_e # 5) == _cid || {(_e # 5) == ""}) then {
                    _e set [3, "IDLE"]; _e set [4, ""]; _e set [5, ""];
                };
                if (!isNull (_e # 1)) then {
                    [_evt, _e # 1, "", format ["%1|%2", _e # 0, _endPayload], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _e # 1];
                };
            };
        } forEach [[_fDb, _callerId], [_tDb, _calleeId]];

        ["FREE_FREQ", _freq] call BBUS_PHONES_fnc_dbPhones;
        ["BBUS_PHONES_CallEnded", [_cid, _callerId, _calleeId, _fCat, _tCat, _action]] call CBA_fnc_globalEvent;
        BBUS_PHONES_activeCalls deleteAt _cid;
        publicVariable "BBUS_PHONES_activeCalls";
    };

    case "BLIND_XFER": {
        if (_fCallId == "" || {_cat != "pbx"}) exitWith {};
        private _call = BBUS_PHONES_activeCalls getOrDefault [_fCallId, []];
        if (_call isEqualTo []) exitWith {};
        private _targetExt = _extra;
        if (_targetExt == "" || {_targetExt == _fromId}) exitWith {
            ["NOTICE", _fObj, _targetExt, format ["%1|Transfer failed: invalid target", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };
        private _tgt = _db getOrDefault [_targetExt, []];
        if (_tgt isEqualTo [] || {isNull (_tgt # 1)} || {(_tgt # 3) != "IDLE"}) exitWith {
            ["NOTICE", _fObj, _targetExt, format ["%1|Transfer failed: %2 unavailable", _fMag, _targetExt], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };
        _call params ["_callerId", "_calleeId", "_freq", "_q", "_st", ["_fCat", _cat], ["_fNid", _netId], ["_route", []], ["_t0", 0], ["_tCat", _cat], ["_tNid", _netId]];
        private _fDb = switch (_fCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_fNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_fNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _tDb = switch (_tCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_tNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };

        // Cross-DB safe: preserve remote peer (even if it is an Intercell caller hitting ext "s"!)
        private _isCallerSide = (_fCat == _cat && {_fNid == _netId} && {_callerId == _fromId});
        private _peerDb  = if (_isCallerSide) then { _tDb } else { _fDb };
        private _peerId  = if (_isCallerSide) then { _calleeId } else { _callerId };
        private _peerCat = if (_isCallerSide) then { _tCat } else { _fCat };
        private _peerNid = if (_isCallerSide) then { _tNid } else { _fNid };
        private _peer = _peerDb getOrDefault [_peerId, []];
        if (_peer isEqualTo []) exitWith {
            ["NOTICE", _fObj, _targetExt, format ["%1|Transfer failed: peer lost", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };

        _from set [3, "IDLE"]; _from set [4, ""]; _from set [5, ""];
        _tgt  set [3, "RINGING"]; _tgt set [4, _freq]; _tgt set [5, _fCallId];
        private _tgtPh = if (count _tgt > 8) then { _tgt # 8 } else { objNull };
        if (!isNull _tgtPh) then { _route pushBackUnique _tgtPh; };
        BBUS_PHONES_activeCalls set [_fCallId, [_peerId, _targetExt, _freq, _q, "RINGING", _peerCat, _peerNid, _route, _t0, "pbx", _netId]];
        publicVariable "BBUS_PHONES_activeCalls";

        private _rn = if (!isNull _tgtPh && {_tgtPh != (_tgt # 1)}) then { netId _tgtPh } else { "" };
        if (!isNull _fPhoneObj) then {
            _fPhoneObj setVariable ["BBUS_PHONES_activeCallFreq", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_displayStatus", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_displayPeer", "", true];
            [_fPhoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        ["ENDED", _fObj, "", format ["%1|TRANSFERRED", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        // Clear any hold banner on the remote peer while ringing the new desk
        private _peerPh = if (count _peer > 8) then { _peer # 8 } else { objNull };
        if (!isNull _peerPh) then {
            _peerPh setVariable ["BBUS_PHONES_displayStatus", "TRANSFERRING", true];
            [_peerPh] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        private _pTgt = if (!isNull (_peer # 1) && {isPlayer (_peer # 1)}) then { _peer # 1 } else { 0 };
        ["HOLD_STATE", _peer # 1, _targetExt, format ["%1|%2", _peer # 0, false], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _pTgt];

        private _tgtRingBx = if (!isNull _tgtPh) then { _tgtPh getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"] } else { "bbus_phone_pbx_ringtone" };
        private _safeRnBx = if (_rn == "") then { "NONE" } else { _rn };
        if (!isNull _tgtPh && {isNull (_tgt # 1) || {!(isPlayer (_tgt # 1))}}) then {
            ["RINGING", _tgtPh, _peerId, format ["%1|%2|%3|%4", _tgt # 0, false, netId _tgtPh, _tgtRingBx], 0, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", 0];
        } else {
            ["RINGING", _tgt # 1, _peerId, format ["%1|%2|%3|%4", _tgt # 0, false, _safeRnBx, _tgtRingBx], 0, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _tgt # 1];
        };
    };

    case "ATTENDED_XFER": {
        // True 2-leg warm transfer:
        //  1) Holds remote peer safely on original call & frequency (private from consult).
        //  2) Opens a separate consultation call on a new frequency between operator & target desk.
        //  3) Target desk can ANSWER normally to talk privately with operator; operator then
        //     presses COMPLETE XFER (or HANGUP) to bridge remote peer & target directly.
        if (_fCallId == "" || {_cat != "pbx"}) exitWith {};
        private _origCid = _fCallId;
        private _call = BBUS_PHONES_activeCalls getOrDefault [_origCid, []];
        if (_call isEqualTo []) exitWith {};
        private _targetExt = _extra;
        if (_targetExt == "" || {_targetExt == _fromId}) exitWith {
            ["NOTICE", _fObj, _targetExt, format ["%1|Transfer failed: invalid target", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };
        private _tgt = _db getOrDefault [_targetExt, []];
        if (_tgt isEqualTo [] || {isNull (_tgt # 1)} || {(_tgt # 3) != "IDLE"}) exitWith {
            ["NOTICE", _fObj, _targetExt, format ["%1|Transfer failed: %2 unavailable", _fMag, _targetExt], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };
        _call params ["_callerId", "_calleeId", "_origFreq", "_q", "_st", ["_fCat", _cat], ["_fNid", _netId], ["_route", []], ["_t0", 0], ["_tCat", _cat], ["_tNid", _netId], ["_calleeDisp", _calleeId]];

        // Allocate a dedicated consultation frequency so the held peer CANNOT hear the briefing
        private _consultCid = format ["xfer_%1_%2_%3", _fromId, _targetExt, round diag_tickTime];
        private _consultFreq = ["ALLOC_FREQ", _consultCid] call BBUS_PHONES_fnc_dbPhones;
        if (_consultFreq == "") exitWith {
            ["NOTICE", _fObj, _targetExt, format ["%1|Transfer failed: freq pool full", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };

        // Hold original call & notify remote peer
        _call set [4, "HOLD"];
        private _fDb = switch (_fCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_fNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_fNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _tDb = switch (_tCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_tNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _isCallerSide = (_fCat == _cat && {_fNid == _netId} && {_callerId == _fromId});
        private _peerDb = if (_isCallerSide) then { _tDb } else { _fDb };
        private _peerId = if (_isCallerSide) then { _calleeId } else { _callerId };
        private _peer = _peerDb getOrDefault [_peerId, []];
        if (!(_peer isEqualTo [])) then {
            private _peerPh = if (count _peer > 8) then { _peer # 8 } else { objNull };
            if (!isNull _peerPh) then {
                _peerPh setVariable ["BBUS_PHONES_displayStatus", "ON HOLD", true];
                [_peerPh] call BBUS_PHONES_fnc_setDeviceScreen;
            };
            private _pTgt = if (!isNull (_peer # 1) && {isPlayer (_peer # 1)}) then { _peer # 1 } else { 0 };
            ["HOLD_STATE", _peer # 1, _fromId, format ["%1|%2", _peer # 0, true], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _pTgt];
        };

        // Create real consultation call between operator (_fromId) and target (_targetExt)
        private _consultQ = if ((_fTier min (_tgt # 2)) >= 3) then { "HD" } else { "LQ" };
        private _tgtPhone = if (count _tgt > 8) then { _tgt # 8 } else { objNull };
        private _cRoute = [];
        if (!isNull _fPhoneObj) then { _cRoute pushBackUnique _fPhoneObj; };
        if (!isNull _tgtPhone) then { _cRoute pushBackUnique _tgtPhone; };

        _from set [3, "DIALING"]; _from set [4, _consultFreq]; _from set [5, _consultCid];
        _tgt  set [3, "RINGING"]; _tgt  set [4, _consultFreq]; _tgt  set [5, _consultCid];
        BBUS_PHONES_activeCalls set [_consultCid, [_fromId, _targetExt, _consultFreq, _consultQ, "RINGING", "pbx", _netId, _cRoute, diag_tickTime, "pbx", _netId, _targetExt, _origCid]];
        publicVariable "BBUS_PHONES_activeCalls";

        if (!isNull _fPhoneObj) then {
            _fPhoneObj setVariable ["BBUS_PHONES_pendingXferOrigCid", _origCid, true];
            _fPhoneObj setVariable ["BBUS_PHONES_pendingXferConsultCid", _consultCid, true];
        };

        ["DIALING", _fObj, _targetExt, format ["%1|%2", _fMag, _consultFreq], 0, _consultQ] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        private _ringNet = if (!isNull _tgtPhone && {_tgtPhone != (_tgt # 1)}) then { netId _tgtPhone } else { "" };
        private _tgtRingAx = if (!isNull _tgtPhone) then { _tgtPhone getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"] } else { "bbus_phone_pbx_ringtone" };
        private _safeRnAx = if (_ringNet == "") then { "NONE" } else { _ringNet };
        if (!isNull _tgtPhone && {isNull (_tgt # 1) || {!(isPlayer (_tgt # 1))}}) then {
            ["RINGING", _tgtPhone, _fromId, format ["%1|%2|%3|%4", _tgt # 0, false, netId _tgtPhone, _tgtRingAx], 0, _consultQ] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", 0];
        } else {
            ["RINGING", _tgt # 1, _fromId, format ["%1|%2|%3|%4", _tgt # 0, false, _safeRnAx, _tgtRingAx], 0, _consultQ] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _tgt # 1];
        };
        ["NOTICE", _fObj, _targetExt, format ["%1|Consulting %2 (peer on hold)", _fMag, _targetExt], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
    };

    case "COMPLETE_XFER": {
        // Bridges held remote peer (_origCid) directly to the consulted target desk on _origFreq
        if (_cat != "pbx") exitWith {};
        private _consultCid = _fCallId;
        private _consultCall = BBUS_PHONES_activeCalls getOrDefault [_consultCid, []];
        if (_consultCall isEqualTo [] || {count _consultCall < 13}) exitWith {};
        private _origCid = _consultCall # 12;
        private _origCall = BBUS_PHONES_activeCalls getOrDefault [_origCid, []];
        if (_origCall isEqualTo []) exitWith {};

        _origCall params ["_oCallerId", "_oCalleeId", "_oFreq", "_oQ", "_oSt", ["_oFCat", "pbx"], ["_oFNid", _netId], ["_oRoute", []], ["_oT0", 0], ["_oTCat", "pbx"], ["_oTNid", _netId]];
        private _targetExt = _consultCall # 1;
        private _consultFreq = _consultCall # 2;

        private _oFDb = switch (_oFCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_oFNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_oFNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _oTDb = switch (_oTCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_oTNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_oTNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
        private _isCallerSide = (_oFCat == _cat && {_oFNid == _netId} && {_oCallerId == _fromId});
        private _peerDb  = if (_isCallerSide) then { _oTDb } else { _oFDb };
        private _peerId  = if (_isCallerSide) then { _oCalleeId } else { _oCallerId };
        private _peerCat = if (_isCallerSide) then { _oTCat } else { _oFCat };
        private _peerNid = if (_isCallerSide) then { _oTNid } else { _oFNid };
        private _peer = _peerDb getOrDefault [_peerId, []];
        private _tgt = _db getOrDefault [_targetExt, []];
        if (_peer isEqualTo [] || {_tgt isEqualTo []}) exitWith {};

        // Clean up consultation leg & disconnect operator
        ["FREE_FREQ", _consultFreq] call BBUS_PHONES_fnc_dbPhones;
        BBUS_PHONES_activeCalls deleteAt _consultCid;
        _from set [3, "IDLE"]; _from set [4, ""]; _from set [5, ""];
        if (!isNull _fPhoneObj) then {
            _fPhoneObj setVariable ["BBUS_PHONES_pendingXferOrigCid", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_pendingXferConsultCid", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_activeCallFreq", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_displayStatus", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_displayPeer", "", true];
            [_fPhoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        ["ENDED", _fObj, "", format ["%1|TRANSFERRED", _fMag], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];

        // Bridge remote peer and target directly on _oFreq
        private _tgtPh = if (count _tgt > 8) then { _tgt # 8 } else { objNull };
        if (!isNull _tgtPh) then { _oRoute pushBackUnique _tgtPh; };
        _tgt set [3, "CONNECTED"]; _tgt set [4, _oFreq]; _tgt set [5, _origCid];
        BBUS_PHONES_activeCalls set [_origCid, [_peerId, _targetExt, _oFreq, _oQ, "CONNECTED", _peerCat, _peerNid, _oRoute, _oT0, "pbx", _netId, _targetExt]];
        publicVariable "BBUS_PHONES_activeCalls";

        private _peerPh = if (count _peer > 8) then { _peer # 8 } else { objNull };
        if (!isNull _peerPh) then {
            _peerPh setVariable ["BBUS_PHONES_activeCallFreq", _oFreq, true];
            _peerPh setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
            _peerPh setVariable ["BBUS_PHONES_displayPeer", _targetExt, true];
            [_peerPh] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        if (!isNull _tgtPh) then {
            _tgtPh setVariable ["BBUS_PHONES_activeCallFreq", _oFreq, true];
            _tgtPh setVariable ["BBUS_PHONES_displayStatus", "ACTIVE CALL", true];
            _tgtPh setVariable ["BBUS_PHONES_displayPeer", _peerId, true];
            [_tgtPh] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        private _pTgt = if (!isNull (_peer # 1) && {isPlayer (_peer # 1)}) then { _peer # 1 } else { 0 };
        private _tTgt = if (!isNull (_tgt # 1) && {isPlayer (_tgt # 1)}) then { _tgt # 1 } else { 0 };
        ["HOLD_STATE", _peer # 1, _targetExt, format ["%1|%2", _peer # 0, false], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _pTgt];
        ["CONNECTED", _peer # 1, _targetExt, format ["%1|%2", _peer # 0, _oFreq], 0, _oQ] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _pTgt];
        ["CONNECTED", _tgt # 1, _peerId, format ["%1|%2", _tgt # 0, _oFreq], 0, _oQ] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _tTgt];
    };

    case "REBOOT_PHONE": {
        if (_cat != "pbx") exitWith {};
        private _toDel = [];
        {
            private _cid = _x;
            _y params ["_callerId", "_calleeId", "_freq", "_q", "_st", ["_fCat", ""], ["_fNid", ""], ["_rt", []], ["_t0", 0], ["_tCat", ""], ["_tNid", ""]];
            if ((_fCat == "pbx" && {_fNid == _netId} && {_callerId == _fromId}) || {_tCat == "pbx" && {_tNid == _netId} && {_calleeId == _fromId}}) then {
                ["FREE_FREQ", _freq] call BBUS_PHONES_fnc_dbPhones;
                private _fDb = switch (_fCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_fNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_fNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
                private _tDb = switch (_tCat) do { case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap] }; case "sat": { BBUS_PHONES_satRegistry }; case "pbx": { BBUS_PHONES_pbxDatabases getOrDefault [_tNid, createHashMap] }; case "ip": { BBUS_PHONES_ipRegistry }; default { _db }; };
                {
                    _x params ["_sDb", "_sId"];
                    private _e = _sDb getOrDefault [_sId, []];
                    if !(_e isEqualTo []) then {
                        if ((_e # 5) == _cid) then { _e set [3, "IDLE"]; _e set [4, ""]; _e set [5, ""]; };
                        if (!isNull (_e # 1)) then {
                            private _et = if (isPlayer (_e # 1)) then { _e # 1 } else { 0 };
                            ["ENDED", _e # 1, "", format ["%1|REBOOT", _e # 0], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _et];
                        };
                    };
                } forEach [[_fDb, _callerId], [_tDb, _calleeId]];
                _toDel pushBack _cid;
            };
        } forEach (missionNamespace getVariable ["BBUS_PHONES_activeCalls", createHashMap]);
        { BBUS_PHONES_activeCalls deleteAt _x; } forEach _toDel;
        _from set [3, "IDLE"]; _from set [4, ""]; _from set [5, ""];
        if (!isNull _fPhoneObj) then {
            _fPhoneObj setVariable ["BBUS_PHONES_activeCallFreq", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_displayStatus", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_displayPeer", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_pendingXferOrigCid", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_pendingXferConsultCid", "", true];
            _fPhoneObj setVariable ["BBUS_PHONES_speakerOn", false, true];
            [_fPhoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        publicVariable "BBUS_PHONES_activeCalls";
    };

    case "CONFERENCE": {
        if (_fCallId == "" || {_cat != "pbx"}) exitWith {};
        private _call = BBUS_PHONES_activeCalls getOrDefault [_fCallId, []];
        if (_call isEqualTo []) exitWith {};
        private _targetExt = _extra;
        private _tgt = _db getOrDefault [_targetExt, []];
        if (_tgt isEqualTo [] || {isNull (_tgt # 1)} || {(_tgt # 3) != "IDLE"} || {(_tgt # 6)}) exitWith {
            ["NOTICE", _fObj, _targetExt, format ["%1|Conference failed: %2 unavailable", _fMag, _targetExt], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
        };
        _call params ["_callerId", "_calleeId", "_freq", "_q"];
        // Ring target onto the conference frequency without interrupting the active call
        _tgt set [3, "RINGING"]; _tgt set [4, _freq]; _tgt set [5, _fCallId];
        private _tgtPh = if (count _tgt > 8) then { _tgt # 8 } else { objNull };
        private _tgtRing = if (!isNull _tgtPh) then {
            _tgtPh getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"]
        } else {
            (missionNamespace getVariable ["BBUS_PHONES_ringtoneMap", createHashMap]) getOrDefault [_tgt # 0, "bbus_phone_pbx_ringtone"]
        };
        private _cNet = if (!isNull _tgtPh && {_tgtPh != (_tgt # 1)}) then { netId _tgtPh } else { "NONE" };
        if (!isNull _tgtPh && {isNull (_tgt # 1) || {(_tgt # 1) isEqualTo _tgtPh}}) then {
            ["RINGING", _tgtPh, _fromId, format ["%1|%2|%3|%4", _tgt # 0, _tgt # 7, netId _tgtPh, _tgtRing], 0, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", 0];
        } else {
            ["RINGING", _tgt # 1, _fromId, format ["%1|%2|%3|%4", _tgt # 0, _tgt # 7, _cNet, _tgtRing], 0, _q] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _tgt # 1];
        };
        ["NOTICE", _fObj, _targetExt, format ["%1|Dialing %2 into conference...", _fMag, _targetExt], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _fObj];
    };

    case "MSG": {
        _extra params ["_toId", "_text"];
        if (_fTier < 2) exitWith {};
        private _callerDisplay = _fromId;
        private _to = _db getOrDefault [_toId, []];

        // Intercell SMS routing: "<Prefix>-<Number>" jumps to the Cell Centre matching Global Prefix
        private _dashIdx = _toId find "-";
        if (_to isEqualTo [] && {_dashIdx > 0} && {_cat == "cell" || {_cat == "pbx"}}) then {
            private _icPfx = _toId select [0, _dashIdx];
            private _icNum = _toId select [_dashIdx + 1];
            private _canIc = (_cat == "cell");
            if (_cat == "pbx") then {
                private _pbxSrc = (allMissionObjects "bbus_phones_pbx_unit") select {
                    alive _x && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _netId} && {(_x getVariable ["BBUS_PHONES_pbxCellNum", "NONE"]) != "NONE"} && {(_x getVariable ["BBUS_PHONES_pbxCellNum", ""]) != ""}
                };
                if (count _pbxSrc > 0) then {
                    _canIc = true;
                    private _pObj = _pbxSrc # 0;
                    private _pNum = _pObj getVariable ["BBUS_PHONES_pbxCellNum", ""];
                    private _pConn = _pObj getVariable ["BBUS_PHONES_connectedModem", objNull];
                    private _pNid = if (!isNull _pConn) then { _pConn getVariable ["BBUS_PHONES_netId", "5G-Netpek"] } else { "5G-Netpek" };
                    private _pDcs = (allMissionObjects "bbus_phones_cell_datacentre") select { (_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _pNid };
                    private _myPfx = if (count _pDcs > 0) then { (_pDcs # 0) getVariable ["BBUS_PHONES_globalPrefix", ""] } else { "" };
                    _callerDisplay = if (_myPfx != "") then { format ["%1-%2", _myPfx, _pNum] } else { _pNum };
                };
            };
            if (_canIc) then {
                private _tgtDcs = (allMissionObjects "bbus_phones_cell_datacentre") select {
                    alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_globalPrefix", ""]) == _icPfx}
                };
                if (count _tgtDcs > 0) then {
                    private _tNid = (_tgtDcs # 0) getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                    private _tCellDb = BBUS_PHONES_cellDatabases getOrDefault [_tNid, createHashMap];
                    private _icHit = _tCellDb getOrDefault [_icNum, []];
                    if (!(_icHit isEqualTo [])) then { _to = _icHit; };
                };
            };
        };

        // Cell -> PBX with Allow Cell ON: route SMS/SMTP to PBX ext "s" even if the 5G modem entry already exists in cell DB
        private _didLookupNum = if (_dashIdx > 0) then { _toId select [_dashIdx + 1] } else { _toId };
        if (_cat == "cell" && {_to isEqualTo [] || {(_to # 0) find "modem_" == 0}}) then {
            private _matchPbx = (allMissionObjects "bbus_phones_pbx_unit") select {
                alive _x && {(_x getVariable ["BBUS_PHONES_allowCellCalls", false])} && {((_x getVariable ["BBUS_PHONES_pbxCellNum", ""]) == _toId) || {(_x getVariable ["BBUS_PHONES_pbxCellNum", ""]) == _didLookupNum}}
            };
            if (count _matchPbx > 0) then {
                private _pbxTgt = _matchPbx # 0;
                private _pidTgt = _pbxTgt getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                private _pDb = BBUS_PHONES_pbxDatabases getOrDefault [_pidTgt, createHashMap];
                private _sEntry = _pDb getOrDefault ["s", []];
                if (!(_sEntry isEqualTo [])) then { _to = _sEntry; };
            };
        };

        // SIP / IP MAC lookup across T2+ desk phones (registered OR unregistered IP direct)
        private _toIsUnregIp = false;
        if ((_cat == "pbx" || {_cat == "ip"}) && {_to isEqualTo []}) then {
            private _uidHits = ((allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4")) select {
                alive _x && {(_x getVariable ["BBUS_PHONES_uid", ""]) == _toId}
            };
            if (count _uidHits > 0) then {
                private _uPhone = _uidHits # 0;
                private _uPid = _uPhone getVariable ["BBUS_PHONES_pbxId", ""];
                private _uExt = _uPhone getVariable ["BBUS_PHONES_pbxExt", ""];
                private _uEntry = [];
                if (_uPid != "" && {_uExt != ""}) then {
                    private _uDb = BBUS_PHONES_pbxDatabases getOrDefault [_uPid, createHashMap];
                    _uEntry = _uDb getOrDefault [_uExt, []];
                };
                if (!(_uEntry isEqualTo [])) then {
                    _to = _uEntry;
                } else {
                    private _ipEnt = BBUS_PHONES_ipRegistry getOrDefault [_toId, []];
                    private _uTier = getNumber (configFile >> "CfgVehicles" >> typeOf _uPhone >> "bbus_phones_tier");
                    if (_ipEnt isEqualTo []) then {
                        _ipEnt = [format ["pbxobj_%1", netId _uPhone], _uPhone, _uTier, "IDLE", "", "", false, false, _uPhone];
                        BBUS_PHONES_ipRegistry set [_toId, _ipEnt];
                    } else {
                        _ipEnt set [8, _uPhone];
                        _ipEnt set [2, _uTier];
                    };
                    _to = _ipEnt;
                    _toIsUnregIp = true;
                };
            };
        };

        // PBX MAC lookup over Internet -> route message to extension "s"
        if ((_cat == "pbx" || {_cat == "ip"}) && {_to isEqualTo []}) then {
            private _pbxMacHits = (allMissionObjects "bbus_phones_pbx_unit") select {
                alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_uid", ""]) == _toId}
            };
            if (count _pbxMacHits > 0) then {
                private _mPid = (_pbxMacHits # 0) getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                private _mDb = BBUS_PHONES_pbxDatabases getOrDefault [_mPid, createHashMap];
                private _sEnt = _mDb getOrDefault ["s", []];
                if (!(_sEnt isEqualTo [])) then { _to = _sEnt; };
            };
        };

        // Verify live Internet access for unregistered IP sender / recipient
        if (_cat == "ip" || {_toIsUnregIp}) then {
            private _chkList = [];
            if (_cat == "ip" && {!isNull _fPhoneObj}) then { _chkList pushBack _fPhoneObj; };
            if (_toIsUnregIp && {!(_to isEqualTo [])} && {count _to > 8} && {!isNull (_to # 8)}) then { _chkList pushBack (_to # 8); };
            private _ipBad = false;
            {
                private _gw = ["GET_GATEWAY_MODEM", _x] call BBUS_PHONES_fnc_routerNet;
                if (isNull _gw || {!alive _gw} || {!(_gw getVariable ["BBUS_PHONES_powerOn", true])}) then {
                    _ipBad = true;
                } else {
                    if (_gw isKindOf "bbus_phones_modem_vdsl") then {
                        private _vp = _gw getVariable ["BBUS_PHONES_vdslProvider", objNull];
                        if (isNull _vp || {!alive _vp} || {!(_vp getVariable ["BBUS_PHONES_powerOn", true])}) then { _ipBad = true; };
                    };
                    if (_gw isKindOf "bbus_phones_modem_5g") then {
                        private _mNet = _gw getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                        (["cell", _gw, objNull, _mNet] call BBUS_PHONES_fnc_pathfind) params ["_mOk"];
                        if (!_mOk) then { _ipBad = true; };
                    };
                };
            } forEach _chkList;
            if (_ipBad) exitWith {};
        };

        if (_to isEqualTo []) exitWith {};
        private _type = if (_fTier >= 4) then { "SMTP" } else { "SMS" };
        ["STORE_MSG", _fMag, _toId, _text, _type, "OUT"] call BBUS_PHONES_fnc_dbPhones;
        ["STORE_MSG", _to # 0, _callerDisplay, _text, _type, "IN"] call BBUS_PHONES_fnc_dbPhones;
        ["BBUS_PHONES_MsgSent", [_callerDisplay, _toId, _text, _type, _cat]] call CBA_fnc_globalEvent;
        private _msgPhoneObj = if (count _to > 8) then { _to # 8 } else { objNull };
        if (!isNull _msgPhoneObj && {(_to # 0) find "pbxobj_" == 0}) then {
            ["MSG_RX", _msgPhoneObj, _callerDisplay, format ["%1|%2", _to # 0, _text], 0, _type] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", 0];
        } else {
            if (!isNull (_to # 1)) then {
                private _msgTgt = if (isPlayer (_to # 1)) then { _to # 1 } else { 0 };
                ["MSG_RX", _to # 1, _callerDisplay, format ["%1|%2", _to # 0, _text], 0, _type] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _msgTgt];
            };
        };
        private _smsQ = if (_fTier >= 3) then { "HD" } else { "LQ" };
        private _smsEntry = [_callerDisplay, _toId, _text, _type, _smsQ, _cat, _fObj, diag_tickTime];
        private _towerRngSms = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
        {
            private _lis = _x;
            if (alive _lis && {_lis getVariable ["BBUS_PHONES_powerOn", false]}) then {
                private _lBat = [_lis] call BBUS_PHONES_fnc_updateListenerBattery;
                if (_lBat > 0 && {_lis getVariable ["BBUS_PHONES_powerOn", false]}) then {
                    private _lBand = getText (configFile >> "CfgVehicles" >> typeOf _lis >> "bbus_phones_listenBand");
                    private _lRng = (getNumber (configFile >> "CfgVehicles" >> typeOf _lis >> "bbus_phones_listenRange")) max _towerRngSms;
                    if (_lBand == _cat && {!isNull _fObj} && {(_lis distance _fObj) <= _lRng}) then {
                        private _sLog = +(_lis getVariable ["BBUS_PHONES_capturedSms", []]);
                        _sLog = [_smsEntry] + _sLog;
                        if (count _sLog > 20) then { _sLog deleteAt (count _sLog - 1); };
                        _lis setVariable ["BBUS_PHONES_capturedSms", _sLog, true];
                    };
                };
            };
        } forEach ((allMissionObjects "bbus_phones_listener_cell") + (allMissionObjects "bbus_phones_listener_sat"));
    };
};
