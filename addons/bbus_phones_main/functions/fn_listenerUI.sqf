/*
 * BBUS_PHONES_fnc_listenerUI (Client)
 * Unified SIGINT Listener UI controller for Cell, Sat, and RF listeners (active calls, battery,
 * tune-in for unencrypted calls, and captured logs/SMS dialog).
 *
 * Params:
 *   0: _cmd (String) — "OPEN" | "OPEN_LOGS" | "REFRESH_LOGS" | "REFRESH" |
 *                      "TOGGLE_POWER" | "LISTEN" | "STOP_LISTEN"
 *   1: _arg (Object) — Listener object (used on OPEN)
 */
// Unified SIGINT Listener Active Calls UI Controller
// - Cell Listener: lists active cell calls passing through any tower within range + bearing; tune-in (respects T3+ encryption).
// - Sat Listener:  lists active sat calls within range + bearing; tune-in (respects T3+ encryption).
// - RF Listener:   lists active transmissions within range + bearing ONLY (cannot tune in).
params ["_cmd", ["_arg", objNull]];

if (_cmd in ["OPEN", "OPEN_LOGS"] && {_arg isEqualType objNull} && {!isNull _arg}) then {
    uiNamespace setVariable ["BBUS_PHONES_activeListenerObj", _arg];
};
private _listener = uiNamespace getVariable ["BBUS_PHONES_activeListenerObj", objNull];
if (isNull _listener && {_cmd != "STOP_LISTEN"}) exitWith {};

