/*
 * BBUS_PHONES_fnc_dbPhones (Server)
 * Authoritative server-side database & registry handler for Cell, Payphone, Sat, Modem, PBX,
 * messaging, frequency allocation, CDR logging, and persistent _magId assignment/recycling.
 *
 * Params:
 *   0: _op (String) — "SET_RINGTONE" | "ASSIGN_ITEM_ID" | "REGISTER_CELL" | "REGISTER_PAYPHONE" |
 *                     "VIEW_DEVICES" | "CHANGE_CELL_NUM" | "REGISTER_SAT" | "REGISTER_MODEM" |
 *                     "SET_PBX_CELL_MODEM" | "REGISTER_PBX" | "UNREGISTER_PBX" | "SET_FLAG" |
 *                     "STORE_MSG" | "ALLOC_FREQ" | "FREE_FREQ" | "LOG_CDR" | "UPDATE_CDR"
 *   1..5: _a1.._a5 (Any) — Operation-specific arguments
 */
params ["_op", ["_a1", ""], ["_a2", ""], ["_a3", ""], ["_a4", ""], ["_a5", ""]];
if (!isServer) exitWith { false };

private _ensureMeta = {
    params ["_magId"];
    private _m = BBUS_PHONES_phoneMeta getOrDefault [_magId, []];
    if (_m isEqualTo []) then {
        _m = ["5G-Netpek", "", false, false, createHashMap, [], ""];
        BBUS_PHONES_phoneMeta set [_magId, _m];
    };
    _m
};

