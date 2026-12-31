/*
 * BBUS_PHONES_fnc_reconfigUI (Client)
 * Device reconfiguration dialog handler for Cell Centres, Towers, Payphones, Sat Relays,
 * Deployed Satphones, PBX Units, PBX Phones, Modems, and Landlines. Includes Zeus-only wiretap & lock options.
 *
 * Params:
 *   0: _cmd       (String) — "OPEN" | "APPLY" (or mode command)
 *   1: _arg       (Any)    — Target object (OPEN) or ID/number string (APPLY)
 *   2: _rangeArg  (String) — Mode ("ZEUS" / "") on OPEN, or range/DID/prefix on APPLY
 *   3: _powerArg  (Bool)   — Power state
 *   4: _tapArg    (Bool)   — Wiretapped state (Zeus-only)
 *   5: _ringIdx   (Number) — Ringtone preset index
 *   6: _ringCustom (String) — Custom CfgSounds ringtone class
 */
// UI handler for reconfiguring Cell Centres, Cell Towers, Payphones, Satellite Relays, Deployed Satphones, PBX, PBX Phones & Jammers.
params ["_cmd", ["_arg", ""], ["_rangeArg", "0"], ["_powerArg", true], ["_tapArg", false], ["_ringIdx", 0], ["_ringCustom", ""], ["_lockArg", false]];

private _digitsOnly = {
    params ["_str"];
    private _allowed = "0123456789";
    private _out = "";
    for "_i" from 0 to (count _str - 1) do {
        private _ch = _str select [_i, 1];
        if (_allowed find _ch >= 0) then { _out = _out + _ch; };
    };
    _out
};