private _refresh = {
    lbClear 9752;
    private _band = getText (configFile >> "CfgVehicles" >> typeOf _listener >> "bbus_phones_listenBand");
    private _towerRng = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
    private _cfgRng = getNumber (configFile >> "CfgVehicles" >> typeOf _listener >> "bbus_phones_listenRange");
    private _maxRng = _cfgRng max _towerRng;

    private _title = switch (_band) do {
        case "sat": { "SAT LISTENER — ACTIVE CALLS" };
        case "rf":  { "RF LISTENER — BEARINGS ONLY (NO RX)" };
        default     { "CELL LISTENER — ACTIVE CALLS" };
    };
    private _bat = [_listener] call BBUS_PHONES_fnc_updateListenerBattery;
    private _batPct = round ((_bat / 600) * 100);
    private _isOn = _listener getVariable ["BBUS_PHONES_powerOn", false];
    ctrlSetText [9751, format ["%1  |  BAT: %2%% [%3]", _title, _batPct, if (_isOn) then {"ON"} else {"OFF"}]];
    ctrlSetText [9757, if (_isOn) then { "PWR: ON" } else { "PWR: OFF" }];
    if (!_isOn) exitWith {
        lbAdd [9752, format ["(powered off — recharging | %1%%)", _batPct]];
        uiNamespace setVariable ["BBUS_PHONES_listenerCallsList", []];
        ctrlEnable [9754, false];
        ctrlSetText [9753, format ["POWERED OFF | BAT %1%%", _batPct, round _bat]];
    };

    // RF Listener cannot tune in — show bearing only
    private _canRx = (_band != "rf");
    ctrlEnable [9754, _canRx];
    ctrlShow [9754, _canRx];
    ctrlShow [9755, _canRx];
    if (!_canRx) then { ctrlSetText [9753, "BEARING ONLY — NO RX"]; };

    // Collect towers in range for cell listener
    private _towersInRng = if (_band == "cell") then {
        (allMissionObjects "bbus_phones_cell_tower") select {
            alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_listener distance _x) <= _maxRng}
        }
    } else { [] };

    private _list = [];
    if (!isNil "BBUS_PHONES_activeCalls") then {
        {
            _y params ["_fromId", "_toId", "_freq", "_q", "_st", "_cat", "_nid", "_route", ["_t0", 0], ["_tCat", ""], ["_tNid", ""], ["_toDisp", ""]];
            private _showTo = if (_toDisp != "") then { _toDisp } else { _toId };
            private _match = false;
            private _brgObj = objNull;

            if (_band == "cell" && {_cat == "cell" || {(_cat == "pbx" && {count (_route select { !isNull _x && {_x isKindOf "bbus_phones_modem_5g"} }) > 0})}}) then {
                private _hit = _route select { !isNull _x && {(_x in _towersInRng) || {(_listener distance _x) <= _maxRng}} };
                if (count _hit > 0) then { _match = true; _brgObj = _hit # 0; };
            };
            if (_band == "sat" && {_cat == "sat"}) then {
                private _hit = _route select { !isNull _x && {(_listener distance _x) <= _maxRng} };
                if (count _hit > 0) then { _match = true; _brgObj = _hit # 0; };
            };
            if (_band == "rf") then {
                private _hit = _route select { !isNull _x && {(_listener distance _x) <= _maxRng} };
                if (count _hit > 0) then { _match = true; _brgObj = _hit # 0; };
            };

            if (_match) then {
                private _brg = if (!isNull _brgObj) then { round (_listener getDir _brgObj) } else { 0 };
                private _durSec = if (_t0 > 0) then { round ((diag_tickTime - _t0) max 0) } else { 0 };
                private _durStr = if (_durSec < 60) then { format ["%1s", _durSec] } else { format ["%1m %2s", floor (_durSec / 60), _durSec mod 60] };
                _list pushBack [_fromId, _showTo, _freq, _q, _cat, _brg];
                if (_band == "rf") then {
                    if (_q == "HD") then {
                        lbAdd [9752, format ["TX [ENCRYPTED - T3+] | BRG %1 deg | %2", _brg, _durStr]];
                    } else {
                        lbAdd [9752, format ["TX %1 MHz [CLEAR] | BRG %2 deg | %3<->%4 | %5", _freq, _brg, _fromId, _showTo, _durStr]];
                    };
                } else {
                    if (_q == "HD") then {
                        lbAdd [9752, format ["[ENCRYPTED - T3+] (%1) | BRG %2 deg | %3", toUpper _cat, _brg, _durStr]];
                    } else {
                        lbAdd [9752, format ["%1<->%2 [%3] | BRG %4 deg | %5", _fromId, _showTo, _q, _brg, _durStr]];
                    };
                };
            };
        } forEach BBUS_PHONES_activeCalls;
    };

    // RF Listener: also detect actively keyed TFAR radios and live FM transmitters
    if (_band == "rf") then {
        {
            if (alive _x && {(_listener distance _x) <= _maxRng} && {(_x getVariable ["tf_isSpeaking", false]) || {(_x getVariable ["BBUS_PHONES_activeCallFreq", ""]) != ""}}) then {
                private _b = round (_listener getDir _x);
                lbAdd [9752, format ["RF TX [KEYED] | BRG %1 deg", _b]];
                _list pushBack ["RF", "TX", "", "LQ", "rf", _b];
            };
        } forEach allUnits;
        {
            if (alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]} && {(_listener distance _x) <= _maxRng}) then {
                private _b = round (_listener getDir _x);
                private _f = _x getVariable ["BBUS_PHONES_fmFreq", "98.50"];
                lbAdd [9752, format ["FM TX %1 MHz | BRG %2 deg", _f, _b]];
                _list pushBack ["FM", _f, _f, "LQ", "rf", _b];
            };
        } forEach (allMissionObjects "bbus_phones_fm_transmitter");
    } else {
        // Cell/Sat Listeners: show SMS captured ONLY while this listener was powered ON
        private _capSms = _listener getVariable ["BBUS_PHONES_capturedSms", []];
        {
            _x params ["_sFrom", "_sTo", "_sTxt", "_sType", "_sQ", "_sCat", "_sObj"];
            if (_sCat == _band) then {
                private _b = if (!isNull _sObj) then { round (_listener getDir _sObj) } else { 0 };
                if (_sQ == "HD") then {
                    lbAdd [9752, format ["%1 [ENCRYPTED - T3+] | BRG %2 deg", _sType, _b]];
                } else {
                    lbAdd [9752, format ["%1 %2->%3: %4 | BRG %5 deg", _sType, _sFrom, _sTo, _sTxt select [0, 24], _b]];
                };
                _list pushBack [_sFrom, _sTo, "", _sQ, _sCat, _b];
            };
        } forEach _capSms;
    };

    // Detect active jammers within listener range
    private _jamClasses = switch (_band) do {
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
                lbAdd [9752, format ["JAMMER [%1] | BRG %2 deg", _jType, _jBrg]];
                _list pushBack ["JAMMER", _jType, "", "HD", "jammer", _jBrg];
            };
        } forEach (allMissionObjects _x);
    } forEach _jamClasses;

    uiNamespace setVariable ["BBUS_PHONES_listenerCallsList", _list];
    if (count _list == 0) then { lbAdd [9752, "(no active in-range signals)"]; };
};