private _collectUsedMagIds = {
    private _used = createHashMap;
    {
        if (alive _x) then {
            {
                if ((_x # 1) > 0 && {(_x # 1) < 999} && {(_x # 0) find "bbus_phones_" == 0}) then {
                    _used set [str (_x # 1), true];
                };
            } forEach (magazinesAmmoFull _x);
        };
    } forEach allUnits;
    {
        {
            if ((_x # 1) > 0 && {(_x # 1) < 999} && {(_x # 0) find "bbus_phones_" == 0}) then {
                _used set [str (_x # 1), true];
            };
        } forEach (magazinesAmmoCargo _x);
    } forEach (allMissionObjects "WeaponHolder" + allMissionObjects "WeaponHolderSimulated" + vehicles);
    _used
};

switch (_op) do {
    case "SET_RINGTONE": {
        if (isNil "BBUS_PHONES_ringtoneMap") then { BBUS_PHONES_ringtoneMap = createHashMap; };
        if (_a1 != "" && {_a2 != ""}) then { BBUS_PHONES_ringtoneMap set [_a1, _a2]; };
        true
    };
    case "INIT_PHONE_ITEM": {
        private _container = if (_a1 isEqualType objNull) then { _a1 } else { objNull };
        private _class     = if (_a2 isEqualType "") then { _a2 } else { "" };
        private _magIdIn   = _a3;
        private _opts      = if (_a4 isEqualType []) then { _a4 } else { [] };

        private _idNum = if (_magIdIn isEqualType 0) then { round _magIdIn } else { round (parseNumber _magIdIn) };
        if (_idNum < 1 || {_idNum > 998}) then {
            if (isNil "BBUS_PHONES_nextItemId") then { BBUS_PHONES_nextItemId = 1; };
            private _usedIds = call _collectUsedMagIds;
            for "_tries" from 1 to 998 do {
                private _cand = BBUS_PHONES_nextItemId;
                BBUS_PHONES_nextItemId = if (BBUS_PHONES_nextItemId >= 998) then { 1 } else { BBUS_PHONES_nextItemId + 1 };
                if !((str _cand) in _usedIds) exitWith { _idNum = _cand; };
            };
            if (_idNum < 1 || {_idNum > 998}) then { _idNum = 1; };
        };
        private _idStr = str _idNum;

        private _meta = [_idStr] call _ensureMeta;
        private _oldNetId = _meta # 0;
        private _oldNum   = _meta # 1;
        private _oldSatId = _meta # 6;

        private _netId = _oldNetId;
        private _num   = _oldNum;
        private _satId = _oldSatId;
        private _tier  = if (_class != "") then { getNumber (configFile >> "CfgMagazines" >> _class >> "bbus_phones_tier") } else { 1 };
        if (_tier <= 0) then { _tier = 1; };

        {
            _x params [["_k", ""], ["_v", ""]];
            switch (toLower _k) do {
                case "netid": { if (_v != "") then { _meta set [0, _v]; _netId = _v; }; };
                case "number": { _meta set [1, str _v]; _num = str _v; };
                case "dnd": { _meta set [2, _v isEqualTo true]; };
                case "vibrate": { _meta set [3, _v isEqualTo true]; };
                case "contacts": {
                    private _cm = _meta # 4;
                    { _cm set [_x # 0, _x # 1]; } forEach _v;
                };
                case "messages": {
                    private _ms = _meta # 5;
                    { _ms pushBack _x; } forEach _v;
                    while {count _ms > 50} do { _ms deleteAt 0; };
                };
                case "satid": { _meta set [6, str _v]; _satId = str _v; };
                case "ringtone": {
                    if (_v != "") then {
                        if (isNil "BBUS_PHONES_ringtoneMap") then { BBUS_PHONES_ringtoneMap = createHashMap; };
                        BBUS_PHONES_ringtoneMap set [_idStr, str _v];
                    };
                };
            };
        } forEach _opts;

        // Preserve existing owner/state when reconfiguring an existing _magId with objNull container
        private _prevOwner = if (!isNull _container) then { _container } else { objNull };
        private _prevState = "IDLE";
        private _prevFreq  = "";
        private _prevCall  = "";
        private _prevPhone = objNull;

        if (_num != "") then {
            if (isNil "BBUS_PHONES_cellDatabases") then { BBUS_PHONES_cellDatabases = createHashMap; };
            private _oldDb = BBUS_PHONES_cellDatabases getOrDefault [_oldNetId, createHashMap];
            if (_oldNum != "" && {_oldNum in _oldDb}) then {
                private _oldSlot = _oldDb get _oldNum;
                if ((_oldSlot # 0) == _idStr) then {
                    if (isNull _prevOwner) then { _prevOwner = _oldSlot # 1; };
                    _prevState = _oldSlot # 3;
                    _prevFreq  = _oldSlot # 4;
                    _prevCall  = _oldSlot # 5;
                    if (count _oldSlot > 8) then { _prevPhone = _oldSlot # 8; };
                    if (_oldNum != _num || {_oldNetId != _netId}) then {
                        _oldDb deleteAt _oldNum;
                    };
                };
            };
            if !(_netId in BBUS_PHONES_cellDatabases) then { BBUS_PHONES_cellDatabases set [_netId, createHashMap]; };
            private _db = BBUS_PHONES_cellDatabases get _netId;
            private _cur = _db getOrDefault [_num, []];
            if (_cur isEqualTo [] || {(_cur # 0) == _idStr}) then {
                _db set [_num, [_idStr, _prevOwner, _tier, _prevState, _prevFreq, _prevCall, _meta # 2, _meta # 3, _prevPhone]];
                if (!isNull _prevOwner && {isPlayer _prevOwner}) then {
                    ["REGISTERED_NUM", _prevOwner, _netId, format ["%1|%2", _idStr, _num], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _prevOwner];
                };
            };
        };

        if (_satId != "") then {
            if (isNil "BBUS_PHONES_satRegistry") then { BBUS_PHONES_satRegistry = createHashMap; };
            if (_oldSatId != "" && {_oldSatId in BBUS_PHONES_satRegistry}) then {
                private _oldSat = BBUS_PHONES_satRegistry get _oldSatId;
                if ((_oldSat # 0) == _idStr) then {
                    if (isNull _prevOwner) then { _prevOwner = _oldSat # 1; };
                    _prevState = _oldSat # 3;
                    _prevFreq  = _oldSat # 4;
                    _prevCall  = _oldSat # 5;
                    if (count _oldSat > 8) then { _prevPhone = _oldSat # 8; };
                    if (_oldSatId != _satId) then {
                        BBUS_PHONES_satRegistry deleteAt _oldSatId;
                    };
                };
            };
            BBUS_PHONES_satRegistry set [_satId, [_idStr, _prevOwner, _tier, _prevState, _prevFreq, _prevCall, _meta # 2, _meta # 3, _prevPhone]];
        };

        if (!isNull _container && {_class != ""}) then {
            if (_container isKindOf "CAManBase") then {
                if (local _container) then {
                    _container addMagazine [_class, _idNum];
                } else {
                    [_container, [_class, _idNum]] remoteExecCall ["addMagazine", _container];
                };
            } else {
                _container addMagazineAmmoCargo [_class, 1, _idNum];
            };
        };

        _idStr
    };

    case "ASSIGN_ITEM_ID": {
        private _obj   = _a1;
        private _cls   = _a2;
        private _oldId = _a3;
        if (isNull _obj || {_cls == ""}) exitWith { "" };
        if (isNil "BBUS_PHONES_nextItemId") then { BBUS_PHONES_nextItemId = 1; };
        private _usedIds = call _collectUsedMagIds;
        private _newId = 0;
        for "_tries" from 1 to 998 do {
            private _cand = BBUS_PHONES_nextItemId;
            BBUS_PHONES_nextItemId = if (BBUS_PHONES_nextItemId >= 998) then { 1 } else { BBUS_PHONES_nextItemId + 1 };
            if !((str _cand) in _usedIds) exitWith { _newId = _cand; };
        };
        if (_newId <= 0) then { _newId = 1; };
        private _newIdStr = str _newId;
        [_newIdStr] call _ensureMeta;
        ["SET_MAG_ID", _obj, _cls, format ["%1|%2", _oldId, _newIdStr], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _obj];
        _newIdStr
    };

    case "REGISTER_CELL": {
        private _magId = _a1;
        private _obj   = _a2;
        private _netId = _a3;
        private _tier  = _a4;
        if (_magId == "" || {isNull _obj}) exitWith { "" };

        // Do not assign a phone number if the cell network is unreachable
        (["cell", _obj, objNull, _netId] call BBUS_PHONES_fnc_pathfind) params ["_netOk"];
        if (!_netOk) exitWith {
            ["NO_SIGNAL", _obj, _netId, format ["%1|UNABLE", _magId], 1, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _obj];
            ""
        };

        private _meta = [_magId] call _ensureMeta;
        _meta set [0, _netId];
        private _oldNum = _meta # 1;

        if !(_netId in BBUS_PHONES_cellDatabases) then {
            BBUS_PHONES_cellDatabases set [_netId, createHashMap];
        };
        private _db = BBUS_PHONES_cellDatabases get _netId;

        private _assigned = "";
        if (_oldNum != "") then {
            private _slot = _db getOrDefault [_oldNum, []];
            if (_slot isEqualTo [] || {(_slot # 0) == _magId}) then {
                _assigned = _oldNum;
            };
        };

        if (_assigned == "") then {
            for "_i" from 1 to 100 do {
                private _cand = str (100 + floor random 900);
                private _slot = _db getOrDefault [_cand, []];
                if (_slot isEqualTo [] || {isNull (_slot # 1)}) exitWith { _assigned = _cand; };
            };
        };

        if (_assigned == "") then {
            { if (isNull (_y # 1)) exitWith { _assigned = _x; }; } forEach _db;
        };

        if (_assigned != "") then {
            private _cur = _db getOrDefault [_assigned, []];
            if (!(_cur isEqualTo []) && {(_cur # 0) == _magId}) then {
                _cur set [1, _obj];
                _cur set [2, _tier];
                _cur set [6, _meta # 2];
                _cur set [7, _meta # 3];
            } else {
                _db set [_assigned, [_magId, _obj, _tier, "IDLE", "", "", _meta # 2, _meta # 3, objNull]];
            };
            _meta set [1, _assigned];
            ["REGISTERED_NUM", _obj, _netId, format ["%1|%2", _magId, _assigned], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _obj];
        };
        _assigned
    };

    case "REGISTER_PAYPHONE": {
        private _magId    = _a1;
        private _obj      = _a2;
        private _netId    = _a3;
        private _phoneObj = _a4;
        private _num      = _a5;
        if (_magId == "" || {isNull _obj} || {isNull _phoneObj} || {_num == ""}) exitWith { false };
        if !(_netId in BBUS_PHONES_cellDatabases) then { BBUS_PHONES_cellDatabases set [_netId, createHashMap]; };
        private _db = BBUS_PHONES_cellDatabases get _netId;
        private _cur = _db getOrDefault [_num, []];
        if (!(_cur isEqualTo []) && {(_cur # 0) == _magId}) then {
            _cur set [1, _obj];
            _cur set [8, _phoneObj];
        } else {
            _db set [_num, [_magId, _obj, 1, "IDLE", "", "", false, false, _phoneObj]];
        };
        true
    };

    case "VIEW_DEVICES": {
        private _netId  = _a1;
        private _caller = _a2;
        if (isNull _caller) exitWith { false };
        private _db = BBUS_PHONES_cellDatabases getOrDefault [_netId, createHashMap];
        private _range = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
        private _towers = (allMissionObjects "bbus_phones_cell_tower") select {
            alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _netId}
        };

        private _lines = [];
        private _assignedMap = createHashMap; // num -> [towerObj, dist, devType]
        private _directPayphones = [];
        private _unreachable = [];

        {
            private _num = _x;
            _y params ["_magId", "_ownerObj", "_tier", "_state"];
            private _phoneObj = if (count _y > 8) then { _y # 8 } else { objNull };
            private _isPay = (_magId find "payobj_" == 0);
            private _isModem = (_magId find "modem_" == 0);
            private _devType = if (_isModem) then {
                "Modem"
            } else { if (_isPay) then {
                "Payphone"
            } else {
                switch (_tier) do {
                    case 1: { "Nokii T1" };
                    case 2: { "Vofon T2" };
                    case 3: { "SkyCell T3" };
                    case 4: { "Tekniko T4" };
                    default { format ["Cell T%1", _tier] };
                }
            }; };
            private _posObj = if (!isNull _phoneObj) then { _phoneObj } else { _ownerObj };
            if (_isModem && {_num find "modem_" == 0}) then { _num = "(no number)"; };
            if (_isPay) then {
                _directPayphones pushBack format ["  %1 | %2 | DIRECT", _num, _devType];
            } else {
                if (isNull _posObj) then {
                    _unreachable pushBack format ["  %1 | %2 | OFFLINE", _num, _devType];
                } else {
                    private _best = objNull;
                    private _bestD = _range;
                    {
                        private _d = _posObj distance _x;
                        if (_d < _bestD) then { _bestD = _d; _best = _x; };
                    } forEach _towers;
                    if (isNull _best) then {
                        _unreachable pushBack format ["  %1 | %2 | NO TOWER", _num, _devType];
                    } else {
                        private _tk = netId _best;
                        private _arr = _assignedMap getOrDefault [_tk, []];
                        _arr pushBack format ["  %1 | %2 | %3m", _num, _devType, round _bestD];
                        _assignedMap set [_tk, _arr];
                    };
                };
            };
        } forEach _db;

        {
            private _tk = netId _x;
            private _grid = mapGridPosition _x;
            _lines pushBack format ["=== TOWER [%1] ===", _grid];
            private _devs = _assignedMap getOrDefault [_tk, []];
            if (count _devs == 0) then {
                _lines pushBack "  (no devices connected)";
            } else {
                { _lines pushBack _x; } forEach _devs;
            };
        } forEach _towers;

        if (count _directPayphones > 0) then {
            _lines pushBack "=== PAYPHONES (DIRECT) ===";
            { _lines pushBack _x; } forEach _directPayphones;
        };
        if (count _unreachable > 0) then {
            _lines pushBack "=== OFFLINE / UNABLE ===";
            { _lines pushBack _x; } forEach _unreachable;
        };
        if (count _lines == 0) then { _lines pushBack "(no towers or devices registered)"; };

        ["SHOW_DEVICES", _caller, _netId, _lines joinString "|", 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _caller];
        true
    };

    case "CHANGE_CELL_NUM": {
        private _netId  = _a1;
        private _oldNum = _a2;
        private _newNum = _a3;
        private _caller = _a4;
        if (_netId == "" || {_oldNum == ""} || {_newNum == ""} || {_oldNum == _newNum}) exitWith {
            if (!isNull _caller) then { ["Invalid number change.", 4] remoteExecCall ["BBUS_PHONES_fnc_showHint", _caller]; };
            false
        };
        if !(_netId in BBUS_PHONES_cellDatabases) exitWith { false };
        private _db = BBUS_PHONES_cellDatabases get _netId;
        private _entry = _db getOrDefault [_oldNum, []];
        if (_entry isEqualTo []) exitWith {
            if (!isNull _caller) then { [format ["Device '%1' not found.", _oldNum], 4] remoteExecCall ["BBUS_PHONES_fnc_showHint", _caller]; };
            false
        };
        if (_newNum in _db) exitWith {
            if (!isNull _caller) then { [format ["Number '%1' is already in use.", _newNum], 4] remoteExecCall ["BBUS_PHONES_fnc_showHint", _caller]; };
            false
        };
        // Cleanly remove old assignment before assigning the new one
        _db deleteAt _oldNum;
        _db set [_newNum, _entry];
        _entry params ["_magId", "_ownerObj"];
        private _phoneObj = if (count _entry > 8) then { _entry # 8 } else { objNull };

        if (_magId find "modem_" == 0) then {
            if (!isNull _ownerObj) then { _ownerObj setVariable ["BBUS_PHONES_modemCellNum", _newNum, true]; };
            if (!isNull _phoneObj && {_phoneObj isKindOf "bbus_phones_pbx_unit"}) then {
                _phoneObj setVariable ["BBUS_PHONES_pbxCellNum", _newNum, true];
                _phoneObj setVariable ["BBUS_PHONES_edenDid", _newNum, true];
            };
        } else {
            if (_magId find "payobj_" == 0) then {
                if (!isNull _phoneObj) then { _phoneObj setVariable ["BBUS_PHONES_payphoneNum", _newNum, true]; };
            } else {
                private _meta = [_magId] call _ensureMeta;
                _meta set [1, _newNum];
                if (!isNull _ownerObj) then {
                    ["REGISTERED_NUM", _ownerObj, _netId, format ["%1|%2", _magId, _newNum], 0, ""] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _ownerObj];
                };
            };
        };
        if (!isNull _caller) then {
            [format ["Changed %1 -> %2", _oldNum, _newNum], 4] remoteExecCall ["BBUS_PHONES_fnc_showHint", _caller];
            ["VIEW_DEVICES", _netId, _caller] call BBUS_PHONES_fnc_dbPhones;
        };
        true
    };

    case "REGISTER_SAT": {
        private _satId    = _a1;
        private _obj      = _a2;
        private _magId    = _a3;
        private _tier     = _a4;
        private _phoneObj = if (_a5 isEqualType objNull) then { _a5 } else { objNull };
        if (_satId == "" || {isNull _obj}) exitWith { false };
        if (_magId != "" && {_magId find "UNREG_" != 0}) then {
            private _meta = [_magId] call _ensureMeta;
            if (count _meta > 6) then { _meta set [6, _satId]; };
        };
        private _cur = BBUS_PHONES_satRegistry getOrDefault [_satId, []];
        if (!(_cur isEqualTo []) && {(_cur # 0) == _magId}) then {
            _cur set [1, _obj];
            _cur set [2, _tier];
            _cur set [8, _phoneObj];
        } else {
            BBUS_PHONES_satRegistry set [_satId, [_magId, _obj, _tier, "IDLE", "", "", false, false, _phoneObj]];
        };
        true
    };

    case "REGISTER_MODEM": {
        private _modem = _a1;
        private _netId = _a2;
        if (isNull _modem || {!(_modem isKindOf "bbus_phones_modem_5g")}) exitWith { false };
        if (_netId == "") then { _netId = _modem getVariable ["BBUS_PHONES_netId", "5G-Netpek"]; };
        if !(_netId in BBUS_PHONES_cellDatabases) then { BBUS_PHONES_cellDatabases set [_netId, createHashMap]; };
        private _db = BBUS_PHONES_cellDatabases get _netId;
        private _mKey = format ["modem_%1", netId _modem];
        private _existingNum = _modem getVariable ["BBUS_PHONES_modemCellNum", ""];
        private _entryKey = if (_existingNum != "") then { _existingNum } else { _mKey };
        _db set [_entryKey, [_mKey, _modem, 2, "IDLE", "", "", false, false, _modem]];
        _modem setVariable ["BBUS_PHONES_netId", _netId, true];
        true
    };

    case "SET_PBX_CELL_MODEM": {
        private _pbx = _a1;
        private _modem = _a2;
        private _allow = _a3;
        if (isNull _pbx || {isNull _modem} || {!(_modem isKindOf "bbus_phones_modem_5g")}) exitWith { false };
        private _netId = _modem getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
        if !(_netId in BBUS_PHONES_cellDatabases) then { BBUS_PHONES_cellDatabases set [_netId, createHashMap]; };
        private _db = BBUS_PHONES_cellDatabases get _netId;
        private _mKey = format ["modem_%1", netId _modem];
        private _oldNum = _modem getVariable ["BBUS_PHONES_modemCellNum", ""];
        private _edenDid = _pbx getVariable ["BBUS_PHONES_edenDid", ""];
        private _pbxCurDid = _pbx getVariable ["BBUS_PHONES_pbxCellNum", ""];
        if (_pbxCurDid == "NONE") then { _pbxCurDid = ""; };
        if (_allow) then {
            private _num = if (_edenDid != "") then {
                _edenDid
            } else {
                if (_pbxCurDid != "") then {
                    _pbxCurDid
                } else {
                    if (_oldNum != "") then { _oldNum } else { format ["%1", 50000 + floor random 49999] }
                }
            };
            _db deleteAt _mKey;
            _db set [_num, [_mKey, _modem, 2, "IDLE", "", "", false, false, _pbx]];
            _modem setVariable ["BBUS_PHONES_modemCellNum", _num, true];
            _pbx setVariable ["BBUS_PHONES_pbxCellNum", _num, true];
            _pbx setVariable ["BBUS_PHONES_allowCellCalls", true, true];
        } else {
            if (_oldNum != "") then { _db deleteAt _oldNum; };
            _db set [_mKey, [_mKey, _modem, 2, "IDLE", "", "", false, false, _modem]];
            _modem setVariable ["BBUS_PHONES_modemCellNum", "", true];
            _pbx setVariable ["BBUS_PHONES_pbxCellNum", "NONE", true];
            _pbx setVariable ["BBUS_PHONES_allowCellCalls", false, true];
        };
        true
    };

    case "REGISTER_PBX": {
        private _pbxId    = _a1;
        private _ext      = _a2;
        private _phoneObj = _a3;
        private _owner    = _a4;
        private _storeOwner = if (isNull _owner) then { _phoneObj } else { _owner };
        private _tier     = _a5;
        if (_pbxId == "" || {_ext == ""} || {isNull _phoneObj}) exitWith { false };
        if (isNil "BBUS_PHONES_pbxDatabases") then { BBUS_PHONES_pbxDatabases = createHashMap; };

        private _pbxUnits = (allMissionObjects "bbus_phones_pbx_unit") select {
            alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]) == _pbxId}
        };
        if (count _pbxUnits == 0) exitWith {
            _phoneObj setVariable ["BBUS_PHONES_sipStatus", "FAILED", true];
            if (!isNull _owner) then {
                ["PBX_STATUS", _owner, _pbxId, format ["pbxobj_%1|FAILED", netId _phoneObj], 0, _ext] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _owner];
            };
            false
        };

        if !(_pbxId in BBUS_PHONES_pbxDatabases) then { BBUS_PHONES_pbxDatabases set [_pbxId, createHashMap]; };
        private _db = BBUS_PHONES_pbxDatabases get _pbxId;
        private _key = format ["pbxobj_%1", netId _phoneObj];

        // Remove any previous extension/PBX mapping for this physical phone object so old extensions stop ringing it
        {
            private _otherPid = _x;
            private _otherDb = _y;
            private _staleExts = [];
            {
                if (((_y # 0) == _key) && {(_otherPid != _pbxId) || {_x != _ext}}) then {
                    _staleExts pushBack _x;
                };
            } forEach _otherDb;
            { _otherDb deleteAt _x; } forEach _staleExts;
        } forEach BBUS_PHONES_pbxDatabases;

        private _cur = _db getOrDefault [_ext, []];
        if (!(_cur isEqualTo []) && {(_cur # 0) == _key}) then {
            _cur set [1, _storeOwner];
            _cur set [2, _tier];
            _cur set [8, _phoneObj];
        } else {
            _db set [_ext, [_key, _storeOwner, _tier, "IDLE", "", "", false, false, _phoneObj]];
        };
        _phoneObj setVariable ["BBUS_PHONES_pbxId", _pbxId, true];
        _phoneObj setVariable ["BBUS_PHONES_pbxExt", _ext, true];
        _phoneObj setVariable ["BBUS_PHONES_sipStatus", "REGISTERED", true];
        ["BBUS_PHONES_DeviceConnected", [_phoneObj, "PBX", _pbxId, _ext]] call CBA_fnc_globalEvent;
        [_phoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        if (!isNull _owner) then {
            ["PBX_STATUS", _owner, _pbxId, format ["%1|REGISTERED", _key], 0, _ext] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", _owner];
        };
        true
    };

    case "UNREGISTER_PBX": {
        private _pbxId    = _a1;
        private _ext      = _a2;
        private _phoneObj = _a3;
        if (isNil "BBUS_PHONES_pbxDatabases") exitWith { false };
        private _key = if (!isNull _phoneObj) then { format ["pbxobj_%1", netId _phoneObj] } else { "" };
        if (_pbxId != "" && {_ext != ""} && {_pbxId in BBUS_PHONES_pbxDatabases}) then {
            private _pDb = BBUS_PHONES_pbxDatabases get _pbxId;
            private _cur = _pDb getOrDefault [_ext, []];
            if (!(_cur isEqualTo []) && {_key == "" || {(_cur # 0) == _key}}) then {
                _pDb deleteAt _ext;
            };
        } else {
            if (_key != "") then {
                {
                    private _pDb = _y;
                    private _rm = [];
                    { if ((_y # 0) == _key) then { _rm pushBack _x; }; } forEach _pDb;
                    { _pDb deleteAt _x; } forEach _rm;
                } forEach BBUS_PHONES_pbxDatabases;
            };
        };
        if (!isNull _phoneObj) then {
            _phoneObj setVariable ["BBUS_PHONES_sipStatus", "NO INTERNET ACCESS", true];
            ["BBUS_PHONES_DeviceDisconnected", [_phoneObj, "PBX", _pbxId, _ext]] call CBA_fnc_globalEvent;
            [_phoneObj] call BBUS_PHONES_fnc_setDeviceScreen;
        };
        true
    };

    case "SET_FLAG": {
        private _meta = [_a1] call _ensureMeta;
        private _idx = if (_a3 == "DND") then { 2 } else { 3 };
        _meta set [_idx, _a4];
        private _num = _meta # 1;
        private _db = BBUS_PHONES_cellDatabases getOrDefault [_a2, createHashMap];
        private _slot = _db getOrDefault [_num, []];
        if !(_slot isEqualTo []) then {
            _slot set [(if (_a3 == "DND") then { 6 } else { 7 }), _a4];
        };
        true
    };

    case "STORE_MSG": {
        private _meta = [_a1] call _ensureMeta;
        private _arr = _meta # 5;
        _arr pushBack [_a2, _a3, _a4, _a5];
        if (count _arr > 50) then { _arr deleteAt 0; };
        true
    };

    case "ALLOC_FREQ": {
        private _min = missionNamespace getVariable ["BBUS_PHONES_phoneFreqMin", 900];
        private _max = missionNamespace getVariable ["BBUS_PHONES_phoneFreqMax", 999];
        private _steps = floor ((_max - _min) * 10);
        if (_steps <= 1) then { _steps = 100; };
        private _freqStr = "";
        for "_i" from 1 to 25 do {
            private _s = (_min + ((floor random _steps) / 10)) toFixed 1;
            if !(_s in BBUS_PHONES_usedFreqs) exitWith {
                _freqStr = _s;
                BBUS_PHONES_usedFreqs set [_freqStr, _a1];
            };
        };
        _freqStr
    };

    case "FREE_FREQ": {
        if (_a1 != "") then { BBUS_PHONES_usedFreqs deleteAt _a1; };
        true
    };

    case "LOG_CDR": {
        BBUS_PHONES_cdrLog pushBack [time, _a1, _a2, _a3, _a4, _a5, "UNANSWERED", 0, 0];
        if (count BBUS_PHONES_cdrLog > 50) then { BBUS_PHONES_cdrLog deleteAt 0; };
        publicVariable "BBUS_PHONES_cdrLog";
        true
    };

    case "UPDATE_CDR": {
        private _cid = _a1;
        private _newSt = _a2;
        if (_cid != "") then {
            {
                if (count _x > 5 && {(_x # 5) == _cid}) exitWith {
                    if (_newSt == "DURATION") then {
                        private _ansAt = if (count _x > 7) then { _x # 7 } else { 0 };
                        if (_ansAt > 0) then {
                            _x set [8, round ((time - _ansAt) max 0)];
                        };
                    } else {
                        _x set [6, _newSt];
                        if (_newSt == "ACCEPTED") then {
                            if (count _x < 8) then { _x pushBack time; } else { _x set [7, time]; };
                        };
                    };
                };
            } forEach BBUS_PHONES_cdrLog;
            publicVariable "BBUS_PHONES_cdrLog";
        };
        true
    };
};
