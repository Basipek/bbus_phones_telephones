/*
 * BBUS_PHONES_fnc_payphoneUI (Client)
 * Street payphone dialog controller (status restricted to CONNECTED | DIALING | RINGING | ENDED).
 *
 * Params:
 *   0: _cmd (String) — "OPEN" | "DIAL" | "ANSWER" | "HANGUP"
 *   1: _arg (Any)    — Payphone object on OPEN, or dialed number string
 */
// Street Payphone Simple Dial UI Controller
// Status display strictly restricted to: CONNECTED | DIALING | RINGING | ENDED
params ["_cmd", ["_arg", ""]];

private _obj = uiNamespace getVariable ["BBUS_PHONES_activePayphoneObj", objNull];
if (_cmd == "OPEN" && {_arg isEqualType objNull}) then {
    _obj = _arg;
    uiNamespace setVariable ["BBUS_PHONES_activePayphoneObj", _obj];
    uiNamespace setVariable ["BBUS_PHONES_activePayphoneMagId", format ["payobj_%1", netId _obj]];
    BBUS_PHONES_phoneObjects set [format ["payobj_%1", netId _obj], _obj];
};
if (isNull _obj) exitWith {};

private _magId = uiNamespace getVariable ["BBUS_PHONES_activePayphoneMagId", format ["payobj_%1", netId _obj]];
private _netId = _obj getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
private _myNum = _obj getVariable ["BBUS_PHONES_payphoneNum", ""];

private _mapSimpleStatus = {
    params ["_raw"];
    if (_raw find "CONNECTED" == 0) exitWith { "CONNECTED" };
    if (_raw find "DIALING" == 0)   exitWith { "DIALING" };
    if (_raw find "INCOMING" == 0 || {_raw find "RINGING" == 0}) exitWith { "RINGING" };
    "ENDED"
};

switch (_cmd) do {
    case "OPEN": {
        BBUS_PHONES_unreadCache set [_magId, false];
        if (_myNum == "") then {
            _myNum = format ["00%1", 100 + floor random 899];
            _obj setVariable ["BBUS_PHONES_payphoneNum", _myNum, true];
        };
        ["REGISTER_PAYPHONE", _magId, player, _netId, _obj, _myNum] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
        createDialog "BBUS_PHONES_Payphone_Dialog";
        playSound "click";
        ctrlSetText [9801, format ["PAYPHONE | %1", _myNum]];
        ctrlSetText [9802, [BBUS_PHONES_statusCache getOrDefault [_magId, "ENDED"]] call _mapSimpleStatus];
    };
    case "DIAL": {
        if (_arg == "") exitWith { playSound "kestrel4500_exit_button_click";
        ctrlSetText [9802, "ENDED"]; };
        ctrlSetText [9802, "DIALING"];
        ["DIAL", "cell", _myNum, _netId, _arg] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "ANSWER": {
        // Auto-pick up handset when pressing ANSWER for intuition
        if (isNull (player getVariable ["BBUS_PHONES_handsetObj", objNull])) then {
            [_obj, false] call BBUS_PHONES_fnc_pickupHandsetLocal;
        };
        ["ANSWER", "cell", _myNum, _netId, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
    case "HANGUP": {
        BBUS_PHONES_statusCache set [_magId, "ENDED"];
        ctrlSetText [9802, "ENDED"];
        ["HANGUP", "cell", _myNum, _netId, ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
    };
};
