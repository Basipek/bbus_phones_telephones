/*
 * Link two Wired Landline Phones (bbus_phones_landline_phone) point-to-point
 * OR link two Network Routers (bbus_phones_router) pair by pair:
 *  - Eden mode: sync this module to BOTH landline phones or routers.
 *  - Zeus mode: click module on Device A, then click module on Device B.
 */
params [["_logic", objNull], ["_units", []], ["_activated", true]];
if (!_activated || {isNull _logic}) exitWith { true };

private _pairPhones = {
    params ["_a", "_b"];
    if (isNull _a || {isNull _b} || {_a isEqualTo _b}) exitWith {};
    _a setVariable ["BBUS_PHONES_landlinePeer", _b, true];
    _b setVariable ["BBUS_PHONES_landlinePeer", _a, true];
    private _freq = format ["%1", (900 + ((floor random 990) / 10)) toFixed 1];
    _a setVariable ["BBUS_PHONES_landlineFreq", _freq, true];
    _b setVariable ["BBUS_PHONES_landlineFreq", _freq, true];
};

// Zeus curator mode: attachedTo _logic is the clicked object
private _attached = attachedTo _logic;
if (!isNull _attached && {hasInterface} && {!isNull (findDisplay 312)}) exitWith {
    if (_attached isKindOf "bbus_phones_modem_vdsl") exitWith {
        missionNamespace setVariable ["BBUS_PHONES_pendingVdslLink", _attached];
        ["VDSL Modem selected — place module on a VDSL Provider to link.", 5] call BBUS_PHONES_fnc_showHint;
        deleteVehicle _logic;
        true
    };
    if (_attached isKindOf "bbus_phones_vdsl_provider") exitWith {
        private _vm = missionNamespace getVariable ["BBUS_PHONES_pendingVdslLink", objNull];
        if (!isNull _vm && {alive _vm}) then {
            _vm setVariable ["BBUS_PHONES_vdslProvider", _attached, true];
            missionNamespace setVariable ["BBUS_PHONES_pendingVdslLink", objNull];
            ["VDSL Modem linked to VDSL Provider!", 5] call BBUS_PHONES_fnc_showHint;
        } else {
            ["Select a VDSL Modem first.", 4] call BBUS_PHONES_fnc_showHint;
        };
        deleteVehicle _logic;
        true
    };
    if (_attached isKindOf "bbus_phones_router") exitWith {
        private _first = missionNamespace getVariable ["BBUS_PHONES_pendingRouterLink", objNull];
        if (isNull _first || {!alive _first} || {_first isEqualTo _attached}) then {
            missionNamespace setVariable ["BBUS_PHONES_pendingRouterLink", _attached];
            ["Slave router selected — place module on Master router to link.", 5] call BBUS_PHONES_fnc_showHint;
        } else {
            ["SET_MASTER", _first, _attached] call BBUS_PHONES_fnc_routerNet;
            missionNamespace setVariable ["BBUS_PHONES_pendingRouterLink", objNull];
            ["Router master set!", 5] call BBUS_PHONES_fnc_showHint;
        };
        deleteVehicle _logic;
        true
    };
    private _pendRouter = missionNamespace getVariable ["BBUS_PHONES_pendingRouterLink", objNull];
    if (!isNull _pendRouter && {alive _pendRouter} && {
        _attached isKindOf "bbus_phones_modem_5g" ||
        {_attached isKindOf "bbus_phones_modem_vdsl"} ||
        {_attached isKindOf "bbus_phones_pbx_unit"}
    }) exitWith {
        if (["SET_TARGET", _pendRouter, _attached] call BBUS_PHONES_fnc_routerNet) then {
            ["Router target set!", 5] call BBUS_PHONES_fnc_showHint;
        } else {
            ["Failed to set router target.", 4] call BBUS_PHONES_fnc_showHint;
        };
        missionNamespace setVariable ["BBUS_PHONES_pendingRouterLink", objNull];
        deleteVehicle _logic;
        true
    };
    if !(_attached isKindOf "bbus_phones_landline_phone") exitWith {
        ["Click on a Wired Landline Phone, Router, Modem, or PBX.", 4] call BBUS_PHONES_fnc_showHint;
        deleteVehicle _logic;
        true
    };
    private _first = missionNamespace getVariable ["BBUS_PHONES_pendingLandline", objNull];
    if (isNull _first || {!alive _first} || {_first isEqualTo _attached}) then {
        missionNamespace setVariable ["BBUS_PHONES_pendingLandline", _attached];
        ["Landline A selected — place module on Landline B to link.", 5] call BBUS_PHONES_fnc_showHint;
    } else {
        [_first, _attached] call _pairPhones;
        missionNamespace setVariable ["BBUS_PHONES_pendingLandline", objNull];
        ["Wired Landline Phones linked!", 5] call BBUS_PHONES_fnc_showHint;
    };
    deleteVehicle _logic;
    true
};

// Eden synced mode
if (isServer) then {
    private _src = if (count _units > 0) then { _units } else { synchronizedObjects _logic };
    private _phones = _src select { _x isKindOf "bbus_phones_landline_phone" };
    if (count _phones >= 2) then {
        [_phones # 0, _phones # 1] call _pairPhones;
    };
    private _routers = _src select { _x isKindOf "bbus_phones_router" };
    if (count _routers >= 2) then {
        for "_i" from 0 to (count _routers - 2) do {
            ["SET_MASTER", _routers # _i, _routers # (_i + 1)] call BBUS_PHONES_fnc_routerNet;
        };
    };
};
true
