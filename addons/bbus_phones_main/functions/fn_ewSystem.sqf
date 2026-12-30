/*
 * Electronic Warfare System
 * Modes:
 *   "IS_JAMMED"     : [_band, _pos] -> true if inside alive, powered jammer (cubic damage falloff)
 *   "INSTALL_TAP"   : [_targetObj, _player] -> installs bbus_phones_ew_tap magazine onto object
 *   "ACTIVATE_SCAN" : [_listenerObj, _player] -> non-blocking async scan (in-range towers, connected DBs, active calls)
 *   "VIEW_LOGS"     : [_listenerObj] -> shows latest SIGINT findings
 */
params ["_mode", "_obj", ["_arg", objNull]];

if (isNil "BBUS_PHONES_fnc_updateListenerBattery") then {
    BBUS_PHONES_fnc_updateListenerBattery = {
        params ["_lis"];
        if (isNull _lis) exitWith { 0 };
        private _maxBat = 600;
        private _bat = _lis getVariable ["BBUS_PHONES_battery", _maxBat];
        private _lastTs = _lis getVariable ["BBUS_PHONES_batteryTs", time];
        private _isOn = _lis getVariable ["BBUS_PHONES_powerOn", false];
        private _dt = (time - _lastTs) max 0;
        if (_isOn) then {
            _bat = (_bat - _dt) max 0;
            if (_bat <= 0) then {
                _lis setVariable ["BBUS_PHONES_powerOn", false, true];
            };
        } else {
            _bat = (_bat + (_dt * 1.1)) min _maxBat;
        };
        _lis setVariable ["BBUS_PHONES_battery", _bat, true];
        _lis setVariable ["BBUS_PHONES_batteryTs", time, true];
        _bat
    };
};

