/*
 * BBUS_PHONES_fnc_pollCalls (Server)
 * Periodic active-call poller handling coverage drops, LAN/WAN reachability, device damage,
 * and 29-second DIALING / RINGING timeouts across all registries.
 */
// Active-call poller: coverage drops + 29-second timeout for DIALING / RINGING (cross-DB & SAT safe)
private _modemHasInternet = {
    params ["_m"];
    if (isNull _m || {!alive _m} || {!(_m getVariable ["BBUS_PHONES_powerOn", true])}) exitWith { false };
    if (_m isKindOf "bbus_phones_modem_vdsl") exitWith {
        private _vp = _m getVariable ["BBUS_PHONES_vdslProvider", objNull];
        (!isNull _vp && {alive _vp} && {_vp getVariable ["BBUS_PHONES_powerOn", true]})
    };
    if (_m isKindOf "bbus_phones_modem_5g") exitWith {
        private _mNet = _m getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
        ((["cell", _m, objNull, _mNet] call BBUS_PHONES_fnc_pathfind) # 0)
    };
    true
};

if (isNil "BBUS_PHONES_ipRegistry") then { BBUS_PHONES_ipRegistry = createHashMap; };
private _toDrop = [];
{
    private _callId = _x;
    _y params ["_fromId", "_toId", "_freq", "_quality", "_state", "_cat", "_netId", "_route", ["_createdAt", diag_tickTime], ["_toCat", _cat], ["_toNetId", _netId]];

    if (_state in ["DIALING", "RINGING"] && {(diag_tickTime - _createdAt) > 29}) then {
        _toDrop pushBack [_callId, _cat, _fromId, _netId, "TIMEOUT"];
    } else {
        if (_state in ["DIALING", "RINGING", "CONNECTED"]) then {
            private _fDb = switch (_cat) do {
                case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_netId, createHashMap] };
                case "pbx":  { BBUS_PHONES_pbxDatabases getOrDefault [_netId, createHashMap] };
                case "ip":   { BBUS_PHONES_ipRegistry };
                default      { BBUS_PHONES_satRegistry };
            };
            private _tDb = switch (_toCat) do {
                case "cell": { BBUS_PHONES_cellDatabases getOrDefault [_toNetId, createHashMap] };
                case "pbx":  { BBUS_PHONES_pbxDatabases getOrDefault [_toNetId, createHashMap] };
                case "ip":   { BBUS_PHONES_ipRegistry };
                default      { BBUS_PHONES_satRegistry };
            };
            private _fe = _fDb getOrDefault [_fromId, []];
            private _te = _tDb getOrDefault [_toId, []];
            private _fromObj = if !(_fe isEqualTo []) then { _fe # 1 } else { objNull };
            private _toObj   = if !(_te isEqualTo []) then { _te # 1 } else { objNull };

            // Check if any route infrastructure (tower, relay, PBX, modem) was destroyed or powered off
            private _routeDead = count (_route select { !isNull _x && {(!alive _x) || {!(_x getVariable ["BBUS_PHONES_powerOn", true])} || {_x getVariable ["BBUS_PHONES_damaged", false]}} }) > 0;
            if (_routeDead) then {
                _toDrop pushBack [_callId, _cat, _fromId, _netId, "FAILED"];
            } else {
                if (_cat == "pbx" || {_cat == "ip"}) then {
                    private _pbxOk = if (_cat == "ip") then {
                        if (_toCat == "pbx") then {
                            count ((allMissionObjects "bbus_phones_pbx_unit") select {
                                alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _toNetId}
                            }) > 0
                        } else { true }
                    } else {
                        count ((allMissionObjects "bbus_phones_pbx_unit") select {
                            alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _netId}
                        }) > 0
                    };
                    private _fromModem = if (!isNull _fromObj) then { _fromObj getVariable ["BBUS_PHONES_connectedModem", objNull] } else { objNull };
                    private _toModem   = if (!isNull _toObj)   then { _toObj getVariable ["BBUS_PHONES_connectedModem", objNull] }   else { objNull };
                    private _fromGw = if (!isNull _fromObj) then { ["GET_GATEWAY_MODEM", _fromObj] call BBUS_PHONES_fnc_routerNet } else { objNull };
                    private _toGw   = if (!isNull _toObj)   then { ["GET_GATEWAY_MODEM", _toObj]   call BBUS_PHONES_fnc_routerNet } else { objNull };
                    private _sameLanLive = (!isNull _fromObj && {!isNull _toObj} && {["SAME_LAN", _fromObj, _toObj] call BBUS_PHONES_fnc_routerNet});
                    private _modemDead = (!isNull _fromModem && {!alive _fromModem || {!(_fromModem getVariable ["BBUS_PHONES_powerOn", true])} || {_fromModem getVariable ["BBUS_PHONES_damaged", false]}})
                        || {!isNull _toModem && {!alive _toModem || {!(_toModem getVariable ["BBUS_PHONES_powerOn", true])} || {_toModem getVariable ["BBUS_PHONES_damaged", false]}}}
                        || {!_sameLanLive && {!isNull _fromGw && {!([_fromGw] call _modemHasInternet)}}}
                        || {!_sameLanLive && {!isNull _toGw && {!([_toGw] call _modemHasInternet)}}};
                    private _outOfRng = false;
                    {
                        _x params ["_pO", "_mO"];
                        if (!isNull _pO && {!isNull _mO}) then {
                            private _ct = _pO getVariable ["BBUS_PHONES_connType", ""];
                            if (_ct != "EDEN_VAR") then {
                                private _maxD = if (_ct in ["WIRELESS", "WIFI_ROUTER"]) then { 20 } else { 10 };
                                if ((_pO distance _mO) > _maxD) then { _outOfRng = true; };
                            };
                        };
                    } forEach [[_fromObj, _fromModem], [_toObj, _toModem]];
                    if (!_pbxOk || _modemDead || _outOfRng) then {
                        _toDrop pushBack [_callId, _cat, _fromId, _netId, if (_outOfRng) then { "OUT_OF_RANGE" } else { "FAILED" }];
                    };
                } else {
                    if (_cat == "sat") then {
                        // Validate the relay already assigned in _route (avoids spurious NO_RELAY drops on player/deployed sat calls)
                        private _relays = _route select { !isNull _x && {_x isKindOf "bbus_phones_sat_relay"} };
                        if (count _relays == 0) then {
                            _toDrop pushBack [_callId, _cat, _fromId, _netId, "NO_RELAY"];
                        } else {
                            private _relay = _relays # 0;
                            private _rMax = _relay getVariable ["BBUS_PHONES_relayMaxRange", getNumber (configFile >> "CfgVehicles" >> typeOf _relay >> "bbus_phones_relayRange")];
                            private _bad = (!alive _relay) || {!(_relay getVariable ["BBUS_PHONES_powerOn", true])};
                            if (!_bad && {!isNull _fromObj} && {["IS_JAMMED", "sat", getPosATL _fromObj] call BBUS_PHONES_fnc_ewSystem}) then { _bad = true; };
                            if (!_bad && {_rMax > 0} && {!isNull _fromObj} && {(_fromObj distance _relay) > _rMax}) then { _bad = true; };
                            if (!_bad && {_rMax > 0} && {!isNull _toObj} && {(_toObj distance _relay) > _rMax}) then { _bad = true; };
                            if (_bad) then {
                                _toDrop pushBack [_callId, _cat, _fromId, _netId, "FAILED"];
                            };
                        };
                    } else {
                        private _fMag = if !(_fe isEqualTo []) then { _fe # 0 } else { "" };
                        private _tMag = if !(_te isEqualTo []) then { _te # 0 } else { "" };
                        private _isPayCall = ((_fMag find "payobj_" == 0) || {_tMag find "payobj_" == 0});
                        if (_isPayCall) then {
                            private _centreOk = count ((allMissionObjects "bbus_phones_cell_datacentre") select {
                                alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _netId}
                            }) > 0;
                            if (!_centreOk) then {
                                _toDrop pushBack [_callId, _cat, _fromId, _netId, "FAILED"];
                            };
                        } else {
                            if (_toCat == "cell" && {!isNull _fromObj} && {!isNull _toObj}) then {
                                ([_cat, _fromObj, _toObj, _netId] call BBUS_PHONES_fnc_pathfind) params ["_ok", "_str", "_loss", "_r", "_reason"];
                                if (!_ok) then {
                                    _toDrop pushBack [_callId, _cat, _fromId, _netId, "FAILED"];
                                };
                            };
                        };
                    };
                };
            };
        };
    };
} forEach BBUS_PHONES_activeCalls;