if (_cmd == "OPEN") exitWith {
    private _obj = _arg;
    private _validCls = [
        "bbus_phones_cell_tower", "bbus_phones_cell_datacentre", "bbus_phones_payphone",
        "bbus_phones_sat_relay", "bbus_phones_sat_deployed",
        "bbus_phones_modem_vdsl", "bbus_phones_vdsl_provider", "bbus_phones_modem_5g",
        "bbus_phones_pbx_unit", "bbus_phones_router",
        "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
        "bbus_phones_landline_phone",
        "bbus_phones_jammer_cell", "bbus_phones_jammer_sat", "bbus_phones_jammer_wifi"
    ];
    private _isValid = !isNull _obj && {((count (_validCls select { _obj isKindOf _x })) > 0) || {(_obj getVariable ["BBUS_PHONES_customPhoneCat", ""]) != ""}};
    if (!_isValid) exitWith { ["Not a BBUS device or phonified object.", 4] call BBUS_PHONES_fnc_showHint; };
    uiNamespace setVariable ["BBUS_PHONES_reconfigTarget", _obj];
    createDialog "BBUS_PHONES_Reconfig_Dialog";
    playSound "click";

    private _isRelay    = (_obj isKindOf "bbus_phones_sat_relay");
    private _isPbx      = (_obj isKindOf "bbus_phones_pbx_unit");
    private _isPayphone = (_obj isKindOf "bbus_phones_payphone");
    private _isDepSat   = (_obj isKindOf "bbus_phones_sat_deployed");
    private _isPbxPhone = (_obj isKindOf "bbus_phones_phone_analogue" || {_obj isKindOf "bbus_phones_phone_sip_t2"} || {_obj isKindOf "bbus_phones_phone_sip_t3"} || {_obj isKindOf "bbus_phones_phone_sip_t4"});
    private _isRouter   = (_obj isKindOf "bbus_phones_router");
    private _isJammer   = (_obj isKindOf "bbus_phones_jammer_cell" || {_obj isKindOf "bbus_phones_jammer_sat"} || {_obj isKindOf "bbus_phones_jammer_wifi"});
    private _isVdslProv = (_obj isKindOf "bbus_phones_vdsl_provider");
    private _isInfra    = (_isRelay || {_isPbx} || {_isJammer} || {_isVdslProv} || {_obj isKindOf "bbus_phones_cell_tower"} || {_obj isKindOf "bbus_phones_cell_datacentre"} || {_obj isKindOf "bbus_phones_modem_5g"} || {_obj isKindOf "bbus_phones_modem_vdsl"});
    private _tappableClasses = [
        "bbus_phones_cell_datacentre", "bbus_phones_cell_tower", "bbus_phones_sat_relay",
        "bbus_phones_modem_5g", "bbus_phones_modem_vdsl", "bbus_phones_pbx_unit",
        "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
        "bbus_phones_sat_deployed", "bbus_phones_landline_phone", "bbus_phones_payphone"
    ];
    private _isTappable = ((typeOf _obj) in _tappableClasses);
    private _isZeusOpen = (_rangeArg isEqualTo "ZEUS");
    uiNamespace setVariable ["BBUS_PHONES_reconfigIsZeus", _isZeusOpen];

    ctrlShow [9202, !_isVdslProv];
    ctrlShow [9205, _isInfra];
    ctrlShow [9206, _isInfra];
    ctrlShow [9207, _isZeusOpen && {_isTappable}];
    ctrlShow [9212, _isZeusOpen];
    ctrlShow [9213, _isZeusOpen];
    if (_isZeusOpen) then { (findDisplay 9200 displayCtrl 9212) cbSetChecked (_obj getVariable ["BBUS_PHONES_locked", false]); };
    ctrlShow [9208, _isZeusOpen && {_isTappable}];
    if (_isInfra)    then { (findDisplay 9200 displayCtrl 9205) cbSetChecked (_obj getVariable ["BBUS_PHONES_powerOn", !_isJammer]); };
    if (_isZeusOpen && {_isTappable}) then { (findDisplay 9200 displayCtrl 9207) cbSetChecked (_obj getVariable ["BBUS_PHONES_tapped", false]); };

    private _isObjPhone = (_isPayphone || {_isDepSat} || {_isPbxPhone});
    ctrlShow [9209, _isObjPhone];
    ctrlShow [9210, _isObjPhone];
    ctrlShow [9211, _isObjPhone];
    if (_isObjPhone) then {
        lbClear 9210;
        { lbAdd [9210, _x]; } forEach ["PBX (GTA 3 Pager)", "CELL (Turn Me On)", "ALT (Saints Row 3)", "CUSTOM (Sound Class)"];
        private _curRing = _obj getVariable ["BBUS_PHONES_ringtone", "bbus_phone_pbx_ringtone"];
        private _selIdx = switch (_curRing) do {
            case "bbus_phone_pbx_ringtone":  { 0 };
            case "bbus_phone_cell_turnMeOn": { 1 };
            case "bbus_phone_altRingtone":   { 2 };
            default                          { 3 };
        };
        lbSetCurSel [9210, _selIdx];
        ctrlSetText [9211, if (_selIdx == 3) then { _curRing } else { _obj getVariable ["BBUS_PHONES_ringtoneCustom", ""] }];
    };

    switch (true) do {
        case _isVdslProv: {
            ctrlSetText [9201, "VDSL PROVIDER — POWER"];
            ctrlShow [9203, false];
            ctrlShow [9204, false];
        };
        case _isRouter: {
            ctrlSetText [9201, "ROUTER TARGET (VAR NAME)"];
            ctrlSetText [9202, _obj getVariable ["BBUS_PHONES_routerTargetVar", ""]];
            ctrlShow [9203, true];
            ctrlShow [9204, true];
            ctrlSetText [9203, "MASTER ROUTER (VAR NAME):"];
            ctrlSetText [9204, _obj getVariable ["BBUS_PHONES_routerMasterVar", ""]];
        };
        case _isJammer: {
            private _t = _obj getVariable ["BBUS_PHONES_jamTier", getNumber (configFile >> "CfgVehicles" >> typeOf _obj >> "bbus_phones_jamTier")];
            if (_t < 1) then { _t = 1; };
            private _maxCap = if (_t >= 2) then { 1500 } else { 500 };
            private _r = _obj getVariable ["BBUS_PHONES_jamRadius", _maxCap];
            ctrlSetText [9201, format ["JAMMER RANGE (T%1, MAX %2m)", _t, _maxCap]];
            ctrlSetText [9202, str _r];
            ctrlShow [9203, false];
            ctrlShow [9204, false];
        };
        case _isPayphone: {
            ctrlSetText [9201, "PAYPHONE ID (NUMBERS ONLY)"];
            ctrlSetText [9202, _obj getVariable ["BBUS_PHONES_payphoneNum", ""]];
            ctrlShow [9203, true];
            ctrlShow [9204, true];
            ctrlSetText [9203, "CELL NETWORK ID:"];
            ctrlSetText [9204, _obj getVariable ["BBUS_PHONES_netId", "5G-Netpek"]];
        };
        case _isDepSat: {
            ctrlSetText [9201, "DEPLOYED SATPHONE ID"];
            ctrlSetText [9202, _obj getVariable ["BBUS_PHONES_satId", ""]];
            ctrlShow [9203, false];
            ctrlShow [9204, false];
        };
        case _isPbxPhone: {
            ctrlSetText [9201, "PBX PHONE EXTENSION"];
            ctrlSetText [9202, _obj getVariable ["BBUS_PHONES_pbxExt", ""]];
            ctrlShow [9203, true];
            ctrlShow [9204, true];
            ctrlSetText [9203, "PBX ID (optional):"];
            ctrlSetText [9204, _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]];
        };
        case _isRelay: {
            ctrlSetText [9201, "RECONFIGURE SAT RELAY"];
            ctrlSetText [9202, _obj getVariable ["BBUS_PHONES_relayId", "SAT-RELAY-1"]];
            ctrlShow [9203, true];
            ctrlShow [9204, true];
            ctrlSetText [9203, "MAX RANGE M (0 = UNLIMITED):"];
            ctrlSetText [9204, str (_obj getVariable ["BBUS_PHONES_relayMaxRange", 0])];
        };
        case _isPbx: {
            ctrlSetText [9201, "RECONFIGURE PBX ID"];
            ctrlSetText [9202, _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"]];
            ctrlShow [9203, true];
            ctrlShow [9204, true];
            ctrlSetText [9203, "DID / CELL NUM (blank = none):"];
            private _curDid = _obj getVariable ["BBUS_PHONES_pbxCellNum", ""];
            ctrlSetText [9204, if (_curDid == "NONE") then { "" } else { _curDid }];
        };
        default {
            ctrlSetText [9201, "RECONFIGURE CELL NETWORK ID"];
            ctrlSetText [9202, _obj getVariable ["BBUS_PHONES_netId", "5G-Netpek"]];
            private _isDc = (_obj isKindOf "bbus_phones_cell_datacentre");
            ctrlShow [9203, _isDc];
            ctrlShow [9204, _isDc];
            if (_isDc) then {
                ctrlSetText [9203, "GLOBAL PREFIX (INTERCELL):"];
                ctrlSetText [9204, _obj getVariable ["BBUS_PHONES_globalPrefix", ""]];
            };
        };
    };
};

