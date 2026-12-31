/*
 * BBUS_PHONES_fnc_tapUI (Client)
 * Physical wiretap receiver UI controller — scans tapped devices within 50m and tunes into active calls
 * (T3+ HD calls appear encrypted).
 *
 * Params:
 *   0: _cmd (String) — "OPEN" | "REFRESH" | "LISTEN" | "STOP_LISTEN"
 *   1: _idx (Number) — Selected list index
 */
// Tap Receiver UI Controller — Scans tapped devices within 50m & listens to active calls (T3+ HD calls are encrypted!)
params ["_cmd", ["_idx", -1]];

private _tappableClasses = [
    "bbus_phones_cell_datacentre", "bbus_phones_cell_tower", "bbus_phones_sat_relay",
    "bbus_phones_modem_5g", "bbus_phones_modem_vdsl", "bbus_phones_pbx_unit",
    "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
    "bbus_phones_sat_deployed", "bbus_phones_landline_phone", "bbus_phones_payphone"
];

private _refresh = {
    lbClear 9701;
    lbClear 9702;

    private _tappedNearby = [];
    {
        private _cls = _x;
        {
            private _d = player distance _x;
            if (_d <= 50 && {_x getVariable ["BBUS_PHONES_tapped", false]}) then {
                _tappedNearby pushBack _x;
                private _tLabel = switch (_cls) do {
                    case "bbus_phones_cell_datacentre": { "CELL DC" };
                    case "bbus_phones_cell_tower":      { "CELL TOWER" };
                    case "bbus_phones_sat_relay":       { "SAT RELAY" };
                    case "bbus_phones_modem_5g":        { "5G MODEM" };
                    case "bbus_phones_modem_vdsl":      { "VDSL MODEM" };
                    case "bbus_phones_pbx_unit":        { "PBX" };
                    case "bbus_phones_phone_analogue":  { "ANALOGUE PHONE" };
                    case "bbus_phones_phone_sip_t2":    { "SIP T2" };
                    case "bbus_phones_phone_sip_t3":    { "SIP T3" };
                    case "bbus_phones_phone_sip_t4":    { "SIP T4" };
                    case "bbus_phones_sat_deployed":    { "CoSat-P" };
                    case "bbus_phones_landline_phone":  { "LANDLINE" };
                    case "bbus_phones_payphone":        { "PAYPHONE" };
                    default                      { _cls };
                };
                lbAdd [9701, format ["%1 - %2m", _tLabel, round _d]];
            };
        } forEach (allMissionObjects _cls);
    } forEach _tappableClasses;

    private _callsList = [];
    private _phoneClasses = [
        "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
        "bbus_phones_sat_deployed", "bbus_phones_landline_phone", "bbus_phones_payphone"
    ];
    private _tappedPhones = _tappedNearby select { (typeOf _x) in _phoneClasses };

    private _seenFreqs = [];
    if (!isNil "BBUS_PHONES_activeCalls") then {
        {
            _y params ["_fromId", "_toId", "_freq", "_q", "_st", "_cat", "_nid", "_route"];
            private _hitObjs = _route select { _x in _tappedNearby };
            if (count _hitObjs > 0) then {
                // Directly tapping a T3+ phone device bypasses infrastructure encryption!
                private _directTap = (count (_hitObjs select { _x in _tappedPhones }) > 0);
                private _effQ = if (_directTap && {_q == "HD"}) then { "DIRECT" } else { _q };
                _seenFreqs pushBackUnique _freq;
                _callsList pushBack [_fromId, _toId, _freq, _effQ];
                if (_effQ == "HD") then {
                    lbAdd [9702, format ["[ENCRYPTED - T3+] (%1)", toUpper _cat]];
                } else {
                    lbAdd [9702, format ["%1<->%2 [%3]", _fromId, _toId, _effQ]];
                };
            };
        } forEach BBUS_PHONES_activeCalls;
    };

    // Also scan tapped phone devices directly (landlines & any active device call not in BBUS_PHONES_activeCalls)
    {
        private _dev = _x;
        private _dFreq = _dev getVariable ["BBUS_PHONES_activeCallFreq", ""];
        if (_dFreq != "" && {!(_dFreq in _seenFreqs)}) then {
            _seenFreqs pushBackUnique _dFreq;
            private _isLandline = (_dev isKindOf "bbus_phones_landline_phone");
            private _fromLbl = if (_isLandline) then {
                "LANDLINE"
            } else {
                _dev getVariable ["BBUS_PHONES_pbxExt", _dev getVariable ["BBUS_PHONES_satId", _dev getVariable ["BBUS_PHONES_payphoneNum", "DEVICE"]]]
            };
            private _toLbl = _dev getVariable ["BBUS_PHONES_displayPeer", if (_isLandline) then {"PEER"} else {"CALL"}];
            _callsList pushBack [_fromLbl, _toLbl, _dFreq, "DIRECT"];
            lbAdd [9702, format ["%1<->%2 [DIRECT]", _fromLbl, _toLbl]];
        };
    } forEach _tappedPhones;
    uiNamespace setVariable ["BBUS_PHONES_tapCallsList", _callsList];
    if (count _tappedNearby == 0) then { lbAdd [9701, "(no tapped devices within 50m)"]; };
    if (count _callsList == 0)    then { lbAdd [9702, "(no active tapped calls)"]; };
};

switch (_cmd) do {
    case "OPEN": {
        createDialog "BBUS_PHONES_TapReceiver_Dialog";
        playSound "click";
        call _refresh;
    };
    case "REFRESH": {
        playSound "ClickSoft";
        call _refresh;
    };
    case "LISTEN": {
        private _calls = uiNamespace getVariable ["BBUS_PHONES_tapCallsList", []];
        if (_idx < 0 || {_idx >= count _calls}) exitWith { ctrlSetText [9703, "SELECT A CALL"]; };
        (_calls # _idx) params ["_f", "_t", "_freq", "_q"];
        if (_q == "HD") exitWith {
            playSound "ComputerCriticalBeep";
            ctrlSetText [9703, "CANNOT TAP: ENCRYPTED (T3+)"];
        };
        // Link temporary radio tuned to frequency with tangent not pressed (TFAR remains duplex if player keys PTT)
        ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
        ["LINK", _freq, 8, false, false] call BBUS_PHONES_fnc_linkPhoneRadio;
        playSound "ComputerInit2";
        player setVariable ["BBUS_PHONES_tapListening", true];
        ctrlSetText [9703, format ["LISTENING: %1<->%2", _f, _t]];
    };
    case "STOP_LISTEN": {
        if (player getVariable ["BBUS_PHONES_tapListening", false]) then {
            player setVariable ["BBUS_PHONES_tapListening", false];
            ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
            playSound "kestrel4500_exit_button_click";
        };
        if (!isNull (findDisplay 9700)) then {
            ctrlSetText [9703, "NOT LISTENING"];
        };
    };
};
