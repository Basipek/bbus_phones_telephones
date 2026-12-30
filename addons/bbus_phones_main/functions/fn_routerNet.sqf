/*
 * Master/Slave Network Router system (single target slot: PBX or Modem)
 *   Each bbus_phones_router holds EITHER:
 *     - BBUS_PHONES_routerTarget (bbus_phones_modem_5g / bbus_phones_modem_vdsl / bbus_phones_pbx_unit)
 *     - BBUS_PHONES_routerMaster (parent bbus_phones_router to inherit target from)
 *
 * Modes:
 *   ["RESOLVE_TARGET", _obj]             -> Resolved alive target object (Modem or PBX), or objNull
 *   ["GET_CHAIN_NODES", _startObj]       -> Array of resolved target (+ PBX's modem if applicable)
 *   ["GET_GATEWAY_MODEM", _startObj]     -> Alive Modem reachable via direct conn or router master/target
 *   ["GET_LAN_ROOT", _startObj]          -> Root LAN propagator (Modem, PBX, or mastermost Router with no target)
 *   ["SAME_LAN", _objA, _objB]           -> true if both devices share the same alive LAN root
 *   ["SET_TARGET", _router, _target]     -> Assigns direct target (clears master)
 *   ["SET_MASTER", _slave, _master]      -> Assigns parent router with cycle guard (clears target)
 *   ["START_CABLE", _router, _kind]      -> Client Draw3D cable drag (20m limit; _kind = "TARGET" | "MASTER")
 *   ["FINISH_CABLE", _destObj]           -> Completes active cable drag on target or master router
 *   ["CANCEL_CABLE"]                     -> Aborts active cable drag
 *   ["SHOW_CONNECTIONS", _router]        -> Draws master/target/slave 3D lines + markers for 5 seconds
 */
params ["_mode", ["_a", objNull], ["_b", objNull]];

private _isTargetClass = {
    params ["_o"];
    !isNull _o && {alive _o} && {
        _o isKindOf "bbus_phones_modem_5g" ||
        {_o isKindOf "bbus_phones_modem_vdsl"} ||
        {_o isKindOf "bbus_phones_pbx_unit"}
    }
};

private _resolveRouter = {
    params ["_r"];
    private _visited = [];
    private _curr = _r;
    private _res = objNull;
    while {!isNull _curr && {alive _curr} && {_curr isKindOf "bbus_phones_router"} && {!(_curr in _visited)}} do {
        _visited pushBack _curr;
        private _tgt = _curr getVariable ["BBUS_PHONES_routerTarget", objNull];
        if ([_tgt] call _isTargetClass) exitWith { _res = _tgt; };
        private _mst = _curr getVariable ["BBUS_PHONES_routerMaster", objNull];
        if (!isNull _mst && {alive _mst} && {_mst isKindOf "bbus_phones_router"}) then {
            _curr = _mst;
        } else {
            // Fallback: check Eden-synced target directly on this router
            {
                if ([_x] call _isTargetClass) exitWith { _res = _x; };
            } forEach (synchronizedObjects _curr);
            _curr = objNull;
        };
    };
    _res
};

private _wouldCycle = {
    params ["_slave", "_candMaster"];
    private _visited = [];
    private _curr = _candMaster;
    private _cycle = false;
    while {!isNull _curr && {!(_curr in _visited)}} do {
        if (_curr isEqualTo _slave) exitWith { _cycle = true; };
        _visited pushBack _curr;
        _curr = _curr getVariable ["BBUS_PHONES_routerMaster", objNull];
    };
    _cycle
};

private _resolveLanRoot = {
    params ["_start"];
    if (isNull _start || {!alive _start}) exitWith { objNull };
    private _visited = [];
    private _curr = _start;
    if !([_curr] call _isTargetClass || {_curr isKindOf "bbus_phones_router"}) then {
        _curr = _curr getVariable ["BBUS_PHONES_connectedModem", objNull];
    };
    private _lastRouter = objNull;
    private _root = objNull;
    while {!isNull _curr && {alive _curr} && {!(_curr in _visited)}} do {
        _visited pushBack _curr;
        if ([_curr] call _isTargetClass) exitWith { _root = _curr; };
        if (_curr isKindOf "bbus_phones_router") then {
            _lastRouter = _curr;
            private _tgt = _curr getVariable ["BBUS_PHONES_routerTarget", objNull];
            if ([_tgt] call _isTargetClass) exitWith { _root = _tgt; };
            private _mst = _curr getVariable ["BBUS_PHONES_routerMaster", objNull];
            if (!isNull _mst && {alive _mst} && {_mst isKindOf "bbus_phones_router"}) then {
                _curr = _mst;
            } else {
                // Check Eden-synced target directly on mastermost router
                {
                    if ([_x] call _isTargetClass) exitWith { _root = _x; };
                } forEach (synchronizedObjects _curr);
                _curr = objNull;
            };
        } else {
            _curr = objNull;
        };
    };
    if (isNull _root) then { _root = _lastRouter; };
    _root
};