switch (_mode) do {
    case "IS_JAMMED": {
        private _band = _obj; // "cell" | "sat" | "wifi"
        private _pos  = _arg;
        private _cls = switch (_band) do {
            case "cell": { "bbus_phones_jammer_cell" };
            case "sat":  { "bbus_phones_jammer_sat" };
            default      { "bbus_phones_jammer_wifi" };
        };
        private _jammed = false;
        {
            // Jammers stop jamming when destroyed or powered OFF (spawn OFF by default)
            if (alive _x && {_x getVariable ["BBUS_PHONES_powerOn", false]}) then {
                private _t = _x getVariable ["BBUS_PHONES_jamTier", getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_jamTier")];
                private _maxCap = if (_t >= 2) then { 1500 } else { 500 };
                private _cfgR = getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_jamRadius");
                private _maxR = ((_x getVariable ["BBUS_PHONES_jamRadius", _cfgR]) min _maxCap) max 0;
                // Cubic damage falloff: effectiveRange = maxRange * (1 - damage)^3
                private _dmg  = (damage _x) min 1 max 0;
                private _effR = _maxR * ((1 - _dmg) ^ 3);
                if (_effR > 0 && {(_pos distance _x) <= _effR}) exitWith { _jammed = true; };
            };
        } forEach (allMissionObjects _cls);
        _jammed
    };

    case "INSTALL_TAP": {
        if (!isServer || {isNull _obj}) exitWith {};
        _obj setVariable ["BBUS_PHONES_tapped", true, true];
        _obj setVariable ["BBUS_PHONES_tapOwner", _arg, true];
        ["Tap bug installed.", 4] remoteExecCall ["BBUS_PHONES_fnc_showHint", _arg];
    };

    case "REMOVE_TAP": {
        if (!isServer || {isNull _obj}) exitWith {};
        if !(_obj getVariable ["BBUS_PHONES_tapped", false]) exitWith {};
        _obj setVariable ["BBUS_PHONES_tapped", false, true];
        _obj setVariable ["BBUS_PHONES_tapOwner", objNull, true];
        if (!isNull _arg) then {
            ["Tap bug removed.", 4] remoteExecCall ["BBUS_PHONES_fnc_showHint", _arg];
        };
    };

    case "ACTIVATE_SCAN": {
        if (!isServer || {isNull _obj}) exitWith {};
        if (_obj getVariable ["BBUS_PHONES_scanning", false]) exitWith {
            ["Capturing snapshot...", 4] remoteExecCall ["BBUS_PHONES_fnc_showHint", _arg];
        };

        private _band = getText (configFile >> "CfgVehicles" >> typeOf _obj >> "bbus_phones_listenBand");
        private _dur  = getNumber (configFile >> "CfgVehicles" >> typeOf _obj >> "bbus_phones_scanDuration");
        private _rng  = getNumber (configFile >> "CfgVehicles" >> typeOf _obj >> "bbus_phones_listenRange");
        _dur = 0.05;
        // Default listeners to one cell tower range (BBUS_PHONES_cellTowerRange, 3500m) if unset
        private _towerRng = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
        if (_rng <= 0) then { _rng = _towerRng; };

        _obj setVariable ["BBUS_PHONES_scanning", true, true];
        [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
        [format ["%1 scan started (~%2s, %3m). Leave device running.", toUpper _band, _dur, _rng], 5] remoteExecCall ["BBUS_PHONES_fnc_showHint", _arg];

        [{
            params ["_listener", "_b", "_starter", "_maxRng"];
            if (isNull _listener || {!alive _listener}) exitWith {};
            private _findings = [];
            private _towerRng = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
            private _callScanRng = _maxRng max _towerRng;

            if (_b == "cell") then {
                // Only alive, powered towers within listener range
                private _inRangeNets = [];
                {
                    if (alive _x && {_x getVariable ["BBUS_PHONES_powerOn", true]} && {(_listener distance _x) <= _maxRng}) then {
                        private _nid = _x getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                        _inRangeNets pushBackUnique _nid;
                        private _brg = round (_listener getDir _x);
                        _findings pushBack format ["Tower %1 | BRG %2 deg", _nid, _brg];
                    };
                } forEach (allMissionObjects "bbus_phones_cell_tower");

                // Only connected databases matching in-range towers (or Data Centre itself in range)
                {
                    private _dc = _x;
                    if (alive _dc && {_dc getVariable ["BBUS_PHONES_powerOn", true]}) then {
                        private _nid = _dc getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                        if (_nid in _inRangeNets || {(_listener distance _dc) <= _maxRng}) then {
                            private _db = BBUS_PHONES_cellDatabases getOrDefault [_nid, createHashMap];
                            private _nums = keys _db;
                            if (count _nums > 0) then {
                                private _brg = round (_listener getDir _dc);
                                _findings pushBack format ["DB %1 | BRG %2 deg: %3", _nid, _brg, _nums joinString ", "];
                            };
                        };
                    };
                } forEach (allMissionObjects "bbus_phones_cell_datacentre");

                // Active cell calls within one tower range of the laptop (T3+ HD calls are encrypted!)
                {
                    _y params ["_fromId", "_toId", "_freq", "_q", "_st", "_cat", "_nid", "_route", ["_t0", 0], ["_tCat", ""], ["_tNid", ""], ["_toDisp", ""]];
                    private _showTo = if (_toDisp != "") then { _toDisp } else { _toId };
                    private _inRng = (_route select { !isNull _x && {(_listener distance _x) <= _callScanRng} });
                    if (_cat == "cell" && {count _inRng > 0}) then {
                        private _nearObj = _inRng # 0;
                        private _brg = round (_listener getDir _nearObj);
                        if (_q == "HD") then {
                            _findings pushBack format ["CALL [ENCRYPTED - T3+] | BRG %1 deg", _brg];
                        } else {
                            _findings pushBack format ["CALL %1<->%2 | BRG %3 deg", _fromId, _showTo, _brg];
                        };
                    };
                } forEach BBUS_PHONES_activeCalls;
            };

            if (_b == "sat") then {
                {
                    _y params ["_fromId", "_toId", "_freq", "_q", "_st", "_cat", "_nid", "_route"];
                    private _inRng = (_route select { !isNull _x && {(_listener distance _x) <= _callScanRng} });
                    if (_cat == "sat" && {count _inRng > 0}) then {
                        private _nearObj = _inRng # 0;
                        private _brg = round (_listener getDir _nearObj);
                        private _txt = if (_q == "HD") then {
                            format ["SAT CALL [ENCRYPTED - T3+] | BRG %1 deg", _brg]
                        } else {
                            format ["SAT %1<->%2 | BRG %3 deg", _fromId, _toId, _brg]
                        };
                        _findings pushBack _txt;
                    };
                } forEach BBUS_PHONES_activeCalls;
            };

            if (_b == "rf") then {
                {
                    _y params ["_fromId", "_toId", "_freq", "_q", "_st", "_cat", "_nid", "_route"];
                    private _inRng = (_route select { !isNull _x && {(_listener distance _x) <= _callScanRng} });
                    if (count _inRng > 0) then {
                        private _nearObj = _inRng # 0;
                        private _brg = round (_listener getDir _nearObj);
                        private _msg = if (_q == "HD") then {
                            format ["TX [ENCRYPTED - T3+] | BRG %1 deg", _brg]
                        } else {
                            format ["TX %1 MHz [CLEAR] | BRG %2 deg: %3<->%4", _freq, _brg, _fromId, _toId]
                        };
                        _findings pushBack _msg;
                    };
                } forEach BBUS_PHONES_activeCalls;
            };

            // Locate active jammers within listener range
            private _jamClasses = switch (_b) do {
                case "cell": { ["bbus_phones_jammer_cell"] };
                case "sat":  { ["bbus_phones_jammer_sat"] };
                default      { ["bbus_phones_jammer_cell", "bbus_phones_jammer_sat", "bbus_phones_jammer_wifi"] };
            };
            {
                {
                    if (alive _x && {_x getVariable ["BBUS_PHONES_powerOn", false]} && {(_listener distance _x) <= _maxRng}) then {
                        private _jType = switch (typeOf _x) do {
                            case "bbus_phones_jammer_cell": { "CELL" };
                            case "bbus_phones_jammer_sat":  { "SAT" };
                            default                        { "WI-FI" };
                        };
                        private _jBrg = round (_listener getDir _x);
                        private _jDist = round (_listener distance _x);
                        private _cfgR = getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_jamRadius");
                        private _effR = round ((_x getVariable ["BBUS_PHONES_jamRadius", _cfgR]) * ((1 - ((damage _x) min 1 max 0)) ^ 3));
                        _findings pushBack format ["JAMMER [%1] | BRG %2 deg", _jType, _jBrg];
                    };
                } forEach (allMissionObjects _x);
            } forEach _jamClasses;

            if (count _findings == 0) then { _findings pushBack "No in-range signals detected."; };
            _listener setVariable ["BBUS_PHONES_scanResults", _findings, true];
            _listener setVariable ["BBUS_PHONES_scanning", false, true];
            [_listener] call BBUS_PHONES_fnc_setDeviceScreen;
            if (!isNull _starter) then {
                [format ["[%1 LISTENER] Scan complete — check device logs!", toUpper _b], 5] remoteExecCall ["BBUS_PHONES_fnc_showHint", _starter];
            };
        }, [_obj, _band, _arg, _rng], _dur] call CBA_fnc_waitAndExecute;
    };

    case "VIEW_LOGS": {
        ["OPEN_LOGS", _obj] call BBUS_PHONES_fnc_listenerUI;
    };
};
