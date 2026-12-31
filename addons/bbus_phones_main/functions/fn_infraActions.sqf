/*
 * BBUS_PHONES_fnc_infraActions (Client + Server EH init)
 * Registers ACE interactions, scroll-wheel actions, repair progress bars, damage/destruction handlers,
 * handset pick-up/put-down helpers, CDR viewer, and listener battery helper for all mod devices.
 */
// Delta-time listener battery helper (600s = 10 min drain ON, 1.1x recharge OFF, no PFH)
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
            if (_bat <= 0) then { _lis setVariable ["BBUS_PHONES_powerOn", false, true]; };
        } else {
            _bat = (_bat + (_dt * 1.1)) min _maxBat;
        };
        _lis setVariable ["BBUS_PHONES_battery", _bat, true];
        _lis setVariable ["BBUS_PHONES_batteryTs", time, true];
        _bat
    };
};

// World interactions:
// - Cell Towers & Sat Relays use SCROLL MENU (addAction) with generous 15m radius
// - Cell Data Centres, PBX, Modems, Listeners, Jammers, FM/AM Radios & Deployed/Desk Phones use ACE 3 interactions

// Shared CDR viewer for Cell Centres, Sat Relays & PBXs
BBUS_PHONES_fnc_showCdrLocal = {
    params ["_target"];
    private _wantCat = switch (true) do {
        case (_target isKindOf "bbus_phones_cell_datacentre"): { "cell" };
        case (_target isKindOf "bbus_phones_sat_relay"):       { "sat" };
        case (_target isKindOf "bbus_phones_pbx_unit"):        { "pbx" };
        default { "" };
    };
    private _log = +(missionNamespace getVariable ["BBUS_PHONES_cdrLog", []]);
    private _entries = _log select {
        _x params ["_ts", "_from", "_to", "_cat", ["_route", []]];
        (_wantCat == "" || {_cat == _wantCat} || {_target in _route})
    };
    reverse _entries;
    if (count _entries == 0) exitWith {
        ["CDR LOG\n(no calls recorded yet)", 8] call BBUS_PHONES_fnc_showHint;
    };
    private _lines = ["CDR LOG (newest first):"];
    private _maxShow = (count _entries) min 15;
    for "_i" from 0 to (_maxShow - 1) do {
        (_entries # _i) params ["_ts", "_from", "_to", "_cat", ["_rt", []], ["_cid", ""], ["_cState", "UNANSWERED"], ["_ansAt", 0], ["_durSec", 0]];
        private _elapsed = round ((time - _ts) max 0);
        private _ago = if (_elapsed < 60) then {
            format ["%1s ago", _elapsed]
        } else {
            private _m = floor (_elapsed / 60);
            private _sec = _elapsed mod 60;
            format ["%1m %2s ago", _m, _sec]
        };
        private _hh = floor (_ts / 3600);
        private _mm = floor ((_ts mod 3600) / 60);
        private _ss = floor (_ts mod 60);
        private _tStr = format [
            "%1:%2:%3",
            if (_hh < 10) then { format ["0%1", _hh] } else { str _hh },
            if (_mm < 10) then { format ["0%1", _mm] } else { str _mm },
            if (_ss < 10) then { format ["0%1", _ss] } else { str _ss }
        ];
        private _durTxt = if (_durSec > 0) then {
            if (_durSec < 60) then { format [" | %1s", _durSec] } else { format [" | %1m %2s", floor (_durSec / 60), _durSec mod 60] }
        } else { "" };
        _lines pushBack format ["%1 (%2) - %3<->%4 [%5%6]", _tStr, _ago, _from, _to, _cState, _durTxt];
    };
    [_lines joinString "\n", 12] call BBUS_PHONES_fnc_showHint;
};

// Scroll-menu helper for Cell Towers & Sat Relays (object-based, 15m radius)
private _addScrollInfra = {
    params ["_obj"];
    if (isNull _obj || {_obj getVariable ["BBUS_PHONES_scrollAdded", false]}) exitWith {};
    _obj setVariable ["BBUS_PHONES_scrollAdded", true];

    _obj addAction [
        "<t color='#88DDFF'>[BBUS] Reconfigure</t>",
        { params ["_target"]; ["OPEN", _target] call BBUS_PHONES_fnc_reconfigUI; },
        nil, 1.5, true, true, "", "alive _target", 15
    ];
    _obj addAction [
        "<t color='#FF8866'>[BBUS] Power Off</t>",
        { params ["_target"]; _target setVariable ["BBUS_PHONES_powerOn", false, true]; playSound "kestrel4500_exit_button_click"; ["Device powered OFF.", 5] call BBUS_PHONES_fnc_showHint; },
        nil, 1.4, true, true, "", "alive _target && {_target getVariable ['BBUS_PHONES_powerOn', true]}", 15
    ];
    _obj addAction [
        "<t color='#66FF88'>[BBUS] Power On</t>",
        { params ["_target"]; _target setVariable ["BBUS_PHONES_powerOn", true, true]; playSound "ComputerInit1"; ["Device powered ON.", 5] call BBUS_PHONES_fnc_showHint; },
        nil, 1.4, true, true, "", "alive _target && {!(_target getVariable ['BBUS_PHONES_powerOn', true])}", 15
    ];
    _obj addAction [
        "<t color='#FFCC44'>[BBUS] Install Tap Bug</t>",
        {
            params ["_target", "_caller"];
            _caller removeMagazine "bbus_phones_ew_tap";
            playSound "ClickSoft";
            ["INSTALL_TAP", _target, _caller] remoteExecCall ["BBUS_PHONES_fnc_ewSystem", 2];
        },
        nil, 1.3, true, true, "", "alive _target && {'bbus_phones_ew_tap' in magazines _this} && {!(_target getVariable ['BBUS_PHONES_tapped', false])}", 15
    ];
    _obj addAction [
        "<t color='#FF8844'>[BBUS] Remove Tap Bug</t>",
        {
            params ["_target", "_caller"];
            playSound "kestrel4500_exit_button_click";
            _caller addMagazine "bbus_phones_ew_tap";
            ["REMOVE_TAP", _target, _caller] remoteExecCall ["BBUS_PHONES_fnc_ewSystem", 2];
        },
        nil, 1.29, true, true, "", "alive _target && {_target getVariable ['BBUS_PHONES_tapped', false]}", 15
    ];
    if (_obj isKindOf "bbus_phones_sat_relay") then {
        _obj addAction [
            "<t color='#AADDFF'>[BBUS] View CDR</t>",
            { params ["_target"]; [_target] call BBUS_PHONES_fnc_showCdrLocal; },
            nil, 1.28, true, true, "", "alive _target", 15
        ];
    };
};

BBUS_PHONES_fnc_addScrollInfraLocal = _addScrollInfra;
{
    [_x, "initPost", _addScrollInfra, true, [], true] call CBA_fnc_addClassEventHandler;
    { [_x] call _addScrollInfra; } forEach (allMissionObjects _x);
} forEach ["bbus_phones_cell_tower", "bbus_phones_sat_relay"];

[{
    {
        {
            if !(_x getVariable ["BBUS_PHONES_scrollAdded", false]) then {
                [_x] call BBUS_PHONES_fnc_addScrollInfraLocal;
            };
        } forEach (allMissionObjects _x);
    } forEach ["bbus_phones_cell_tower", "bbus_phones_sat_relay"];
}, 3, []] call CBA_fnc_addPerFrameHandler;

// Ground-level ACE position callback for tall Cell Data Centres / PBX
private _groundPos = {
    params ["_target"];
    private _p = getPosATL _target;
    _p set [2, 1.2];
    _target worldToModel _p
};

{
    private _reconfig = [
        "BBUS_PHONES_ReconfigInfra", (if (_x == "bbus_phones_cell_datacentre") then {"Cell Centre - Reconfigure"} else {"PBX - Open Configuration"}), "",
        { if (_target isKindOf "bbus_phones_pbx_unit") then { ["OPEN", _target] call BBUS_PHONES_fnc_pbxUI; } else { ["OPEN", _target] call BBUS_PHONES_fnc_reconfigUI; }; },
        { alive _target && {!(_target getVariable ["BBUS_PHONES_locked", false]) || {!isNull getAssignedCuratorLogic player}} },
        {}, [], _groundPos, 15, [false, false, false, false, true]
    ] call ace_interact_menu_fnc_createAction;

    private _powerOff = [
        "BBUS_PHONES_PowerOffInfra", "Power Off", "",
        {
            _target setVariable ["BBUS_PHONES_powerOn", false, true];
            if (_target isKindOf "bbus_phones_pbx_unit") then {
                private _pid = _target getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                {
                    if ((_x getVariable ["BBUS_PHONES_pbxId", ""]) == _pid || {(_x getVariable ["BBUS_PHONES_connectedModem", objNull]) isEqualTo _target}) then {
                        private _ext = _x getVariable ["BBUS_PHONES_pbxExt", ""];
                        _x setVariable ["BBUS_PHONES_lastPbxId", _pid, true];
                        _x setVariable ["BBUS_PHONES_lastExt", _ext, true];
                        if (_ext != "") then { ["HANGUP", "pbx", _ext, _pid, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2]; };
                        _x setVariable ["BBUS_PHONES_sipStatus", "NONE", true];
                        _x setVariable ["BBUS_PHONES_activeCallFreq", "", true];
                        _x setVariable ["BBUS_PHONES_displayStatus", "", true];
                        _x setVariable ["BBUS_PHONES_displayPeer", "", true];
                        [_x] call BBUS_PHONES_fnc_setDeviceScreen;
                    };
                } forEach ((allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));
            };
            playSound "kestrel4500_exit_button_click";
            ["Device powered OFF.", 5] call BBUS_PHONES_fnc_showHint;
        },
        { alive _target && {_target getVariable ["BBUS_PHONES_powerOn", true]} },
        {}, [], _groundPos, 15, [false, false, false, false, true]
    ] call ace_interact_menu_fnc_createAction;

    private _powerOn = [
        "BBUS_PHONES_PowerOnInfra", "Power On", "",
        {
            _target setVariable ["BBUS_PHONES_powerOn", true, true];
            if (_target isKindOf "bbus_phones_pbx_unit") then {
                private _pid = _target getVariable ["BBUS_PHONES_pbxId", "PBX-MAIN"];
                {
                    private _lastPid = _x getVariable ["BBUS_PHONES_lastPbxId", _x getVariable ["BBUS_PHONES_pbxId", ""]];
                    private _lastExt = _x getVariable ["BBUS_PHONES_lastExt", _x getVariable ["BBUS_PHONES_pbxExt", ""]];
                    if (_lastPid == _pid && {_lastExt != ""}) then {
                        private _m = _x getVariable ["BBUS_PHONES_connectedModem", objNull];
                        private _cType = _x getVariable ["BBUS_PHONES_connType", ""];
                        private _maxD = if (_cType == "WIRELESS") then { 20 } else { 10 };
                        private _inRange = (_cType == "EDEN_VAR" && {!isNull _m && {alive _m}}) || {(_x distance _target) <= 10} || {!isNull _m && {alive _m} && {(_x distance _m) <= _maxD}};
                        if (_inRange) then {
                            private _t = getNumber (configFile >> "CfgVehicles" >> typeOf _x >> "bbus_phones_tier");
                            ["REGISTER_PBX", _pid, _lastExt, _x, player, _t] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
                            [_x] call BBUS_PHONES_fnc_setDeviceScreen;
                        };
                    };
                } forEach ((allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));
            };
            playSound "ComputerInit1";
            ["Device powered ON.", 5] call BBUS_PHONES_fnc_showHint;
        },
        { alive _target && {!(_target getVariable ["BBUS_PHONES_powerOn", true])} },
        {}, [], _groundPos, 15, [false, false, false, false, true]
    ] call ace_interact_menu_fnc_createAction;

    private _viewCdr = [
        "BBUS_PHONES_ViewCdrInfra", "View CDR", "",
        { [_target] call BBUS_PHONES_fnc_showCdrLocal; },
        { alive _target },
        {}, [], _groundPos, 15, [false, false, false, false, true]
    ] call ace_interact_menu_fnc_createAction;

    [_x, 0, ["ACE_MainActions"], _reconfig] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _viewCdr] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _powerOff] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _powerOn] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_cell_datacentre", "bbus_phones_pbx_unit"];

