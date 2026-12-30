// Unified SIGINT Listener Active Calls UI Controller
// - Cell Listener: lists active cell calls passing through any tower within range + bearing; tune-in (respects T3+ encryption).
// - Sat Listener:  lists active sat calls within range + bearing; tune-in (respects T3+ encryption).
// - RF Listener:   lists active transmissions within range + bearing ONLY (cannot tune in).
params ["_cmd", ["_arg", objNull]];

if (_cmd == "OPEN" && {_arg isEqualType objNull}) then {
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
    ctrlSetText [9751, _title];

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
                _list pushBack [_fromId, _showTo, _freq, _q, _cat, _brg];
                if (_band == "rf") then {
                    if (_q == "HD") then {
                        lbAdd [9752, format ["TX [ENCRYPTED - T3+] | BRG %1 deg", _brg]];
                    } else {
                        lbAdd [9752, format ["TX %1 MHz [CLEAR] | BRG %2 deg | %3<->%4", _freq, _brg, _fromId, _showTo]];
                    };
                } else {
                    if (_q == "HD") then {
                        lbAdd [9752, format ["[ENCRYPTED - T3+] (%1) | BRG %2 deg", toUpper _cat, _brg]];
                    } else {
                        lbAdd [9752, format ["%1<->%2 [%3] | BRG %4 deg", _fromId, _showTo, _q, _brg]];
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
                lbAdd [9752, format ["RF TX [KEYED] | BRG %1 deg | %2m", _b, round (_listener distance _x)]];
                _list pushBack ["RF", "TX", "", "LQ", "rf", _b];
            };
        } forEach allUnits;
        {
            if (alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]} && {(_listener distance _x) <= _maxRng}) then {
                private _b = round (_listener getDir _x);
                private _f = _x getVariable ["BBUS_PHONES_fmFreq", "98.50"];
                lbAdd [9752, format ["FM TX %1 MHz | BRG %2 deg | %3m", _f, _b, round (_listener distance _x)]];
                _list pushBack ["FM", _f, _f, "LQ", "rf", _b];
            };
        } forEach (allMissionObjects "bbus_phones_fm_transmitter");
    } else {
        // Cell/Sat Listeners: catch recent SMS matching band (respects T3+ encryption)
        if (!isNil "BBUS_PHONES_recentSmsLog") then {
            {
                _x params ["_sFrom", "_sTo", "_sTxt", "_sType", "_sQ", "_sCat", "_sObj"];
                if (_sCat == _band && {!isNull _sObj} && {(_listener distance _sObj) <= _maxRng}) then {
                    private _b = round (_listener getDir _sObj);
                    if (_sQ == "HD") then {
                        lbAdd [9752, format ["%1 [ENCRYPTED - T3+] | BRG %2 deg", _sType, _b]];
                    } else {
                        lbAdd [9752, format ["%1 %2->%3: %4 | BRG %5 deg", _sType, _sFrom, _sTo, _sTxt select [0, 24], _b]];
                    };
                    _list pushBack [_sFrom, _sTo, "", _sQ, _sCat, _b];
                };
            } forEach BBUS_PHONES_recentSmsLog;
        };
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
                private _jDist = round (_listener distance _x);
                private _cfgR = getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_jamRadius");
                private _effR = round ((_x getVariable ["BBUS_PHONES_jamRadius", _cfgR]) * ((1 - ((damage _x) min 1 max 0)) ^ 3));
                lbAdd [9752, format ["JAMMER [%1] | BRG %2 deg | %3m (R:%4m)", _jType, _jBrg, _jDist, _effR]];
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
    case "REFRESH": {
        playSound "ClickSoft";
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