{
    _x params ["_callId", "_cat", "_callerId", "_netId", "_reason"];
    ["DROP_CALL", _cat, _callerId, _netId, _reason] call BBUS_PHONES_fnc_callRouter;
    // Guarantee removal so dropped/timed-out calls can never stay stuck on listeners
    if (_callId in BBUS_PHONES_activeCalls) then {
        private _c = BBUS_PHONES_activeCalls get _callId;
        ["FREE_FREQ", _c # 2] call BBUS_PHONES_fnc_dbPhones;
        BBUS_PHONES_activeCalls deleteAt _callId;
        publicVariable "BBUS_PHONES_activeCalls";
    };
} forEach _toDrop;

// Check idle PBX desk phones: out-of-range, dead/powered-off modem, or modem lost upstream internet
{
    private _p = _x;
    if ((_p getVariable ["BBUS_PHONES_sipStatus", "NONE"]) == "REGISTERED") then {
        private _ct = _p getVariable ["BBUS_PHONES_connType", ""];
        private _m  = _p getVariable ["BBUS_PHONES_connectedModem", objNull];
        private _dropReason = false;
        if (!isNull _m) then {
            if (_ct != "EDEN_VAR") then {
                private _maxD = if (_ct in ["WIRELESS", "WIFI_ROUTER"]) then { 20 } else { 10 };
                if ((_p distance _m) > _maxD) then { _dropReason = true; };
            };
            if (!_dropReason && {!alive _m || {!(_m getVariable ["BBUS_PHONES_powerOn", true])}}) then { _dropReason = true; };
            if (!_dropReason && {!(_m isKindOf "bbus_phones_pbx_unit")}) then {
                private _pidChk = _p getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                private _lanPbxOk = count ((allMissionObjects "bbus_phones_pbx_unit") select {
                    alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _pidChk} && {["SAME_LAN", _p, _x] call BBUS_PHONES_fnc_routerNet}
                }) > 0;
                if (!_lanPbxOk) then {
                    private _gw = ["GET_GATEWAY_MODEM", _p] call BBUS_PHONES_fnc_routerNet;
                    if (!isNull _gw && {!([_gw] call _modemHasInternet)}) then { _dropReason = true; };
                };
            };
        };
        if (_dropReason) then {
            private _pid = _p getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
            private _ext = _p getVariable ["BBUS_PHONES_pbxExt", ""];
            ["UNREGISTER_PBX", _pid, _ext, _p] call BBUS_PHONES_fnc_dbPhones;
        };
    } else {
        // Auto-reregister phones that previously lost Internet once their modem/gateway recovers
        if ((_p getVariable ["BBUS_PHONES_sipStatus", "NONE"]) == "NO INTERNET ACCESS") then {
            private _pid = _p getVariable ["BBUS_PHONES_pbxId", ""];
            private _ext = _p getVariable ["BBUS_PHONES_pbxExt", ""];
            private _ct  = _p getVariable ["BBUS_PHONES_connType", ""];
            private _m   = _p getVariable ["BBUS_PHONES_connectedModem", objNull];
            if (_pid != "" && {_ext != ""} && {!isNull _m} && {alive _m} && {_m getVariable ["BBUS_PHONES_powerOn", true]}) then {
                private _inRng = (_ct == "EDEN_VAR") || {(_p distance _m) <= (if (_ct in ["WIRELESS", "WIFI_ROUTER"]) then { 20 } else { 10 })};
                private _netBack = if (_m isKindOf "bbus_phones_pbx_unit") then {
                    true
                } else {
                    private _gw = ["GET_GATEWAY_MODEM", _p] call BBUS_PHONES_fnc_routerNet;
                    (!isNull _gw && {[_gw] call _modemHasInternet})
                };
                if (_inRng && {_netBack}) then {
                    private _tier = getNumber (configFile >> "CfgVehicles" >> typeOf _p >> "bbus_phones_tier");
                    ["REGISTER_PBX", _pid, _ext, _p, objNull, _tier] call BBUS_PHONES_fnc_dbPhones;
                };
            };
        };
    };
} forEach ((allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));