switch (_mode) do {
    case "RESOLVE_TARGET": {
        if (isNull _a || {!alive _a}) exitWith { objNull };
        if ([_a] call _isTargetClass) exitWith { _a };
        if (_a isKindOf "bbus_phones_router") exitWith { [_a] call _resolveRouter };
        private _conn = _a getVariable ["BBUS_PHONES_connectedModem", objNull];
        if (!isNull _conn && {alive _conn}) then {
            if (_conn isKindOf "bbus_phones_router") exitWith { [_conn] call _resolveRouter };
            if ([_conn] call _isTargetClass) exitWith { _conn };
        };
        objNull
    };

    case "GET_CHAIN_NODES": {
        private _res = [];
        if (isNull _a || {!alive _a}) exitWith { _res };
        private _t = ["RESOLVE_TARGET", _a] call BBUS_PHONES_fnc_routerNet;
        if (!isNull _t) then {
            _res pushBackUnique _t;
            if (_t isKindOf "bbus_phones_pbx_unit") then {
                private _pm = _t getVariable ["BBUS_PHONES_connectedModem", objNull];
                if (!isNull _pm && {alive _pm}) then { _res pushBackUnique _pm; };
            };
        };
        {
            if (_x isKindOf "bbus_phones_router" && {alive _x}) then {
                private _rt = [_x] call _resolveRouter;
                if (!isNull _rt) then { _res pushBackUnique _rt; };
            };
        } forEach (synchronizedObjects _a);
        if (count _res == 0) then {
            private _lr = [_a] call _resolveLanRoot;
            if (!isNull _lr) then { _res pushBackUnique _lr; };
        };
        _res
    };

    case "GET_LAN_ROOT": {
        [_a] call _resolveLanRoot
    };

    case "SAME_LAN": {
        if (isNull _a || {isNull _b} || {!alive _a} || {!alive _b}) exitWith { false };
        private _ra = [_a] call _resolveLanRoot;
        private _rb = [_b] call _resolveLanRoot;
        (!isNull _ra && {!isNull _rb} && {_ra isEqualTo _rb})
    };

    case "GET_GATEWAY_MODEM": {
        if (isNull _a || {!alive _a}) exitWith { objNull };
        private _direct = _a getVariable ["BBUS_PHONES_connectedModem", objNull];
        if (!isNull _direct && {alive _direct} && {_direct isKindOf "bbus_phones_modem_5g" || {_direct isKindOf "bbus_phones_modem_vdsl"}}) exitWith { _direct };
        private _t = ["RESOLVE_TARGET", _a] call BBUS_PHONES_fnc_routerNet;
        if (!isNull _t) then {
            if (_t isKindOf "bbus_phones_modem_5g" || {_t isKindOf "bbus_phones_modem_vdsl"}) exitWith { _t };
            if (_t isKindOf "bbus_phones_pbx_unit") then {
                private _pm = _t getVariable ["BBUS_PHONES_connectedModem", objNull];
                if (!isNull _pm && {alive _pm} && {_pm isKindOf "bbus_phones_modem_5g" || {_pm isKindOf "bbus_phones_modem_vdsl"}}) exitWith { _pm };
            };
        };
        objNull
    };

    case "SET_TARGET": {
        if (isNull _a || {!(_a isKindOf "bbus_phones_router")} || {!([_b] call _isTargetClass)}) exitWith { false };
        _a setVariable ["BBUS_PHONES_routerMaster", objNull, true];
        _a setVariable ["BBUS_PHONES_routerTarget", _b, true];
        true
    };

    case "SET_MASTER": {
        if (isNull _a || {isNull _b} || {_a isEqualTo _b}) exitWith { false };
        if (!(_a isKindOf "bbus_phones_router") || {!(_b isKindOf "bbus_phones_router")}) exitWith { false };
        if ([_a, _b] call _wouldCycle) exitWith { false };
        _a setVariable ["BBUS_PHONES_routerTarget", objNull, true];
        _a setVariable ["BBUS_PHONES_routerMaster", _b, true];
        true
    };

    case "START_CABLE": {
        if (isNull _a || {!alive _a} || {!(_a isKindOf "bbus_phones_router")}) exitWith {};
        private _kind = if (_b isEqualType "") then { _b } else { "MASTER" };
        private _oldEh = missionNamespace getVariable ["BBUS_PHONES_routerCableEh", -1];
        if (_oldEh != -1) then { removeMissionEventHandler ["Draw3D", _oldEh]; };
        missionNamespace setVariable ["BBUS_PHONES_pendingRouterCable", _a];
        missionNamespace setVariable ["BBUS_PHONES_pendingRouterKind", _kind];
        private _msg = if (_kind == "TARGET") then {
            "Select a Modem or PBX within 20m as router target."
        } else {
            "Select another Router within 20m as master."
        };
        [_msg, 5] call BBUS_PHONES_fnc_showHint;
        private _eh = addMissionEventHandler ["Draw3D", {
            private _src = missionNamespace getVariable ["BBUS_PHONES_pendingRouterCable", objNull];
            private _k = missionNamespace getVariable ["BBUS_PHONES_pendingRouterKind", "MASTER"];
            if (isNull _src || {!alive _src} || {(_src distance player) > 20}) exitWith {
                ["CANCEL_CABLE"] call BBUS_PHONES_fnc_routerNet;
                ["Router cable cancelled (exceeded 20m limit).", 4] call BBUS_PHONES_fnc_showHint;
            };
            private _p1 = (getPosATL _src) vectorAdd [0, 0, 0.35];
            private _p2 = (getPosATL player) vectorAdd [0, 0, 1.0];
            private _col = if (_k == "TARGET") then { [0.2, 1.0, 0.35, 1] } else { [0.1, 0.75, 1.0, 1] };
            drawLine3D [_p1, _p2, _col];
        }];
        missionNamespace setVariable ["BBUS_PHONES_routerCableEh", _eh];
    };

    case "FINISH_CABLE": {
        private _src = missionNamespace getVariable ["BBUS_PHONES_pendingRouterCable", objNull];
        private _kind = missionNamespace getVariable ["BBUS_PHONES_pendingRouterKind", "MASTER"];
        if (isNull _src || {isNull _a} || {_src isEqualTo _a}) exitWith {};
        if ((_src distance _a) > 20) exitWith {
            ["Cable too long (max 20m)!", 4] call BBUS_PHONES_fnc_showHint;
            ["CANCEL_CABLE"] call BBUS_PHONES_fnc_routerNet;
        };
        if (_kind == "TARGET") then {
            if !(["SET_TARGET", _src, _a] call BBUS_PHONES_fnc_routerNet) exitWith {
                ["Invalid target (must be a Modem or PBX).", 4] call BBUS_PHONES_fnc_showHint;
            };
            playSound "ComputerInit1";
            ["Router target set!", 4] call BBUS_PHONES_fnc_showHint;
        } else {
            if !(["SET_MASTER", _src, _a] call BBUS_PHONES_fnc_routerNet) exitWith {
                ["Cannot set master (loop detected or invalid router).", 4] call BBUS_PHONES_fnc_showHint;
            };
            playSound "ComputerInit1";
            ["Router master set!", 4] call BBUS_PHONES_fnc_showHint;
        };
        ["CANCEL_CABLE"] call BBUS_PHONES_fnc_routerNet;
    };

    case "CANCEL_CABLE": {
        private _eh = missionNamespace getVariable ["BBUS_PHONES_routerCableEh", -1];
        if (_eh != -1) then { removeMissionEventHandler ["Draw3D", _eh]; };
        missionNamespace setVariable ["BBUS_PHONES_routerCableEh", -1];
        missionNamespace setVariable ["BBUS_PHONES_pendingRouterCable", objNull];
        missionNamespace setVariable ["BBUS_PHONES_pendingRouterKind", ""];
    };

    case "START_VDSL_CABLE": {
        if (isNull _a || {!alive _a} || {!(_a isKindOf "bbus_phones_modem_vdsl")}) exitWith {};
        private _oldEh = missionNamespace getVariable ["BBUS_PHONES_vdslCableEh", -1];
        if (_oldEh != -1) then { removeMissionEventHandler ["Draw3D", _oldEh]; };
        missionNamespace setVariable ["BBUS_PHONES_pendingVdslModem", _a];
        ["VDSL cable started (unlimited range) — connect to a VDSL Provider.", 5] call BBUS_PHONES_fnc_showHint;
        private _eh = addMissionEventHandler ["Draw3D", {
            private _src = missionNamespace getVariable ["BBUS_PHONES_pendingVdslModem", objNull];
            if (isNull _src || {!alive _src}) exitWith { ["CANCEL_VDSL_CABLE"] call BBUS_PHONES_fnc_routerNet; };
            private _p1 = (getPosATL _src) vectorAdd [0, 0, 0.25];
            private _p2 = (getPosATL player) vectorAdd [0, 0, 1.0];
            drawLine3D [_p1, _p2, [0.95, 0.65, 0.15, 1]];
        }];
        missionNamespace setVariable ["BBUS_PHONES_vdslCableEh", _eh];
    };

    case "FINISH_VDSL_CABLE": {
        private _m = missionNamespace getVariable ["BBUS_PHONES_pendingVdslModem", objNull];
        if (isNull _m || {isNull _a} || {!(_a isKindOf "bbus_phones_vdsl_provider")}) exitWith {};
        _m setVariable ["BBUS_PHONES_vdslProvider", _a, true];
        ["CANCEL_VDSL_CABLE"] call BBUS_PHONES_fnc_routerNet;
        playSound "ComputerInit1";
        ["VDSL Modem connected to VDSL Provider!", 4] call BBUS_PHONES_fnc_showHint;
    };

    case "CANCEL_VDSL_CABLE": {
        private _eh = missionNamespace getVariable ["BBUS_PHONES_vdslCableEh", -1];
        if (_eh != -1) then { removeMissionEventHandler ["Draw3D", _eh]; };
        missionNamespace setVariable ["BBUS_PHONES_vdslCableEh", -1];
        missionNamespace setVariable ["BBUS_PHONES_pendingVdslModem", objNull];
    };

    case "SHOW_CONNECTIONS": {
        if (isNull _a || {!alive _a}) exitWith {};
        private _oldEh = missionNamespace getVariable ["BBUS_PHONES_routerShowEh", -1];
        if (_oldEh != -1) then { removeMissionEventHandler ["Draw3D", _oldEh]; };
        missionNamespace setVariable ["BBUS_PHONES_routerShowObj", _a];
        missionNamespace setVariable ["BBUS_PHONES_routerShowUntil", diag_tickTime + 5];
        private _eh = addMissionEventHandler ["Draw3D", {
            private _obj = missionNamespace getVariable ["BBUS_PHONES_routerShowObj", objNull];
            private _until = missionNamespace getVariable ["BBUS_PHONES_routerShowUntil", 0];
            if (isNull _obj || {diag_tickTime > _until}) exitWith {
                private _id = missionNamespace getVariable ["BBUS_PHONES_routerShowEh", -1];
                if (_id != -1) then { removeMissionEventHandler ["Draw3D", _id]; };
                missionNamespace setVariable ["BBUS_PHONES_routerShowEh", -1];
            };
            private _p1 = (getPosATL _obj) vectorAdd [0, 0, 0.35];
            private _tgt = _obj getVariable ["BBUS_PHONES_routerTarget", objNull];
            private _mst = _obj getVariable ["BBUS_PHONES_routerMaster", objNull];

            if (!isNull _tgt && {alive _tgt}) then {
                private _col = if (_tgt isKindOf "bbus_phones_pbx_unit") then { [1.0, 0.85, 0.2, 1] } else { [0.2, 1.0, 0.35, 1] };
                private _p2 = (getPosATL _tgt) vectorAdd [0, 0, 0.35];
                drawLine3D [_p1, _p2, _col];
                drawIcon3D ["\a3\ui_f\data\map\markers\military\dot_ca.paa", _col, _p2, 0.65, 0.65, 0, format ["TARGET: %1", typeOf _tgt], 1, 0.03, "TahomaB"];
            };
            if (!isNull _mst && {alive _mst}) then {
                private _p2 = (getPosATL _mst) vectorAdd [0, 0, 0.35];
                private _root = ["RESOLVE_TARGET", _obj] call BBUS_PHONES_fnc_routerNet;
                private _lbl = if (!isNull _root) then { format ["MASTER (-> %1)", typeOf _root] } else { "MASTER (NO TARGET)" };
                drawLine3D [_p1, _p2, [0.1, 0.75, 1.0, 1]];
                drawIcon3D ["\a3\ui_f\data\map\markers\military\dot_ca.paa", [0.1, 0.75, 1.0, 1], _p2, 0.65, 0.65, 0, _lbl, 1, 0.03, "TahomaB"];
            };
            // Show slave routers pointing to this router
            {
                if (alive _x && {(_x getVariable ["BBUS_PHONES_routerMaster", objNull]) isEqualTo _obj}) then {
                    private _ps = (getPosATL _x) vectorAdd [0, 0, 0.35];
                    drawLine3D [_p1, _ps, [0.6, 0.85, 1.0, 0.85]];
                    drawIcon3D ["\a3\ui_f\data\map\markers\military\dot_ca.paa", [0.6, 0.85, 1.0, 0.85], _ps, 0.5, 0.5, 0, "SLAVE", 1, 0.025, "TahomaB"];
                };
            } forEach (allMissionObjects "bbus_phones_router");
        }];
        missionNamespace setVariable ["BBUS_PHONES_routerShowEh", _eh];
        ["Showing router connections for 5 seconds.", 3] call BBUS_PHONES_fnc_showHint;
    };
};