private _satRelayCdr = [
    "BBUS_PHONES_ViewCdrSatRelay", "View CDR", "",
    { [_target] call BBUS_PHONES_fnc_showCdrLocal; },
    { alive _target },
    {}, [], _groundPos, 15, [false, false, false, false, true]
] call ace_interact_menu_fnc_createAction;
["bbus_phones_sat_relay", 0, ["ACE_MainActions"], _satRelayCdr] call ace_interact_menu_fnc_addActionToClass;

// Shared handset pick-up / put-down helpers
private _pickupHandsetCode = {
    params ["_target", "_isSat"];
    playSound "click";
    private _hs = createVehicle ["Land_PortableSpeakers_01_F", getPosATL player, [], 0, "CAN_COLLIDE"];
    _hs allowDamage false;
    _hs attachTo [player, [-0.02, -0.04, -0.02], "LeftHandMiddle1", true];
    _hs setObjectScale 1.2;

    // Clean segmented black cord rendered via Draw3D (guaranteed visible on every model/DLC)
    private _oldDraw = player getVariable ["BBUS_PHONES_handsetDrawEH", -1];
    if (_oldDraw != -1) then { removeMissionEventHandler ["Draw3D", _oldDraw]; };
    private _drawEH = addMissionEventHandler ["Draw3D", {
        private _base = player getVariable ["BBUS_PHONES_handsetBase", objNull];
        private _hand = player getVariable ["BBUS_PHONES_handsetObj", objNull];
        if (isNull _base || {isNull _hand}) exitWith {};
        private _p0 = _base modelToWorldVisual [0, 0, 0.10];
        private _p1 = _hand modelToWorldVisual [0, 0, -0.03];
        private _mid = [((_p0 # 0) + (_p1 # 0)) * 0.5, ((_p0 # 1) + (_p1 # 1)) * 0.5, ((_p0 # 2) min (_p1 # 2)) - 0.18];
        private _prev = _p0;
        for "_i" from 1 to 6 do {
            private _t = _i / 6;
            private _inv = 1 - _t;
            private _pt = [
                (_inv * _inv * (_p0 # 0)) + (2 * _inv * _t * (_mid # 0)) + (_t * _t * (_p1 # 0)),
                (_inv * _inv * (_p0 # 1)) + (2 * _inv * _t * (_mid # 1)) + (_t * _t * (_p1 # 1)),
                (_inv * _inv * (_p0 # 2)) + (2 * _inv * _t * (_mid # 2)) + (_t * _t * (_p1 # 2))
            ];
            {
                _x params ["_ox", "_oy", "_oz"];
                drawLine3D [
                    [_prev # 0 + _ox, _prev # 1 + _oy, _prev # 2 + _oz],
                    [_pt # 0 + _ox,   _pt # 1 + _oy,   _pt # 2 + _oz],
                    [0, 0, 0, 1]
                ];
            } forEach [
                [0, 0, 0],
                [0.005, 0, 0]
            ];
            _prev = _pt;
        };
    }];
    player setVariable ["BBUS_PHONES_handsetDrawEH", _drawEH];
    private _anchorBase = objNull;
    private _anchorHand = objNull;
    private _rope = objNull;

    // Subtle hand gesture when picking up handset
    player playActionNow "Gear";

    player setVariable ["BBUS_PHONES_handsetObj", _hs, true];
    player setVariable ["BBUS_PHONES_handsetAnchorBase", _anchorBase, true];
    player setVariable ["BBUS_PHONES_handsetAnchorHand", _anchorHand, true];
    player setVariable ["BBUS_PHONES_handsetRope", _rope, true];
    player setVariable ["BBUS_PHONES_handsetBase", _target, true];

    // Auto-return handset if player walks more than 4m away from the phone base
    private _oldPfh = player getVariable ["BBUS_PHONES_handsetDistPFH", -1];
    if (_oldPfh != -1) then { [_oldPfh] call CBA_fnc_removePerFrameHandler; };
    private _pfh = [{
        params ["_args", "_handle"];
        _args params ["_base"];
        private _hsObj = player getVariable ["BBUS_PHONES_handsetObj", objNull];
        if (isNull _hsObj || {isNull _base} || {!alive player} || {(player distance _base) > 4}) exitWith {
            [_handle] call CBA_fnc_removePerFrameHandler;
            player setVariable ["BBUS_PHONES_handsetDistPFH", -1];
            if (!isNull _hsObj) then {
                call BBUS_PHONES_fnc_putdownHandsetLocal;
            };
        };
    }, 0.5, [_target]] call CBA_fnc_addPerFrameHandler;
    player setVariable ["BBUS_PHONES_handsetDistPFH", _pfh];

    private _key = if (_isSat) then {
        format ["satobj_%1", netId _target]
    } else {
        if (_target isKindOf "bbus_phones_payphone") then {
            format ["payobj_%1", netId _target]
        } else {
            format ["pbxobj_%1", netId _target]
        };
    };

    // If there is an INCOMING call, auto-answer it instead of opening the UI!
    private _st = BBUS_PHONES_statusCache getOrDefault [_key, "IDLE"];
    private _answered = false;
    if (_st find "INCOMING" == 0) then {
        _answered = true;
        if (_isSat) then {
            private _sId = BBUS_PHONES_satIdCache getOrDefault [_key, _target getVariable ["BBUS_PHONES_satId", ""]];
            if (_sId != "") then { ["ANSWER", "sat", _sId, "", player] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2]; };
        } else {
            if (_target isKindOf "bbus_phones_payphone") then {
                private _pNum = _target getVariable ["BBUS_PHONES_payphoneNum", ""];
                private _nid  = _target getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                if (_pNum != "") then { ["ANSWER", "cell", _pNum, _nid, player] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2]; };
            } else {
                private _pbxId = _target getVariable ["BBUS_PHONES_pbxId", ""];
                private _ext   = _target getVariable ["BBUS_PHONES_pbxExt", ""];
                if (_pbxId != "" && {_ext != ""}) then { ["ANSWER", "pbx", _ext, _pbxId, player] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2]; };
            };
        };
    };

    // Radio is granted on handset pick up — press tangent immediately if call is active!
    private _activeFreq = _target getVariable ["BBUS_PHONES_activeCallFreq", ""];
    if (_activeFreq != "") then {
        private _vol = _target getVariable ["BBUS_PHONES_activeCallVol", 7];
        private _sp = BBUS_PHONES_speakerCache getOrDefault [_key, false];
        ["LINK", _activeFreq, _vol, _sp, true] call BBUS_PHONES_fnc_linkPhoneRadio;
    };

    _answered
};

private _putdownHandsetCode = {
    private _curBase = player getVariable ["BBUS_PHONES_handsetBase", objNull];
    if (!isNull _curBase && {_curBase isKindOf "bbus_phones_fm_transmitter"}) then {
        private _txF = (parseNumber (_curBase getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2;
        _curBase setVariable ["BBUS_PHONES_fmOn", false, true];
        {
            if (alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]}) then {
                private _rxF = (parseNumber (_x getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2;
                if (_rxF == _txF) then {
                    private _stillHasTx = count ((allMissionObjects "bbus_phones_fm_transmitter") select {
                        alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]} && {((parseNumber (_x getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2) == _txF}
                    }) > 0;
                    if (!_stillHasTx) then { ["STOP", _x] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0]; };
                };
            };
        } forEach (allMissionObjects "bbus_phones_fm_receiver");
    };
    playSound "kestrel4500_exit_button_click";
    private _pfh = player getVariable ["BBUS_PHONES_handsetDistPFH", -1];
    if (_pfh != -1) then {
        [_pfh] call CBA_fnc_removePerFrameHandler;
        player setVariable ["BBUS_PHONES_handsetDistPFH", -1];
    };
    private _drawEH = player getVariable ["BBUS_PHONES_handsetDrawEH", -1];
    if (_drawEH != -1) then { removeMissionEventHandler ["Draw3D", _drawEH]; player setVariable ["BBUS_PHONES_handsetDrawEH", -1]; };
    private _rp = player getVariable ["BBUS_PHONES_handsetRope", objNull];
    if (!isNull _rp) then { ropeDestroy _rp; };
    private _ab = player getVariable ["BBUS_PHONES_handsetAnchorBase", objNull];
    if (!isNull _ab) then { deleteVehicle _ab; };
    private _ah = player getVariable ["BBUS_PHONES_handsetAnchorHand", objNull];
    if (!isNull _ah) then { deleteVehicle _ah; };
    private _hs = player getVariable ["BBUS_PHONES_handsetObj", objNull];
    if (!isNull _hs) then { deleteVehicle _hs; };

    private _base = player getVariable ["BBUS_PHONES_handsetBase", objNull];
    if (!isNull _base) then {
        private _key = if (_base isKindOf "bbus_phones_sat_deployed") then {
            format ["satobj_%1", netId _base]
        } else {
            if (_base isKindOf "bbus_phones_payphone") then {
                format ["payobj_%1", netId _base]
            } else {
                format ["pbxobj_%1", netId _base]
            };
        };
        private _speakerOn = BBUS_PHONES_speakerCache getOrDefault [_key, false];

        // When speaker is ON, returning the handset must NOT end the call!
        if (!_speakerOn) then {
            if (_base isKindOf "bbus_phones_sat_deployed") then {
                private _sId = BBUS_PHONES_satIdCache getOrDefault [_key, _base getVariable ["BBUS_PHONES_satId", ""]];
                if (_sId != "") then { ["HANGUP", "sat", _sId, "", ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2]; };
            } else {
                if (_base isKindOf "bbus_phones_payphone") then {
                    private _pNum = _base getVariable ["BBUS_PHONES_payphoneNum", ""];
                    private _nid  = _base getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
                    if (_pNum != "") then { ["HANGUP", "cell", _pNum, _nid, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2]; };
                } else {
                    private _pbxId = _base getVariable ["BBUS_PHONES_pbxId", ""];
                    private _ext   = _base getVariable ["BBUS_PHONES_pbxExt", ""];
                    if (_pbxId != "" && {_ext != ""}) then {
                        ["HANGUP", "pbx", _ext, _pbxId, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
                    };
                };
            };
            _base setVariable ["BBUS_PHONES_activeCallFreq", "", true];
        };
    };

    player setVariable ["BBUS_PHONES_handsetObj", objNull, true];
    player setVariable ["BBUS_PHONES_handsetAnchorBase", objNull, true];
    player setVariable ["BBUS_PHONES_handsetAnchorHand", objNull, true];
    player setVariable ["BBUS_PHONES_handsetRope", objNull, true];
    player setVariable ["BBUS_PHONES_handsetBase", objNull, true];
    ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
};

BBUS_PHONES_fnc_pickupHandsetLocal  = _pickupHandsetCode;
BBUS_PHONES_fnc_putdownHandsetLocal = _putdownHandsetCode;

// Deployed CoSat-P terminal
private _openSat = [
    "BBUS_PHONES_UseDeployedSat", "CoSat-P - Open Terminal", "",
    { ["OPEN", _target, format ["satobj_%1", netId _target], "bbus_phones_sat_packable"] call BBUS_PHONES_fnc_satUI; },
    { alive _target && {!(_target getVariable ["BBUS_PHONES_damaged", false])} },
    {}, [], [0, 0, 0], 4
] call ace_interact_menu_fnc_createAction;

private _packAction = [
    "BBUS_PHONES_PackSat", "Pack Up CoSat-P", "",
    { ["PACK", _target] call BBUS_PHONES_fnc_deploySatPhone; },
    { alive _target },
    {}, [], [0, 0, 0], 4
] call ace_interact_menu_fnc_createAction;

private _pickupSatHs = [
    "BBUS_PHONES_SatPickupHandset", "Pick Up Handset", "",
    {
        private _ans = [_target, true] call BBUS_PHONES_fnc_pickupHandsetLocal;
        if (!_ans) then {
            ["OPEN", _target, format ["satobj_%1", netId _target], "bbus_phones_sat_packable"] call BBUS_PHONES_fnc_satUI;
        };
    },
    { alive _target && {!(_target getVariable ["BBUS_PHONES_damaged", false])} && {isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull])} },
    {}, [], [0, 0, 0], 4
] call ace_interact_menu_fnc_createAction;

private _putdownSatHs = [
    "BBUS_PHONES_SatPutdownHandset", "Put Down Handset", "",
    { call BBUS_PHONES_fnc_putdownHandsetLocal; },
    { !isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull]) && {(player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _target} },
    {}, [], [0, 0, 0], 4
] call ace_interact_menu_fnc_createAction;

["bbus_phones_sat_deployed", 0, ["ACE_MainActions"], _openSat] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_sat_deployed", 0, ["ACE_MainActions"], _packAction] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_sat_deployed", 0, ["ACE_MainActions"], _pickupSatHs] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_sat_deployed", 0, ["ACE_MainActions"], _putdownSatHs] call ace_interact_menu_fnc_addActionToClass;

// SIP & Analogue Desk Phones: Open Interface + Pick Up / Put Down Handset
{
    private _openSip = [
        "BBUS_PHONES_OpenSipUI", (if (_x == "bbus_phones_phone_analogue") then {"Analogue Phone - Open Panel"} else {"SIP Phone - Open Panel"}), "",
        { ["OPEN", _target] call BBUS_PHONES_fnc_sipUI; },
        { alive _target && {!(_target getVariable ["BBUS_PHONES_damaged", false])} },
        {}, [], [0, 0, 0], 4
    ] call ace_interact_menu_fnc_createAction;

    private _pickupSipHs = [
        "BBUS_PHONES_SipPickupHandset", "Pick Up Handset", "",
        {
            private _ans = [_target, false] call BBUS_PHONES_fnc_pickupHandsetLocal;
            if (!_ans) then { ["OPEN", _target] call BBUS_PHONES_fnc_sipUI; };
        },
        { alive _target && {!(_target getVariable ["BBUS_PHONES_damaged", false])} && {isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull])} },
        {}, [], [0, 0, 0], 4
    ] call ace_interact_menu_fnc_createAction;

    private _putdownSipHs = [
        "BBUS_PHONES_SipPutdownHandset", "Put Down Handset", "",
        { call BBUS_PHONES_fnc_putdownHandsetLocal; },
        { !isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull]) && {(player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _target} },
        {}, [], [0, 0, 0], 4
    ] call ace_interact_menu_fnc_createAction;

    [_x, 0, ["ACE_MainActions"], _openSip] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _pickupSipHs] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _putdownSipHs] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4"];

// EW: Install Tap bug (ACE action on Centres, Modems & PBX — Towers & Relays use scroll menu above)
{
    private _tap = [
        "BBUS_PHONES_InstallTap", "Install Tap Bug", "",
        {
            player removeMagazine "bbus_phones_ew_tap";
            playSound "ClickSoft";
            ["INSTALL_TAP", _target, player] remoteExecCall ["BBUS_PHONES_fnc_ewSystem", 2];
        },
        { alive _target && {"bbus_phones_ew_tap" in magazines player} && {!(_target getVariable ["BBUS_PHONES_tapped", false])} },
        {}, [], _groundPos, 15, [false, false, false, false, true]
    ] call ace_interact_menu_fnc_createAction;
    private _remTap = [
        "BBUS_PHONES_RemoveTap", "Remove Tap Bug", "",
        {
            playSound "kestrel4500_exit_button_click";
            player addMagazine "bbus_phones_ew_tap";
            ["REMOVE_TAP", _target, player] remoteExecCall ["BBUS_PHONES_fnc_ewSystem", 2];
        },
        { alive _target && {_target getVariable ["BBUS_PHONES_tapped", false]} },
        {}, [], _groundPos, 15, [false, false, false, false, true]
    ] call ace_interact_menu_fnc_createAction;
    [_x, 0, ["ACE_MainActions"], _tap] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _remTap] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_cell_datacentre", "bbus_phones_modem_5g", "bbus_phones_modem_vdsl", "bbus_phones_pbx_unit"];

// Tap / Remove Tap Bug on desk, deployed sat & landline phones
{
    private _pTap = [
        "BBUS_PHONES_InstallTapPhone", "Install Tap Bug", "",
        {
            player removeMagazine "bbus_phones_ew_tap";
            playSound "ClickSoft";
            ["INSTALL_TAP", _target, player] remoteExecCall ["BBUS_PHONES_fnc_ewSystem", 2];
        },
        { alive _target && {"bbus_phones_ew_tap" in magazines player} && {!(_target getVariable ["BBUS_PHONES_tapped", false])} },
        {}, [], [0, 0, 0], 4
    ] call ace_interact_menu_fnc_createAction;
    private _pRemTap = [
        "BBUS_PHONES_RemoveTapPhone", "Remove Tap Bug", "",
        {
            playSound "kestrel4500_exit_button_click";
            player addMagazine "bbus_phones_ew_tap";
            ["REMOVE_TAP", _target, player] remoteExecCall ["BBUS_PHONES_fnc_ewSystem", 2];
        },
        { alive _target && {_target getVariable ["BBUS_PHONES_tapped", false]} },
        {}, [], [0, 0, 0], 4
    ] call ace_interact_menu_fnc_createAction;
    [_x, 0, ["ACE_MainActions"], _pTap] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _pRemTap] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4", "bbus_phones_sat_deployed", "bbus_phones_landline_phone", "bbus_phones_payphone"];

// ACE Repair for damaged world phones (ToolKit required: 10s untrained, 5s engineer, 2s adv engineer)
{
    private _repairAct = [
        "BBUS_PHONES_RepairPhone", "Repair Device", "",
        {
            params ["_target", "_player"];
            private _engLvl = _player getVariable ["ACE_isEngineer", if (_player getUnitTrait "engineer") then { 1 } else { 0 }];
            private _dur = switch (_engLvl) do { case 2: { 2 }; case 1: { 5 }; default { 10 }; };
            [
                _dur, [_target, _player],
                {
                    params ["_args"];
                    _args params ["_tgt", "_pl"];
                    _tgt setVariable ["BBUS_PHONES_damaged", false, true];
                    _tgt setDamage 0;
                    [_tgt] call BBUS_PHONES_fnc_setDeviceScreen;
                    ["BBUS_PHONES_DeviceRepaired", [_tgt, _pl]] call CBA_fnc_globalEvent;
                    playSound "ComputerInit1";
                    ["Device repaired.", 4] call BBUS_PHONES_fnc_showHint;
                },
                { ["Repair cancelled.", 3] call BBUS_PHONES_fnc_showHint; },
                format ["Repairing device (%1s)...", _dur]
            ] call ace_common_fnc_progressBar;
        },
        { alive _target && {_target getVariable ["BBUS_PHONES_damaged", false]} && {"ToolKit" in (items _player)} }
    ] call ace_interact_menu_fnc_createAction;
    [_x, 0, ["ACE_MainActions"], _repairAct] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4", "bbus_phones_sat_deployed", "bbus_phones_landline_phone", "bbus_phones_payphone"];

// EW: SIGINT Listeners (Battery: 10 min drain when ON, 1.1x delta-time recharge when OFF)
{
    private _pwrOn = [
        "BBUS_PHONES_ListenerOn", "Power ON", "",
        {
            private _bat = [_target] call BBUS_PHONES_fnc_updateListenerBattery;
            if (_bat <= 0) exitWith {
                playSound "addItemFailed";
                ["Battery depleted (0%). Wait for recharge.", 4] call BBUS_PHONES_fnc_showHint;
            };
            _target setVariable ["BBUS_PHONES_powerOn", true, true];
            _target setVariable ["BBUS_PHONES_batteryTs", time, true];
            [_target] call BBUS_PHONES_fnc_setDeviceScreen;
            playSound "ComputerInit1";
            [format ["Battery: %1%%", round ((_bat / 600) * 100)], 4] call BBUS_PHONES_fnc_showHint;
        },
        { alive _target && {!(_target getVariable ["BBUS_PHONES_powerOn", false])} }
    ] call ace_interact_menu_fnc_createAction;
    private _pwrOff = [
        "BBUS_PHONES_ListenerOff", "Power OFF", "",
        {
            private _bat = [_target] call BBUS_PHONES_fnc_updateListenerBattery;
            _target setVariable ["BBUS_PHONES_powerOn", false, true];
            _target setVariable ["BBUS_PHONES_batteryTs", time, true];
            [_target] call BBUS_PHONES_fnc_setDeviceScreen;
            playSound "kestrel4500_exit_button_click";
            [format ["Battery: %1%%", round ((_bat / 600) * 100)], 4] call BBUS_PHONES_fnc_showHint;
        },
        { alive _target && {_target getVariable ["BBUS_PHONES_powerOn", false]} }
    ] call ace_interact_menu_fnc_createAction;
    private _chkBat = [
        "BBUS_PHONES_ListenerBattery", "Check Battery", "",
        {
            private _bat = [_target] call BBUS_PHONES_fnc_updateListenerBattery;
            private _pct = round ((_bat / 600) * 100);
            private _st = if (_target getVariable ["BBUS_PHONES_powerOn", false]) then { "ON" } else { "OFF" };
            playSound "click";
            [format ["BATTERY: %1%% (%2s / 600s)
Status: %3", _pct, round _bat, _st], 5] call BBUS_PHONES_fnc_showHint;
        },
        { alive _target }
    ] call ace_interact_menu_fnc_createAction;
    private _openMenu = [
        "BBUS_PHONES_OpenListenerMenu", "Open Call Menu", "",
        { ["OPEN", _target] call BBUS_PHONES_fnc_listenerUI; },
        { alive _target }
    ] call ace_interact_menu_fnc_createAction;
    [_x, 0, ["ACE_MainActions"], _openMenu] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _pwrOn] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _pwrOff] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _chkBat] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_listener_cell", "bbus_phones_listener_sat", "bbus_phones_listener_rf"];

// EW: Jammers (spawn OFF by default, configurable tier/range + power toggle)
{
    private _jCfg = [
        "BBUS_PHONES_JamConfig", (switch (_x) do { case "bbus_phones_jammer_cell": {"Cell Jammer - Set Range"}; case "bbus_phones_jammer_sat": {"Sat Jammer - Set Range"}; default {"Wi-Fi Jammer - Set Range"}; }), "",
        { ["OPEN", _target] call BBUS_PHONES_fnc_reconfigUI; },
        { alive _target }
    ] call ace_interact_menu_fnc_createAction;
    private _jOff = [
        "BBUS_PHONES_JamOff", "Disable Jammer", "",
        { _target setVariable ["BBUS_PHONES_powerOn", false, true]; playSound "kestrel4500_exit_button_click"; ["Jammer OFF.", 4] call BBUS_PHONES_fnc_showHint; },
        { alive _target && {_target getVariable ["BBUS_PHONES_powerOn", false]} }
    ] call ace_interact_menu_fnc_createAction;
    private _jOn = [
        "BBUS_PHONES_JamOn", "Enable Jammer", "",
        { _target setVariable ["BBUS_PHONES_powerOn", true, true]; playSound "ComputerInit3"; ["Jammer ON.", 4] call BBUS_PHONES_fnc_showHint; },
        { alive _target && {!(_target getVariable ["BBUS_PHONES_powerOn", false])} }
    ] call ace_interact_menu_fnc_createAction;
    [_x, 0, ["ACE_MainActions"], _jCfg] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _jOff] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _jOn] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_jammer_cell", "bbus_phones_jammer_sat", "bbus_phones_jammer_wifi"];

// FM/AM Transmitter & Receiver ACE actions
{
    private _tuneFm = [
        "BBUS_PHONES_TuneFmRadio", (if (_x == "bbus_phones_fm_transmitter") then {"FM Transmitter - Tune Radio"} else {"FM Receiver - Tune Radio"}), "",
        { ["OPEN", _target] call BBUS_PHONES_fnc_fmRadio; },
        { alive _target }
    ] call ace_interact_menu_fnc_createAction;
    private _putdownFmHs = [
        "BBUS_PHONES_FmPutdownHandset", "Put Down Handset", "",
        { call BBUS_PHONES_fnc_putdownHandsetLocal; },
        { !isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull]) && {(player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _target} },
        {}, [], [0, 0, 0], 4
    ] call ace_interact_menu_fnc_createAction;
    [_x, 0, ["ACE_MainActions"], _tuneFm] call ace_interact_menu_fnc_addActionToClass;
    [_x, 0, ["ACE_MainActions"], _putdownFmHs] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_fm_transmitter", "bbus_phones_fm_receiver"];

// Cell Data Centre: View connected devices grouped by Cell Tower (grid coords + distance)
private _viewDevs = [
    "BBUS_PHONES_ViewDevices", "View Connected Devices", "",
    {
        playSound "click";
        private _nid = _target getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
        ["VIEW_DEVICES", _nid, player] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
    },
    { alive _target },
    {}, [], _groundPos, 15, [false, false, false, false, true]
] call ace_interact_menu_fnc_createAction;
["bbus_phones_cell_datacentre", 0, ["ACE_MainActions"], _viewDevs] call ace_interact_menu_fnc_addActionToClass;

// Street Payphone (FREE, ACE handset pick-up/put-down only)
private _payPickup = [
    "BBUS_PHONES_PayPickup", "Payphone - Pick Up Handset", "",
    {
        private _ans = [_target, false] call BBUS_PHONES_fnc_pickupHandsetLocal;
        if (!_ans) then { ["OPEN", _target] call BBUS_PHONES_fnc_payphoneUI; };
    },
    { alive _target && {!(_target getVariable ["BBUS_PHONES_damaged", false])} && {isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull])} },
    {}, [], [0, 0, 1.1], 4
] call ace_interact_menu_fnc_createAction;
private _payPutdown = [
    "BBUS_PHONES_PayPutdown", "Put Down Handset", "",
    { call BBUS_PHONES_fnc_putdownHandsetLocal; },
    { !isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull]) && {(player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _target} },
    {}, [], [0, 0, 1.1], 4
] call ace_interact_menu_fnc_createAction;
["bbus_phones_payphone", 0, ["ACE_MainActions"], _payPickup] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_payphone", 0, ["ACE_MainActions"], _payPutdown] call ace_interact_menu_fnc_addActionToClass;

