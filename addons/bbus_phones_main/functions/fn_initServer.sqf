/*
 * BBUS_PHONES_fnc_initServer (Server)
 * Initializes server-side network databases, placed towers/centres/relays/PBXs/modems,
 * map markers, active call poller, and cleanup routines on mission start.
 */
// Server-side per-Cell-Centre DBs, Sat DB, Unified PBX DBs, Jammer defaults, active call poller & cleanup
if (!isServer) exitWith {};

BBUS_PHONES_cellTowers      = [];
BBUS_PHONES_cellDataCentres = [];
BBUS_PHONES_satRelays       = [];
BBUS_PHONES_pbxUnits        = [];

BBUS_PHONES_cellDatabases   = createHashMap; // netId -> HashMap(number -> entry)
BBUS_PHONES_satRegistry     = createHashMap; // satId -> [magId, ownerObj, tier, state, freq, callId, dnd, vibrate, phoneObj]
BBUS_PHONES_pbxDatabases    = createHashMap; // pbxId -> HashMap(ext -> entry)
BBUS_PHONES_phoneMeta       = createHashMap;
BBUS_PHONES_ringtoneMap     = createHashMap; // magId -> [netId, lastNumber, dnd, vibrate, contactsHM, messagesArr, satId]
BBUS_PHONES_activeCalls     = createHashMap; // callId -> [fromKey, toKey, freq, quality, state, cat, netId, route, createdAt]
publicVariable "BBUS_PHONES_activeCalls";
BBUS_PHONES_usedFreqs       = createHashMap; // freqStr -> callId
BBUS_PHONES_cdrLog          = [];
BBUS_PHONES_nextItemId      = 1;