if (_cmd == "APPLY") exitWith {
    private _obj = uiNamespace getVariable ["BBUS_PHONES_reconfigTarget", objNull];
    private _isVdslProv = (!isNull _obj && {_obj isKindOf "bbus_phones_vdsl_provider"});
    private _tappableClasses = [
        "bbus_phones_cell_datacentre", "bbus_phones_cell_tower", "bbus_phones_sat_relay",
        "bbus_phones_modem_5g", "bbus_phones_modem_vdsl", "bbus_phones_pbx_unit",
        "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
        "bbus_phones_sat_deployed", "bbus_phones_landline_phone", "bbus_phones_payphone"
    ];
    private _isTappable = (!isNull _obj && {(typeOf _obj) in _tappableClasses});

    if (_isVdslProv) exitWith {
        private _prevPwr = _obj getVariable ["BBUS_PHONES_powerOn", true];
        _obj setVariable ["BBUS_PHONES_powerOn", _powerArg, true];
        if (_prevPwr isNotEqualTo _powerArg) then { ["BBUS_PHONES_PowerChanged", [_obj, _powerArg]] call CBA_fnc_globalEvent; };
        if (!isNull getAssignedCuratorLogic player) then {
            _obj setVariable ["BBUS_PHONES_locked", _lockArg, true];
        };
        ["BBUS_PHONES_DeviceReconfigured", [_obj, "RECONFIG", _arg]] call CBA_fnc_globalEvent;
        playSound (if (_powerArg) then { "ComputerInit1" } else { "kestrel4500_exit_button_click" });
        hintSilent format ["VDSL Provider powered %1", if (_powerArg) then {"ON"} else {"OFF"}];
        closeDialog 0;
    };

    if (!isNull _obj && {_arg != "" || {_isTappable} || {_obj isKindOf "bbus_phones_router" && {_rangeArg != ""}}}) then {
        private _isRelay    = (_obj isKindOf "bbus_phones_sat_relay");
        private _isPbx      = (_obj isKindOf "bbus_phones_pbx_unit");
        private _isPayphone = (_obj isKindOf "bbus_phones_payphone");
        private _isDepSat   = (_obj isKindOf "bbus_phones_sat_deployed");
        private _isPbxPhone = (_obj isKindOf "bbus_phones_phone_analogue" || {_obj isKindOf "bbus_phones_phone_sip_t2"} || {_obj isKindOf "bbus_phones_phone_sip_t3"} || {_obj isKindOf "bbus_phones_phone_sip_t4"});
        private _isRouter   = (_obj isKindOf "bbus_phones_router");
        private _isJammer   = (_obj isKindOf "bbus_phones_jammer_cell" || {_obj isKindOf "bbus_phones_jammer_sat"} || {_obj isKindOf "bbus_phones_jammer_wifi"});
        if (_isRelay || {_isPbx} || {_isJammer} || {_obj isKindOf "bbus_phones_cell_tower"} || {_obj isKindOf "bbus_phones_cell_datacentre"} || {_obj isKindOf "bbus_phones_modem_5g"} || {_obj isKindOf "bbus_phones_modem_vdsl"}) then {
            _obj setVariable ["BBUS_PHONES_powerOn", _powerArg, true];
        };
        if (_isTappable && {uiNamespace getVariable ["BBUS_PHONES_reconfigIsZeus", false]}) then {
            _obj setVariable ["BBUS_PHONES_tapped", _tapArg, true];
        };
        if (_isPayphone || {_isDepSat} || {_isPbxPhone}) then {
            private _ringVals = ["bbus_phone_pbx_ringtone", "bbus_phone_cell_turnMeOn", "bbus_phone_altRingtone", "CUSTOM"];
            private _chosenPreset = _ringVals param [_ringIdx max 0, "bbus_phone_pbx_ringtone"];
            private _finalRing = if (_chosenPreset == "CUSTOM") then {
                if (_ringCustom != "") then { _ringCustom } else { "bbus_phone_pbx_ringtone" }
            } else {
                _chosenPreset
            };
            _obj setVariable ["BBUS_PHONES_ringtonePreset", _chosenPreset, true];
            _obj setVariable ["BBUS_PHONES_ringtoneCustom", _ringCustom, true];
            _obj setVariable ["BBUS_PHONES_ringtone", _finalRing, true];
        };

        switch (true) do {
            case _isRouter: {
                _obj setVariable ["BBUS_PHONES_routerTargetVar", _arg, true];
                _obj setVariable ["BBUS_PHONES_routerMasterVar", _rangeArg, true];
                if (_arg != "") then {
                    private _tObj = missionNamespace getVariable [_arg, objNull];
                    if (["SET_TARGET", _obj, _tObj] call BBUS_PHONES_fnc_routerNet) then {
                        playSound "ComputerInit1";
                        hintSilent format ["Router Target set to: %1", _arg];
                    } else {
                        playSound "addItemFailed";
                        hintSilent format ["Invalid target var: %1 (must be Modem/PBX)", _arg];
                    };
                } else {
                    if (_rangeArg != "") then {
                        private _mObj = missionNamespace getVariable [_rangeArg, objNull];
                        if (["SET_MASTER", _obj, _mObj] call BBUS_PHONES_fnc_routerNet) then {
                            playSound "ComputerInit1";
                            hintSilent format ["Router Master set to: %1", _rangeArg];
                        } else {
                            playSound "addItemFailed";
                            hintSilent format ["Invalid master var: %1 (loop or not router)", _rangeArg];
                        };
                    };
                };
            };
            case _isJammer: {
                private _t = _obj getVariable ["BBUS_PHONES_jamTier", getNumber (configFile >> "CfgVehicles" >> typeOf _obj >> "bbus_phones_jamTier")];
                if (_t < 1) then { _t = 1; };
                private _maxCap = if (_t >= 2) then { 1500 } else { 500 };
                private _r = ((parseNumber _arg) max 10) min _maxCap;
                _obj setVariable ["BBUS_PHONES_jamRadius", _r, true];
                playSound "ComputerInit1";
                hintSilent format ["Jammer (T%1) Range set to: %2m", _t, _r];
            };
            case _isPayphone: {
                private _num = [_arg] call _digitsOnly;
                if (_num == "") exitWith {
                    playSound "addItemFailed";
                    hintSilent "Payphone ID must contain numbers only!";
                };
                private _nid = if (_rangeArg != "") then { _rangeArg } else { _obj getVariable ["BBUS_PHONES_netId", "5G-Netpek"] };
                _obj setVariable ["BBUS_PHONES_payphoneNum", _num, true];
                _obj setVariable ["BBUS_PHONES_netId", _nid, true];
                playSound "ComputerInit1";
                hintSilent format ["Payphone ID: %1 | Net: %2", _num, _nid];
            };
            case _isDepSat: {
                _obj setVariable ["BBUS_PHONES_satId", _arg, true];
                playSound "ComputerInit1";
                hintSilent format ["Satphone ID set to: %1", _arg];
            };
            case _isPbxPhone: {
                private _oldExt = _obj getVariable ["BBUS_PHONES_pbxExt", ""];
                private _oldPid = _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                private _newPid = if (_rangeArg != "") then { _rangeArg } else { _oldPid };
                if (_oldExt != "" && {(_oldExt != _arg) || {_oldPid != _newPid}}) then {
                    ["UNREGISTER_PBX", _oldPid, _oldExt, _obj] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
                };
                _obj setVariable ["BBUS_PHONES_pbxExt", _arg, true];
                _obj setVariable ["BBUS_PHONES_pbxId", _newPid, true];
                private _pTier = getNumber (configFile >> "CfgVehicles" >> typeOf _obj >> "bbus_phones_tier");
                ["REGISTER_PBX", _newPid, _arg, _obj, player, _pTier] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
                [_obj] call BBUS_PHONES_fnc_setDeviceScreen;
                playSound "ComputerInit1";
                hintSilent format ["PBX Phone Ext: %1 | PBX: %2", _arg, _newPid];
            };
            case _isRelay: {
                private _maxR = (parseNumber _rangeArg) max 0;
                _obj setVariable ["BBUS_PHONES_relayId", _arg, true];
                _obj setVariable ["BBUS_PHONES_relayMaxRange", _maxR, true];
                playSound "ComputerInit1";
                hintSilent format ["Sat Relay: %1 | Range: %2", _arg, if (_maxR == 0) then {"UNLIMITED"} else {format ["%1 m", _maxR]}];
            };
            case _isPbx: {
                private _oldId = _obj getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                _obj setVariable ["BBUS_PHONES_pbxId", _arg, true];
                private _didDigits = [_rangeArg] call _digitsOnly;
                if (_didDigits == "") then {
                    _obj setVariable ["BBUS_PHONES_pbxCellNum", "NONE", true];
                    _obj setVariable ["BBUS_PHONES_allowCellCalls", false, true];
                } else {
                    _obj setVariable ["BBUS_PHONES_pbxCellNum", _didDigits, true];
                    _obj setVariable ["BBUS_PHONES_allowCellCalls", true, true];
                };
                playSound "ComputerInit1";
                hintSilent format ["PBX ID: %1 | DID: %2", _arg, if (_didDigits == "") then {"NONE"} else {_didDigits}];

                // Disconnect all SIP phones (NOT analogue!) registered to the old PBX ID with an audible beep
                if (_oldId != "" && {_oldId != _arg}) then {
                    private _disconnectedAny = false;
                    {
                        if (!(_x isKindOf "bbus_phones_phone_analogue") && {(_x getVariable ["BBUS_PHONES_pbxId", ""]) == _oldId}) then {
                            _x setVariable ["BBUS_PHONES_sipStatus", "NONE", true];
                            _x setVariable ["BBUS_PHONES_pbxId", "", true];
                            _disconnectedAny = true;
                            private _mKey = format ["pbxobj_%1", netId _x];
                            if (!isNil "BBUS_PHONES_activeCalls") then {
                                private _ext = _x getVariable ["BBUS_PHONES_pbxExt", ""];
                                if (_ext != "") then {
                                    ["HANGUP", "pbx", _ext, _oldId, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
                                };
                            };
                        };
                    } forEach ((allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));
                    if (_disconnectedAny) then { playSound "addItemFailed"; };
                };
            };
            default {
                _obj setVariable ["BBUS_PHONES_netId", _arg, true];
                if (_obj isKindOf "bbus_phones_cell_datacentre" && {_rangeArg != ""}) then {
                    _obj setVariable ["BBUS_PHONES_globalPrefix", _rangeArg, true];
                };
                if (_obj isKindOf "bbus_phones_modem_5g") then {
                    ["REGISTER_MODEM", _obj, _arg] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
                };
                playSound "ComputerInit1";
                hintSilent format ["Network ID set to: %1", _arg];
            };
        };
    };
    closeDialog 0;
};