// Wired Landline Phone (zero-power, non-jammable point-to-point!)
private _llPickup = [
    "BBUS_PHONES_LandlinePickup", "Landline Phone - Pick Up Handset", "",
    {
        private _peer = _target getVariable ["BBUS_PHONES_landlinePeer", objNull];
        if (isNull _peer || {!alive _peer}) exitWith {
            playSound "addItemFailed";
            ["No landline linked. Use Link Wired Landline Phones module.", 5] call BBUS_PHONES_fnc_showHint;
        };
        private _freq = _target getVariable ["BBUS_PHONES_landlineFreq", "333.3"];
        _target setVariable ["BBUS_PHONES_activeCallFreq", _freq, true];
        _target setVariable ["BBUS_PHONES_llOffHook", true, true];
        [_target, false] call BBUS_PHONES_fnc_pickupHandsetLocal;
        ["LINK", _freq, 8, false, true] call BBUS_PHONES_fnc_linkPhoneRadio;

        if !(_peer getVariable ["BBUS_PHONES_llOffHook", false]) then {
            [_peer, ["bbus_phone_pbx_ringtone", 30]] remoteExecCall ["say3D", 0];
            ["Landline ringing peer...", 4] call BBUS_PHONES_fnc_showHint;
        } else {
            ["Landline connected!", 3] call BBUS_PHONES_fnc_showHint;
        };
    },
    { alive _target && {isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull])} },
    {}, [], [0, 0, 0], 4
] call ace_interact_menu_fnc_createAction;
private _llPutdown = [
    "BBUS_PHONES_LandlinePutdown", "Put Down Landline Handset", "",
    {
        _target setVariable ["BBUS_PHONES_llOffHook", false, true];
        _target setVariable ["BBUS_PHONES_activeCallFreq", "", true];
        call BBUS_PHONES_fnc_putdownHandsetLocal;
    },
    { !isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull]) && {(player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _target} },
    {}, [], [0, 0, 0], 4
] call ace_interact_menu_fnc_createAction;
["bbus_phones_landline_phone", 0, ["ACE_MainActions"], _llPickup] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_landline_phone", 0, ["ACE_MainActions"], _llPutdown] call ace_interact_menu_fnc_addActionToClass;