// Initialize placed Cell Centres with default "5G-Netpek"
{
    private _netId = _x getVariable ["BBUS_PHONES_netId", getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_defaultNetId")];
    if (_netId == "") then { _netId = "5G-Netpek"; };
    _x setVariable ["BBUS_PHONES_netId", _netId, true];
    _x setVariable ["BBUS_PHONES_powerOn", _x getVariable ["BBUS_PHONES_powerOn", true], true];
    private _pfx = _x getVariable ["BBUS_PHONES_globalPrefix", ""];
    if (_pfx == "") then {
        private _pfN = floor random 100;
        _pfx = if (_pfN < 10) then { format ["0%1", _pfN] } else { str _pfN };
    };
    _x setVariable ["BBUS_PHONES_globalPrefix", _pfx, true];
    BBUS_PHONES_cellDataCentres pushBack _x;
    if !(_netId in BBUS_PHONES_cellDatabases) then {
        BBUS_PHONES_cellDatabases set [_netId, createHashMap];
    };
} forEach (allMissionObjects "bbus_phones_cell_datacentre");

// Initialize placed Cell Towers
{
    private _netId = _x getVariable ["BBUS_PHONES_netId", getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_defaultNetId")];
    if (_netId == "") then { _netId = "5G-Netpek"; };
    _x setVariable ["BBUS_PHONES_netId", _netId, true];
    _x setVariable ["BBUS_PHONES_powerOn", _x getVariable ["BBUS_PHONES_powerOn", true], true];
    if (_x getVariable ["BBUS_PHONES_markOnMap", true]) then {
        private _mk = createMarker [format ["bbus_tower_%1", netId _x], getPosATL _x];
        _mk setMarkerType "loc_Transmitter";
        _mk setMarkerColor "ColorCIV";
        _mk setMarkerSize [1, 1];
    };
    BBUS_PHONES_cellTowers pushBack _x;
} forEach (allMissionObjects "bbus_phones_cell_tower");

// Initialize Street Payphones (default "5G-Netpek", reconfigurable only via module)
{
    private _netId = _x getVariable ["BBUS_PHONES_netId", getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_defaultNetId")];
    if (_netId == "") then { _netId = "5G-Netpek"; };
    _x setVariable ["BBUS_PHONES_netId", _netId, true];
    if !(_netId in BBUS_PHONES_cellDatabases) then {
        BBUS_PHONES_cellDatabases set [_netId, createHashMap];
    };
    if (_x getVariable ["BBUS_PHONES_markOnMap", true]) then {
        private _mk = createMarker [format ["bbus_pay_%1", netId _x], getPosATL _x];
        _mk setMarkerType "loc_talk";
        _mk setMarkerColor "ColorCIV";
        _mk setMarkerSize [0.67, 0.67];
    };
} forEach (allMissionObjects "bbus_phones_payphone");

// Initialize Satellite Relays
{
    private _rid = _x getVariable ["BBUS_PHONES_relayId", format ["SAT-RELAY-%1", _forEachIndex + 1]];
    _x setVariable ["BBUS_PHONES_relayId", _rid, true];
    _x setVariable ["BBUS_PHONES_relayMaxRange", _x getVariable ["BBUS_PHONES_relayMaxRange", 0], true];
    BBUS_PHONES_satRelays pushBack _x;
} forEach (allMissionObjects "bbus_phones_sat_relay");

// Initialize Unified PBX Units
{
    private _pbxId = _x getVariable ["BBUS_PHONES_pbxId", getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_defaultNetId")];
    if (_pbxId == "") then { _pbxId = "PBX-MAIN"; };
    _x setVariable ["BBUS_PHONES_pbxId", _pbxId, true];
    _x setVariable ["BBUS_PHONES_powerOn", _x getVariable ["BBUS_PHONES_powerOn", true], true];
    if ((_x getVariable ["BBUS_PHONES_uid", ""]) == "") then {
        _x setVariable ["BBUS_PHONES_uid", format ["P%1", 1000 + floor random 8999], true];
    };
    BBUS_PHONES_pbxUnits pushBack _x;
    if !(_pbxId in BBUS_PHONES_pbxDatabases) then {
        BBUS_PHONES_pbxDatabases set [_pbxId, createHashMap];
    };
} forEach (allMissionObjects "bbus_phones_pbx_unit");

// Auto-connect Eden-synced PBX / analogue phones to their synced PBX or Modem after Eden syncs settle,
// then register with the Eden PBX ID (SIP) or auto-register (analogue).
[{ time > 1.0 }, {
    // Apply Eden-assigned Router Target / Master variable names FIRST so phones can resolve through routers
    {
        private _tVar = _x getVariable ["BBUS_PHONES_routerTargetVar", ""];
        private _mVar = _x getVariable ["BBUS_PHONES_routerMasterVar", ""];
        if (_tVar != "") then {
            private _tObj = missionNamespace getVariable [_tVar, objNull];
            if (!isNull _tObj) then { ["SET_TARGET", _x, _tObj] call BBUS_PHONES_fnc_routerNet; };
        } else {
            if (_mVar != "") then {
                private _mObj = missionNamespace getVariable [_mVar, objNull];
                if (!isNull _mObj) then { ["SET_MASTER", _x, _mObj] call BBUS_PHONES_fnc_routerNet; };
            };
        };
    } forEach (allMissionObjects "bbus_phones_router");

    private _allInfra = (allMissionObjects "bbus_phones_pbx_unit") + (allMissionObjects "bbus_phones_modem_5g") + (allMissionObjects "bbus_phones_modem_vdsl") + (allMissionObjects "bbus_phones_router");
    private _allPhones = (allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4");

    {
        private _phone = _x;
        private _target = objNull;
        private _connType = "";

        // 1) Explicit Eden Network Target (Var Name) override
        private _mv = _phone getVariable ["BBUS_PHONES_connectedModemVar", ""];
        if (_mv != "") then {
            private _mo = missionNamespace getVariable [_mv, objNull];
            if (!isNull _mo && {alive _mo}) then {
                _target = _mo;
                _connType = "EDEN_VAR";
            };
        };

        if (!isNull _target) then {
            private _resolved = if (_target isKindOf "bbus_phones_router") then {
                ["RESOLVE_TARGET", _target] call BBUS_PHONES_fnc_routerNet
            } else {
                _target
            };
            private _isPbxLink = (!isNull _resolved && {_resolved isKindOf "bbus_phones_pbx_unit"});
            _phone setVariable ["BBUS_PHONES_connectedModem", _target, true];
            _phone setVariable ["BBUS_PHONES_connType", _connType, true];

            private _tier = getNumber (configFile >> "CfgVehicles" >> typeOf _phone >> "bbus_phones_tier");
            private _isAnalogue = (_phone isKindOf "bbus_phones_phone_analogue");
            private _ext = _phone getVariable ["BBUS_PHONES_pbxExt", ""];
            if (_ext != "") then { _phone setVariable ["BBUS_PHONES_edenExt", _ext, true]; };
            private _ok = false;

            if (_isAnalogue) then {
                private _pid = if (_isPbxLink) then { _resolved getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"] } else { _phone getVariable ["BBUS_PHONES_pbxId", ""] };
                if (_isPbxLink || {_pid != ""}) then {
                    if (_pid == "") then { _pid = "PBX-MAIN"; };
                    if (_ext == "") then {
                        _ext = format ["A%1", 100 + floor random 899];
                        _phone setVariable ["BBUS_PHONES_pbxExt", _ext, true];
                    };
                    _phone setVariable ["BBUS_PHONES_pbxId", _pid, true];
                    _ok = ["REGISTER_PBX", _pid, _ext, _phone, objNull, _tier] call BBUS_PHONES_fnc_dbPhones;
                };
            } else {
                private _pid = _phone getVariable ["BBUS_PHONES_pbxId", ""];
                if (_pid == "") then {
                    _pid = if (_isPbxLink) then { _resolved getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"] } else { "PBX-MAIN" };
                };
                if (_pid != "" && {_ext != ""}) then {
                    _phone setVariable ["BBUS_PHONES_pbxId", _pid, true];
                    _ok = ["REGISTER_PBX", _pid, _ext, _phone, objNull, _tier] call BBUS_PHONES_fnc_dbPhones;
                };
            };
            [_phone] call BBUS_PHONES_fnc_setDeviceScreen;
            diag_log format ["[BBUS] Auto-connected %1 (%2) -> %3 (%4, via %5) ext=%6 pbx=%7 ok=%8", _phone, typeOf _phone, _target, typeOf _target, _connType, _ext, _phone getVariable ["BBUS_PHONES_pbxId", ""], _ok];
        };
    } forEach _allPhones;

    // Auto-register Eden-placed payphones with an Eden-assigned number
    {
        private _num = _x getVariable ["BBUS_PHONES_payphoneNum", ""];
        if (_num != "") then {
            _x setVariable ["BBUS_PHONES_edenNum", _num, true];
            private _nid = _x getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
            if (_nid == "") then { _nid = "5G-Netpek"; };
            ["REGISTER_PAYPHONE", format ["payobj_%1", netId _x], _x, _nid, _x, _num] call BBUS_PHONES_fnc_dbPhones;
            diag_log format ["[BBUS] Auto-registered payphone %1 num=%2 net=%3", _x, _num, _nid];
        };
    } forEach (allMissionObjects "bbus_phones_payphone");

    // Auto-register Eden-placed deployed satphones with an Eden-assigned ID
    {
        private _sid = _x getVariable ["BBUS_PHONES_satId", ""];
        if (_sid != "") then {
            private _tier = getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_tier");
            if (_tier <= 0) then { _tier = 3; };
            ["REGISTER_SAT", _sid, _x, format ["satobj_%1", netId _x], _tier, _x] call BBUS_PHONES_fnc_dbPhones;
            diag_log format ["[BBUS] Auto-registered satphone %1 id=%2", _x, _sid];
        };
    } forEach (allMissionObjects "bbus_phones_sat_deployed");

    // Initialize VDSL Providers & link VDSL modems (by var name)
    {
        if (isNil { _x getVariable "BBUS_PHONES_powerOn" }) then {
            _x setVariable ["BBUS_PHONES_powerOn", true, true];
        };
        _x addEventHandler ["Killed", {
            params ["_vp"];
            {
                if ((_x getVariable ["BBUS_PHONES_vdslProvider", objNull]) isEqualTo _vp) then {
                    _x setVariable ["BBUS_PHONES_vdslProvider", objNull, true];
                };
            } forEach (allMissionObjects "bbus_phones_modem_vdsl");
        }];
        _x addEventHandler ["Deleted", {
            params ["_vp"];
            {
                if ((_x getVariable ["BBUS_PHONES_vdslProvider", objNull]) isEqualTo _vp) then {
                    _x setVariable ["BBUS_PHONES_vdslProvider", objNull, true];
                };
            } forEach (allMissionObjects "bbus_phones_modem_vdsl");
        }];
    } forEach (allMissionObjects "bbus_phones_vdsl_provider");

    {
        private _m = _x;
        private _pv = _m getVariable ["BBUS_PHONES_vdslProviderVar", ""];
        private _prov = if (_pv != "") then { missionNamespace getVariable [_pv, objNull] } else { objNull };
        if (!isNull _prov) then {
            _m setVariable ["BBUS_PHONES_vdslProvider", _prov, true];
        };
    } forEach (allMissionObjects "bbus_phones_modem_vdsl");

    // Apply Eden connectedModemVar + allowCellCalls + custom cell number on PBX units
    {
        private _pbx = _x;
        private _mv = _pbx getVariable ["BBUS_PHONES_connectedModemVar", ""];
        if (_mv != "") then {
            private _mo = missionNamespace getVariable [_mv, objNull];
            if (!isNull _mo) then {
                _pbx setVariable ["BBUS_PHONES_connectedModem", _mo, true];
                _pbx setVariable ["BBUS_PHONES_connType", "EDEN_VAR", true];
            };
        };
        private _connM = _pbx getVariable ["BBUS_PHONES_connectedModem", objNull];
        if (!isNull _connM && {_connM isKindOf "bbus_phones_modem_5g"} && {_pbx getVariable ["BBUS_PHONES_allowCellCalls", false]}) then {
            private _customNum = _pbx getVariable ["BBUS_PHONES_pbxCellNum", ""];
            if (_customNum != "" && {_customNum != "NONE"}) then {
                _pbx setVariable ["BBUS_PHONES_edenDid", _customNum, true];
                _connM setVariable ["BBUS_PHONES_modemCellNum", _customNum, true];
            };
            ["SET_PBX_CELL_MODEM", _pbx, _connM, true] call BBUS_PHONES_fnc_dbPhones;
        };
    } forEach (allMissionObjects "bbus_phones_pbx_unit");

    // Apply Eden ringtone preset/custom class on all object phones
    {
        private _rp = _x getVariable ["BBUS_PHONES_ringtonePreset", ""];
        if (_rp != "") then {
            private _rc = _x getVariable ["BBUS_PHONES_ringtoneCustom", ""];
            private _finalRing = if (_rp == "CUSTOM") then {
                if (_rc != "") then { _rc } else { "bbus_phone_pbx_ringtone" }
            } else {
                _rp
            };
            _x setVariable ["BBUS_PHONES_ringtone", _finalRing, true];
        };
    } forEach (
        (allMissionObjects "bbus_phones_phone_analogue")
        + (allMissionObjects "bbus_phones_phone_sip_t2")
        + (allMissionObjects "bbus_phones_phone_sip_t3")
        + (allMissionObjects "bbus_phones_phone_sip_t4")
        + (allMissionObjects "bbus_phones_payphone")
        + (allMissionObjects "bbus_phones_sat_deployed")
    );

    // Sync any Eden-turned-on FM/AM receivers with matching active transmitters
    {
        if (alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]}) then {
            private _rxF = (parseNumber (_x getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2;
            private _hasTx = count ((allMissionObjects "bbus_phones_fm_transmitter") select {
                alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]} && {((parseNumber (_x getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2) == _rxF}
            }) > 0;
            if (_hasTx) then {
                ["START", _x, _rxF, 10] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0];
            };
        };
    } forEach (allMissionObjects "bbus_phones_fm_receiver");

}, []] call CBA_fnc_waitUntilAndExecute;

// Initialize Jammers — ALWAYS spawn turned OFF unless explicitly enabled via module!
{
    private _jTier = _x getVariable ["BBUS_PHONES_jamTier", getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_jamTier")];
    if (_jTier <= 0) then { _jTier = 1; };
    private _maxCap = if (_jTier >= 2) then { 1500 } else { 500 };
    private _defR = getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_jamRadius");
    if (_defR <= 0) then { _defR = _maxCap; };
    private _r = (_x getVariable ["BBUS_PHONES_jamRadius", _defR]) min _maxCap max 10;
    _x setVariable ["BBUS_PHONES_jamTier", _jTier, true];
    _x setVariable ["BBUS_PHONES_jamRadius", _r, true];
    _x setVariable ["BBUS_PHONES_powerOn", _x getVariable ["BBUS_PHONES_powerOn", false], true];
} forEach ((allMissionObjects "bbus_phones_jammer_cell") + (allMissionObjects "bbus_phones_jammer_sat") + (allMissionObjects "bbus_phones_jammer_wifi"));

// Cleanup calls on disconnect
addMissionEventHandler ["PlayerDisconnected", {
    params ["_id", "_uid"];
    {
        private _db = _y;
        private _netId = _x;
        {
            _y params ["_magId", "_obj", "_tier", "_state"];
            if (!isNull _obj && {getPlayerUID _obj == _uid}) then {
                if (_state != "IDLE") then {
                    ["HANGUP", "cell", _x, _netId, ""] call BBUS_PHONES_fnc_callRouter;
                };
                _y set [1, objNull];
            };
        } forEach _db;
    } forEach BBUS_PHONES_cellDatabases;

    {
        _y params ["_magId", "_obj", "_tier", "_state"];
        if (!isNull _obj && {getPlayerUID _obj == _uid}) then {
            if (_state != "IDLE") then {
                ["HANGUP", "sat", _x, "", ""] call BBUS_PHONES_fnc_callRouter;
            };
            _y set [1, objNull];
        };
    } forEach BBUS_PHONES_satRegistry;
}];

private _interval = missionNamespace getVariable ["BBUS_PHONES_pollInterval", 2];
BBUS_PHONES_pollHandle = [BBUS_PHONES_fnc_pollCalls, _interval, []] call CBA_fnc_addPerFrameHandler;

// Auto-disconnect phones when a PBX or Modem is destroyed
if (isServer) then {
    {
        [_x, "Killed", {
            params ["_dead"];
            private _isPbx = (_dead isKindOf "bbus_phones_pbx_unit");
            private _pid = _dead getVariable ["BBUS_PHONES_pbxId", ""];
            {
                private _conn = _x getVariable ["BBUS_PHONES_connectedModem", objNull];
                private _matchPbx = (_isPbx && {_pid != ""} && {(_x getVariable ["BBUS_PHONES_pbxId", ""]) == _pid});
                if (_conn isEqualTo _dead || _matchPbx) then {
                    private _ext = _x getVariable ["BBUS_PHONES_pbxExt", ""];
                    private _oldPid = _x getVariable ["BBUS_PHONES_pbxId", ""];
                    if (_ext != "" && {_oldPid != ""}) then {
                        ["HANGUP", "pbx", _ext, _oldPid, ""] call BBUS_PHONES_fnc_callRouter;
                    };
                    _x setVariable ["BBUS_PHONES_connectedModem", objNull, true];
                    _x setVariable ["BBUS_PHONES_sipStatus", "NONE", true];
                    _x setVariable ["BBUS_PHONES_activeCallFreq", "", true];
                    _x setVariable ["BBUS_PHONES_displayStatus", "", true];
                    _x setVariable ["BBUS_PHONES_displayPeer", "", true];
                    [_x] call BBUS_PHONES_fnc_setDeviceScreen;
                };
            } forEach ((allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));
        }, true, [], true] call CBA_fnc_addClassEventHandler;
    } forEach ["bbus_phones_pbx_unit", "bbus_phones_modem_5g", "bbus_phones_modem_vdsl"];
};


// Auto-disconnect phones when a PBX or Modem is deleted (e.g. Zeus deletion)
{
    [_x, "Deleted", {
        params ["_dead"];
        private _isPbx = (_dead isKindOf "bbus_phones_pbx_unit");
        private _pid = _dead getVariable ["BBUS_PHONES_pbxId", ""];
        {
            private _conn = _x getVariable ["BBUS_PHONES_connectedModem", objNull];
            private _matchPbx = (_isPbx && {_pid != ""} && {(_x getVariable ["BBUS_PHONES_pbxId", ""]) == _pid});
            if (_conn isEqualTo _dead || _matchPbx) then {
                private _ext = _x getVariable ["BBUS_PHONES_pbxExt", ""];
                private _oldPid = _x getVariable ["BBUS_PHONES_pbxId", ""];
                if (_ext != "" && {_oldPid != ""}) then {
                    ["HANGUP", "pbx", _ext, _oldPid, ""] call BBUS_PHONES_fnc_callRouter;
                };
                _x setVariable ["BBUS_PHONES_connectedModem", objNull, true];
                _x setVariable ["BBUS_PHONES_sipStatus", "NONE", true];
                _x setVariable ["BBUS_PHONES_activeCallFreq", "", true];
                _x setVariable ["BBUS_PHONES_displayStatus", "", true];
                _x setVariable ["BBUS_PHONES_displayPeer", "", true];
                [_x] call BBUS_PHONES_fnc_setDeviceScreen;
            };
        } forEach ((allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));
    }, true, [], true] call CBA_fnc_addClassEventHandler;
} forEach ["bbus_phones_pbx_unit", "bbus_phones_modem_5g", "bbus_phones_modem_vdsl"];


// Initialize TeleXi 5G Modems (rely on Cell Network; register as type "Modem" with no number until PBX connects)
{
    private _nid = _x getVariable ["BBUS_PHONES_netId", getText (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_defaultNetId")];
    if (_nid == "") then { _nid = "5G-Netpek"; };
    _x setVariable ["BBUS_PHONES_netId", _nid, true];
    _x setVariable ["BBUS_PHONES_powerOn", _x getVariable ["BBUS_PHONES_powerOn", true], true];
    if !(_nid in BBUS_PHONES_cellDatabases) then { BBUS_PHONES_cellDatabases set [_nid, createHashMap]; };
    ["REGISTER_MODEM", _x, _nid] call BBUS_PHONES_fnc_dbPhones;
} forEach (allMissionObjects "bbus_phones_modem_5g");

// Assign unique UIDs to T2+ SIP Desk Phones
{
    if ((_x getVariable ["BBUS_PHONES_uid", ""]) == "") then {
        _x setVariable ["BBUS_PHONES_uid", format ["U%1", 1000 + floor random 8999], true];
    };
} forEach ((allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));

// Guarantee BBUS_PHONES_netId and BBUS_PHONES_powerOn are always initialized for both Eden-placed and Zeus-spawned towers/centres/payphones
{
    [_x, "init", {
        params ["_o"];
        private _def = getText (configFile >> "CfgVehicles" >> typeOf _o >> "bbus_phones_defaultNetId");
        if (_def == "") then { _def = "5G-Netpek"; };
        if (isNil { _o getVariable "BBUS_PHONES_netId" } || {(_o getVariable ["BBUS_PHONES_netId", ""]) == ""}) then {
            _o setVariable ["BBUS_PHONES_netId", _def, true];
        };
        if (isNil { _o getVariable "BBUS_PHONES_powerOn" }) then {
            _o setVariable ["BBUS_PHONES_powerOn", true, true];
        };
    }, true, [], true] call CBA_fnc_addClassEventHandler;
} forEach ["bbus_phones_cell_tower", "bbus_phones_cell_datacentre", "bbus_phones_payphone", "bbus_phones_modem_5g"];