switch (_cmd) do {
    case "OPEN": {
        createDialog "BBUS_PHONES_Listener_Dialog";
        playSound "click";
        call _refresh;
    };
    case "OPEN_LOGS": {
        createDialog "BBUS_PHONES_ListenerLogs_Dialog";
        playSound "click";
        ["REFRESH_LOGS"] call BBUS_PHONES_fnc_listenerUI;
    };
    case "REFRESH_LOGS": {
        if (isNull (findDisplay 9760)) exitWith {};
        private _band = getText (configFile >> "CfgVehicles" >> typeOf _listener >> "bbus_phones_listenBand");
        ctrlSetText [9761, format ["%1 LISTENER — LOGS & SNAPSHOTS", toUpper _band]];
        lbClear 9762;
        private _calls = _listener getVariable ["BBUS_PHONES_callLog", []];
        private _snaps = _listener getVariable ["BBUS_PHONES_scanResults", []];
        private _capSms = _listener getVariable ["BBUS_PHONES_capturedSms", []];
        if (count _calls > 0) then {
            lbAdd [9762, "=== LOGGED CALLS (DURATION) ==="];
            {
                _x params ["_ts", "_cf", "_ct", "_cc", "_cq", "_cb", "_cdur"];
                private _dStr = if (_cdur < 60) then { format ["%1s", _cdur] } else { format ["%1m %2s", floor (_cdur / 60), _cdur mod 60] };
                if (_cq == "HD") then {
                    lbAdd [9762, format ["[ENCRYPTED] (%1) | BRG %2 deg | %3", toUpper _cc, _cb, _dStr]];
                } else {
                    lbAdd [9762, format ["%1<->%2 (%3) | BRG %4 deg | %5", _cf, _ct, toUpper _cc, _cb, _dStr]];
                };
            } forEach _calls;
        };
        if (count _capSms > 0) then {
            lbAdd [9762, "=== CAPTURED SMS ==="];
            {
                _x params ["_sf", "_st", "_stxt", "_stype", "_sq", "_scat", "_sobj"];
                private _sb = if (!isNull _sobj) then { round (_listener getDir _sobj) } else { 0 };
                if (_sq == "HD") then {
                    lbAdd [9762, format ["%1 [ENCRYPTED] | BRG %2 deg", _stype, _sb]];
                } else {
                    lbAdd [9762, format ["%1 %2->%3: %4 | BRG %5 deg", _stype, _sf, _st, _stxt select [0, 32], _sb]];
                };
            } forEach _capSms;
        };
        if (count _snaps > 0) then {
            lbAdd [9762, "=== SNAPSHOT ==="];
            { lbAdd [9762, _x]; } forEach _snaps;
        };
        if (count _calls == 0 && {count _capSms == 0} && {count _snaps == 0}) then {
            lbAdd [9762, "(no captured logs or snapshots yet)"];
        };
    };
    case "REFRESH": {
        playSound "ClickSoft";
        call _refresh;
    };
    case "TOGGLE_POWER": {
        private _bat = [_listener] call BBUS_PHONES_fnc_updateListenerBattery;
        private _curOn = _listener getVariable ["BBUS_PHONES_powerOn", false];
        if (!_curOn && {_bat <= 0}) exitWith {
            playSound "ComputerCriticalBeep";
            ctrlSetText [9753, "BATTERY DEPLETED (0%)"];
        };
        _listener setVariable ["BBUS_PHONES_powerOn", !_curOn, true];
        _listener setVariable ["BBUS_PHONES_batteryTs", time, true];
        [_listener] call BBUS_PHONES_fnc_setDeviceScreen;
        playSound (if (!_curOn) then { "ComputerInit1" } else { "kestrel4500_exit_button_click" });
        call _refresh;
    };
    case "LISTEN": {
        private _band = getText (configFile >> "CfgVehicles" >> typeOf _listener >> "bbus_phones_listenBand");
        if (_band == "rf") exitWith {
            playSound "ComputerCriticalBeep";
            ctrlSetText [9753, "RF LISTENER: BEARING ONLY"];
        };
        private _list = uiNamespace getVariable ["BBUS_PHONES_listenerCallsList", []];
        private _idx = _arg;
        if (_idx < 0 || {_idx >= count _list}) exitWith { ctrlSetText [9753, "SELECT A CALL"]; };
        (_list # _idx) params ["_f", "_t", "_freq", "_q"];
        if (_q == "HD") exitWith {
            playSound "ComputerCriticalBeep";
            ctrlSetText [9753, "CANNOT LISTEN: ENCRYPTED (T3+)"];
        };
        ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
        ["LINK", _freq, 8, false, false] call BBUS_PHONES_fnc_linkPhoneRadio;
        playSound "ComputerInit2";
        player setVariable ["BBUS_PHONES_listenerRx", true];
        ctrlSetText [9753, format ["LISTENING: %1<->%2", _f, _t]];
    };
    case "STOP_LISTEN": {
        if (player getVariable ["BBUS_PHONES_listenerRx", false]) then {
            player setVariable ["BBUS_PHONES_listenerRx", false];
            ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
            playSound "kestrel4500_exit_button_click";
        };
        if (!isNull (findDisplay 9750)) then {
            ctrlSetText [9753, "NOT LISTENING"];
        };
    };
};