// Apply procedural screen textures to laptops & supported phones on init (Eden + Zeus)
{
    [_x, "init", { params ["_o"]; [_o] call BBUS_PHONES_fnc_setDeviceScreen; }, true, [], true] call CBA_fnc_addClassEventHandler;
    { [_x] call BBUS_PHONES_fnc_setDeviceScreen; } forEach (allMissionObjects _x);
} forEach [
    "bbus_phones_listener_cell", "bbus_phones_listener_sat", "bbus_phones_listener_rf",
    "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
    "bbus_phones_sat_deployed", "bbus_phones_landline_phone"
];

// Make world phones inoperable when hit directly by a projectile or destroyed
private _onPhoneDamaged = {
    params ["_unit"];
    if (isNull _unit || {_unit getVariable ["BBUS_PHONES_damaged", false]}) exitWith {};
    _unit setVariable ["BBUS_PHONES_damaged", true, true];
    _unit setVariable ["BBUS_PHONES_displayStatus", "DAMAGED", true];
    _unit setVariable ["BBUS_PHONES_displayPeer", "", true];
    ["STOP", _unit] call BBUS_PHONES_fnc_worldSpeaker;
    [_unit] call BBUS_PHONES_fnc_setDeviceScreen;
};
BBUS_PHONES_fnc_onPhoneDamaged = _onPhoneDamaged;
{
    [_x, "init", {
        params ["_o"];
        _o allowDamage true;
        _o addEventHandler ["HitPart", { (_this # 0) params ["_u"]; [_u] call BBUS_PHONES_fnc_onPhoneDamaged; }];
        _o addEventHandler ["Hit", { params ["_u", "", "_dmg"]; if (_dmg > 0.001) then { [_u] call BBUS_PHONES_fnc_onPhoneDamaged; }; }];
        _o addEventHandler ["Killed", { params ["_u"]; [_u] call BBUS_PHONES_fnc_onPhoneDamaged; }];
    }, true, [], true] call CBA_fnc_addClassEventHandler;
    {
        _x allowDamage true;
        _x addEventHandler ["HitPart", { (_this # 0) params ["_u"]; [_u] call BBUS_PHONES_fnc_onPhoneDamaged; }];
        _x addEventHandler ["Hit", { params ["_u", "", "_dmg"]; if (_dmg > 0.001) then { [_u] call BBUS_PHONES_fnc_onPhoneDamaged; }; }];
        _x addEventHandler ["Killed", { params ["_u"]; [_u] call BBUS_PHONES_fnc_onPhoneDamaged; }];
    } forEach (allMissionObjects _x);
} forEach [
    "bbus_phones_phone_analogue", "bbus_phones_phone_sip_t2", "bbus_phones_phone_sip_t3", "bbus_phones_phone_sip_t4",
    "bbus_phones_sat_deployed", "bbus_phones_landline_phone", "bbus_phones_payphone"
];


// TeleXi 5G Modem: Network ID configuration menu (registers to matching Cell Centre)
private _m5gCfg = [
    "BBUS_PHONES_ReconfigModem5G", "TeleXi 5G Modem - Set Network ID", "",
    { ["OPEN", _target] call BBUS_PHONES_fnc_reconfigUI; },
    { alive _target },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
["bbus_phones_modem_5g", 0, ["ACE_MainActions"], _m5gCfg] call ace_interact_menu_fnc_addActionToClass;

// Status Monitor (connection strength + linked devices) for 5G & VDSL Modems
private _modemStatus = [
    "BBUS_PHONES_ModemStatus", "Check Status / Signal", "",
    {
        private _m = _target;
        private _pwr = if (alive _m && {_m getVariable ["BBUS_PHONES_powerOn", true]}) then { "ON" } else { "OFF" };
        private _mVar = vehicleVarName _m;
        private _connDevs = count (((allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4") + (allMissionObjects "bbus_phones_router") + (allMissionObjects "bbus_phones_pbx_unit")) select {
            if (!alive _x || {_x isEqualTo _m}) then { false } else {
                private _cm = _x getVariable ["BBUS_PHONES_connectedModem", objNull];
                private _rt = _x getVariable ["BBUS_PHONES_routerTarget", objNull];
                private _cmVar = _x getVariable ["BBUS_PHONES_connectedModemVar", ""];
                private _rtVar = _x getVariable ["BBUS_PHONES_routerTargetVar", ""];
                private _viaRouter = false;
                if (!isNull _cm && {_cm isKindOf "bbus_phones_router"}) then {
                    _viaRouter = ((["RESOLVE_TARGET", _cm] call BBUS_PHONES_fnc_routerNet) isEqualTo _m);
                };
                (_cm isEqualTo _m) || {_rt isEqualTo _m} || {_viaRouter} || {_mVar != "" && {(_cmVar == _mVar) || {_rtVar == _mVar}}}
            }
        });
        private _lines = [format ["MODEM STATUS (%1)", if (_m isKindOf "bbus_phones_modem_5g") then { "5G" } else { "VDSL" }], format ["Power: %1", _pwr]];
        if (_m isKindOf "bbus_phones_modem_5g") then {
            private _nid = _m getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
            private _tRng = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
            private _towers = (allMissionObjects "bbus_phones_cell_tower") select {
                alive _x && {_x getVariable ["BBUS_PHONES_powerOn", true]} && {(_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _nid}
            };
            private _jammed = ["IS_JAMMED", "cell", getPosATL _m] call BBUS_PHONES_fnc_ewSystem;
            private _bestPct = 0;
            private _bestDist = -1;
            {
                private _d = _m distance _x;
                if (_bestDist < 0 || {_d < _bestDist}) then { _bestDist = _d; };
                if (_tRng > 0 && {_d <= _tRng}) then {
                    private _loss = (damage _x * 0.5) + ((_d / _tRng) * 0.5);
                    private _pct = round ((1 - (_loss min 1)) * 100) max 0;
                    if (_pct > _bestPct) then { _bestPct = _pct; };
                };
            } forEach _towers;
            _lines pushBack format ["Network: %1", _nid];
            _lines pushBack (if (_jammed) then { "Signal: 0% (JAMMED)" } else { if (_bestDist < 0) then { "Signal: 0% (NO TOWER)" } else { format ["Signal: %1%% (nearest %2m)", _bestPct, round _bestDist] } });
        } else {
            private _vp = _m getVariable ["BBUS_PHONES_vdslProvider", objNull];
            private _vpOk = (!isNull _vp && {alive _vp} && {_vp getVariable ["BBUS_PHONES_powerOn", true]});
            private _vpState = if (isNull _vp) then { "UNLINKED" } else { if (!alive _vp) then { "DESTROYED" } else { if (!(_vp getVariable ["BBUS_PHONES_powerOn", true])) then { "POWER OFF" } else { "ONLINE" } } };
            _lines pushBack format ["VDSL Provider: %1", _vpState];
            _lines pushBack format ["Line Quality: %1%%", if (_vpOk) then { 100 } else { 0 }];
        };
        _lines pushBack format ["Connected Devices: %1", _connDevs];
        [_lines joinString "
", 8] call BBUS_PHONES_fnc_showHint;
    },
    { alive _target },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
["bbus_phones_modem_5g", 0, ["ACE_MainActions"], _modemStatus] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_modem_vdsl", 0, ["ACE_MainActions"], _modemStatus] call ace_interact_menu_fnc_addActionToClass;

// Disconnect All Devices from 5G or VDSL Modem
private _modemDisconnectAll = [
    "BBUS_PHONES_ModemDisconnectAll", "Disconnect All Devices", "",
    {
        private _m = _target;
        private _mVar = vehicleVarName _m;
        private _count = 0;
        {
            private _cm = _x getVariable ["BBUS_PHONES_connectedModem", objNull];
            private _cmVar = _x getVariable ["BBUS_PHONES_connectedModemVar", ""];
            if ((_cm isEqualTo _m) || {_mVar != "" && {_cmVar == _mVar}}) then {
                private _pid = _x getVariable ["BBUS_PHONES_pbxId", ""];
                private _ext = _x getVariable ["BBUS_PHONES_pbxExt", ""];
                if (_pid != "" && {_ext != ""}) then {
                    ["UNREGISTER_PBX", _pid, _ext, _x] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
                };
                _x setVariable ["BBUS_PHONES_connectedModem", objNull, true];
                _x setVariable ["BBUS_PHONES_connType", "", true];
                _x setVariable ["BBUS_PHONES_sipStatus", "NONE", true];
                [_x] call BBUS_PHONES_fnc_setDeviceScreen;
                _count = _count + 1;
            };
        } forEach ((allMissionObjects "bbus_phones_phone_analogue") + (allMissionObjects "bbus_phones_phone_sip_t2") + (allMissionObjects "bbus_phones_phone_sip_t3") + (allMissionObjects "bbus_phones_phone_sip_t4"));
        {
            private _cm = _x getVariable ["BBUS_PHONES_connectedModem", objNull];
            private _cmVar = _x getVariable ["BBUS_PHONES_connectedModemVar", ""];
            if ((_cm isEqualTo _m) || {_mVar != "" && {_cmVar == _mVar}}) then {
                if (_m isKindOf "bbus_phones_modem_5g") then {
                    ["SET_PBX_CELL_MODEM", _x, _m, false] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
                };
                _x setVariable ["BBUS_PHONES_connectedModem", objNull, true];
                _x setVariable ["BBUS_PHONES_connType", "", true];
                _x setVariable ["BBUS_PHONES_allowCellCalls", false, true];
                _x setVariable ["BBUS_PHONES_pbxCellNum", "NONE", true];
                _count = _count + 1;
            };
        } forEach (allMissionObjects "bbus_phones_pbx_unit");
        {
            private _rt = _x getVariable ["BBUS_PHONES_routerTarget", objNull];
            private _rtVar = _x getVariable ["BBUS_PHONES_routerTargetVar", ""];
            if ((_rt isEqualTo _m) || {_mVar != "" && {_rtVar == _mVar}}) then {
                _x setVariable ["BBUS_PHONES_routerTarget", objNull, true];
                _x setVariable ["BBUS_PHONES_routerTargetVar", "", true];
                _count = _count + 1;
            };
        } forEach (allMissionObjects "bbus_phones_router");
        playSound "kestrel4500_exit_button_click";
        [format ["Disconnected %1 device(s) from modem.", _count], 5] call BBUS_PHONES_fnc_showHint;
    },
    { alive _target },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
["bbus_phones_modem_5g", 0, ["ACE_MainActions"], _modemDisconnectAll] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_modem_vdsl", 0, ["ACE_MainActions"], _modemDisconnectAll] call ace_interact_menu_fnc_addActionToClass;

// VDSL Modem Power ON/OFF via ACE Interaction
private _vdslOff = [
    "BBUS_PHONES_VdslModemOff", "Power OFF", "",
    { _target setVariable ["BBUS_PHONES_powerOn", false, true]; playSound "kestrel4500_exit_button_click"; },
    { alive _target && {_target getVariable ["BBUS_PHONES_powerOn", true]} },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
private _vdslOn = [
    "BBUS_PHONES_VdslModemOn", "Power ON", "",
    { _target setVariable ["BBUS_PHONES_powerOn", true, true]; playSound "ComputerInit1"; },
    { alive _target && {!(_target getVariable ["BBUS_PHONES_powerOn", true])} },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
["bbus_phones_modem_vdsl", 0, ["ACE_MainActions"], _vdslOff] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_modem_vdsl", 0, ["ACE_MainActions"], _vdslOn] call ace_interact_menu_fnc_addActionToClass;

// Network Router (bbus_phones_router): Master/Slave single-target model (20m Draw3D cable + 5s viewer)
private _rSetTgt = [
    "BBUS_PHONES_RouterSetTarget", "Router - Set Target (Modem / PBX)", "",
    { ["START_CABLE", _target, "TARGET"] call BBUS_PHONES_fnc_routerNet; },
    { alive _target && {isNull (missionNamespace getVariable ["BBUS_PHONES_pendingRouterCable", objNull])} },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
private _rSetMst = [
    "BBUS_PHONES_RouterSetMaster", "Router - Set Master (Another Router)", "",
    { ["START_CABLE", _target, "MASTER"] call BBUS_PHONES_fnc_routerNet; },
    { alive _target && {isNull (missionNamespace getVariable ["BBUS_PHONES_pendingRouterCable", objNull])} },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
private _rFinishMst = [
    "BBUS_PHONES_RouterFinishMaster", "Router - Set as Master", "",
    { ["FINISH_CABLE", _target] call BBUS_PHONES_fnc_routerNet; },
    {
        alive _target &&
        {(missionNamespace getVariable ["BBUS_PHONES_pendingRouterKind", ""]) == "MASTER"} &&
        {private _s = missionNamespace getVariable ["BBUS_PHONES_pendingRouterCable", objNull]; !isNull _s && {!(_s isEqualTo _target)}}
    },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
private _rFinishTgt = [
    "BBUS_PHONES_RouterFinishTarget", "Router - Set as Target", "",
    { ["FINISH_CABLE", _target] call BBUS_PHONES_fnc_routerNet; },
    {
        alive _target &&
        {(missionNamespace getVariable ["BBUS_PHONES_pendingRouterKind", ""]) == "TARGET"} &&
        {!isNull (missionNamespace getVariable ["BBUS_PHONES_pendingRouterCable", objNull])}
    },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
private _rCancel = [
    "BBUS_PHONES_RouterCancelCable", "Router - Cancel Cable", "",
    { ["CANCEL_CABLE"] call BBUS_PHONES_fnc_routerNet; },
    { !isNull (missionNamespace getVariable ["BBUS_PHONES_pendingRouterCable", objNull]) },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
private _rShow = [
    "BBUS_PHONES_RouterShowConns", "Router - Show Connections", "",
    { ["SHOW_CONNECTIONS", _target] call BBUS_PHONES_fnc_routerNet; },
    { alive _target },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;

["bbus_phones_router", 0, ["ACE_MainActions"], _rSetTgt] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_router", 0, ["ACE_MainActions"], _rSetMst] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_router", 0, ["ACE_MainActions"], _rFinishMst] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_router", 0, ["ACE_MainActions"], _rCancel] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_router", 0, ["ACE_MainActions"], _rShow] call ace_interact_menu_fnc_addActionToClass;
{
    [_x, 0, ["ACE_MainActions"], _rFinishTgt] call ace_interact_menu_fnc_addActionToClass;
} forEach ["bbus_phones_modem_5g", "bbus_phones_modem_vdsl", "bbus_phones_pbx_unit"];

// VDSL Provider (Land_dp_transformer_F): Power ON/OFF only (no tapping or reconfig)
private _vpOff = [
    "BBUS_PHONES_VdslProvOff", "VDSL Provider - Power OFF", "",
    { _target setVariable ["BBUS_PHONES_powerOn", false, true]; playSound "kestrel4500_exit_button_click"; },
    { alive _target && {_target getVariable ["BBUS_PHONES_powerOn", true]} },
    {}, [], _groundPos, 6
] call ace_interact_menu_fnc_createAction;
private _vpOn = [
    "BBUS_PHONES_VdslProvOn", "VDSL Provider - Power ON", "",
    { _target setVariable ["BBUS_PHONES_powerOn", true, true]; playSound "ComputerInit1"; },
    { alive _target && {!(_target getVariable ["BBUS_PHONES_powerOn", true])} },
    {}, [], _groundPos, 6
] call ace_interact_menu_fnc_createAction;
private _vpFinish = [
    "BBUS_PHONES_VdslFinish", "VDSL Provider - Connect Modem Here", "",
    { ["FINISH_VDSL_CABLE", _target] call BBUS_PHONES_fnc_routerNet; },
    { alive _target && {!isNull (missionNamespace getVariable ["BBUS_PHONES_pendingVdslModem", objNull])} },
    {}, [], _groundPos, 6
] call ace_interact_menu_fnc_createAction;
["bbus_phones_vdsl_provider", 0, ["ACE_MainActions"], _vpOff] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_vdsl_provider", 0, ["ACE_MainActions"], _vpOn] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_vdsl_provider", 0, ["ACE_MainActions"], _vpFinish] call ace_interact_menu_fnc_addActionToClass;

// PyrgoCom VDSL Modem: unlimited-range cable to VDSL Provider
private _vmStart = [
    "BBUS_PHONES_VdslStart", "VDSL Modem - Connect to Provider", "",
    { ["START_VDSL_CABLE", _target] call BBUS_PHONES_fnc_routerNet; },
    { alive _target && {isNull (missionNamespace getVariable ["BBUS_PHONES_pendingVdslModem", objNull])} },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
private _vmCancel = [
    "BBUS_PHONES_VdslCancel", "VDSL Modem - Cancel Cable", "",
    { ["CANCEL_VDSL_CABLE"] call BBUS_PHONES_fnc_routerNet; },
    { !isNull (missionNamespace getVariable ["BBUS_PHONES_pendingVdslModem", objNull]) },
    {}, [], _groundPos, 4
] call ace_interact_menu_fnc_createAction;
["bbus_phones_modem_vdsl", 0, ["ACE_MainActions"], _vmStart] call ace_interact_menu_fnc_addActionToClass;
["bbus_phones_modem_vdsl", 0, ["ACE_MainActions"], _vmCancel] call ace_interact_menu_fnc_addActionToClass;


// Upstream LAN node destruction/damage handlers (routers, modems, PBX units)
if (isServer) then {
    {
        [_x, "Killed", {
            params ["_obj"];
            _obj setVariable ["BBUS_PHONES_damaged", true, true];
            _obj setVariable ["BBUS_PHONES_powerOn", false, true];
            ["BBUS_PHONES_DeviceDamaged", [_obj]] call CBA_fnc_globalEvent;
            ["BBUS_PHONES_PowerChanged", [_obj, false]] call CBA_fnc_globalEvent;
            ["BBUS_PHONES_DeviceDisconnected", [_obj, "LAN_UPSTREAM", "", netId _obj]] call CBA_fnc_globalEvent;
        }] call CBA_fnc_addClassEventHandler;
        [_x, "Hit", {
            params ["_obj", "", "_dmg"];
            if (_dmg > 0.25 && {!(_obj getVariable ["BBUS_PHONES_damaged", false])}) then {
                _obj setVariable ["BBUS_PHONES_damaged", true, true];
                ["BBUS_PHONES_DeviceDamaged", [_obj]] call CBA_fnc_globalEvent;
                ["BBUS_PHONES_DeviceDisconnected", [_obj, "LAN_UPSTREAM", "", netId _obj]] call CBA_fnc_globalEvent;
            };
        }] call CBA_fnc_addClassEventHandler;
    } forEach ["bbus_phones_router", "bbus_phones_modem_5g", "bbus_phones_modem_vdsl", "bbus_phones_pbx_unit"];
};
