/*
 * BBUS_PHONES_fnc_getPhoneState
 * Clean read-only helper for mission triggers & scripts.
 *
 * Params:
 *   0: _target (Object | Number | String) — World phone object OR item phone _magId (e.g. 42 or "42")
 *   1: _prop   (String, optional)         — Specific key to return directly (e.g. "inCall", "ringing", "lastSms", "damaged")
 *
 * Returns:
 *   - If _prop omitted: HashMap of all known state fields.
 *   - If _prop given:   Direct value of that field.
 *
 * Trigger examples:
 *   [42, "inCall"] call BBUS_PHONES_fnc_getPhoneState
 *   [42, "ringing"] call BBUS_PHONES_fnc_getPhoneState
 *   ([42, "lastSms"] call BBUS_PHONES_fnc_getPhoneState) == "SecretPassword"
 *   [myDeskPhone, "inCall"] call BBUS_PHONES_fnc_getPhoneState
 *   [myDeskPhone, "damaged"] call BBUS_PHONES_fnc_getPhoneState
 */
params [
    ["_target", objNull, [objNull, 0, ""]],
    ["_prop", "", [""]]
];

private _isObj = (_target isEqualType objNull);
private _obj = if (_isObj) then { _target } else { objNull };
private _magId = if (_isObj) then {
    if (!isNull _obj) then {
        private _cand = "";
        if (_obj isKindOf "bbus_phones_payphone") then { _cand = format ["payobj_%1", netId _obj]; };
        if (_cand == "" && {_obj isKindOf "bbus_phones_sat_deployed"}) then { _cand = format ["satobj_%1", netId _obj]; };
        if (_cand == "" && {
            (_obj isKindOf "bbus_phones_phone_analogue") ||
            {_obj isKindOf "bbus_phones_phone_sip_t2"} ||
            {_obj isKindOf "bbus_phones_phone_sip_t3"} ||
            {_obj isKindOf "bbus_phones_phone_sip_t4"} ||
            {_obj isKindOf "bbus_phones_landline_phone"}
        }) then { _cand = format ["pbxobj_%1", netId _obj]; };
        _cand
    } else { "" }
} else {
    if (_target isEqualType 0) then { str (round _target) } else { _target }
};

private _meta = if (_magId != "" && {!isNil "BBUS_PHONES_phoneMeta"}) then {
    BBUS_PHONES_phoneMeta getOrDefault [_magId, []]
} else { [] };

private _netId  = if (!(_meta isEqualTo [])) then { _meta # 0 } else { if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_netId", ""] } else { "" } };
private _num    = if (!(_meta isEqualTo [])) then { _meta # 1 } else { if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_payphoneNum", ""] } else { "" } };
private _satId  = if (!(_meta isEqualTo []) && {count _meta > 6}) then { _meta # 6 } else { if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_satId", ""] } else { "" } };
private _ext    = if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_pbxExt", ""] } else { "" };
private _pbxId  = if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_pbxId", ""] } else { "" };
private _mac    = if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_uid", ""] } else { "" };
private _msgs   = if (!(_meta isEqualTo []) && {count _meta > 5}) then { _meta # 5 } else { [] };

private _lastSms = "";
private _lastSmsSender = "";
private _lastSmsDir = "";
if (count _msgs > 0) then {
    (_msgs # (count _msgs - 1)) params [["_mPeer", ""], ["_mTxt", ""], ["_mType", "SMS"], ["_mDir", "IN"]];
    _lastSms = _mTxt;
    _lastSmsSender = _mPeer;
    _lastSmsDir = _mDir;
};

// Check active calls for any matching identifier
private _matchIds = [];
{ if (_x != "") then { _matchIds pushBackUnique _x; }; } forEach [_num, _satId, _ext, _mac];
private _inCall = false;
private _ringing = false;
private _callState = "IDLE";
private _callId = "";
private _peer = "";

if (!isNil "BBUS_PHONES_activeCalls" && {count _matchIds > 0}) then {
    {
        private _cid = _x;
        _y params ["_fId", "_tId", "_freq", "_q", "_st", "_fCat", "_fNid", "_rt", ["_t0", 0], ["_tCat", ""], ["_tNid", ""], ["_tDisp", ""]];
        private _hitFrom = (_fId in _matchIds);
        private _hitTo = (_tId in _matchIds) || {_tDisp in _matchIds};
        if (_hitFrom || {_hitTo}) exitWith {
            _callId = _cid;
            _callState = _st;
            _inCall = (_st in ["CONNECTED", "DIALING", "RINGING", "HOLD"]);
            _ringing = (_st == "RINGING" && {_hitTo});
            _peer = if (_hitFrom) then { if (_tDisp != "") then { _tDisp } else { _tId } } else { _fId };
        };
    } forEach BBUS_PHONES_activeCalls;
};

private _damaged    = if (!isNull _obj) then { (!alive _obj) || {_obj getVariable ["BBUS_PHONES_damaged", false]} } else { false };
private _powerOn    = if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_powerOn", true] } else { true };
private _locked     = if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_locked", false] } else { false };
private _tapped     = if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_tapped", false] } else { false };
private _autoAnswer = if (!isNull _obj) then { _obj getVariable ["BBUS_PHONES_autoAnswer", false] } else { false };
private _ringtone   = if (!isNull _obj) then {
    _obj getVariable ["BBUS_PHONES_ringtone", ""]
} else {
    if (_magId != "" && {!isNil "BBUS_PHONES_ringtoneMap"}) then { BBUS_PHONES_ringtoneMap getOrDefault [_magId, ""] } else { "" }
};

private _res = createHashMapFromArray [
    ["inCall", _inCall],
    ["ringing", _ringing],
    ["state", _callState],
    ["callId", _callId],
    ["peer", _peer],
    ["number", _num],
    ["ext", _ext],
    ["pbxId", _pbxId],
    ["mac", _mac],
    ["satId", _satId],
    ["netId", _netId],
    ["lastSms", _lastSms],
    ["lastSmsSender", _lastSmsSender],
    ["lastSmsDir", _lastSmsDir],
    ["damaged", _damaged],
    ["powerOn", _powerOn],
    ["locked", _locked],
    ["tapped", _tapped],
    ["autoAnswer", _autoAnswer],
    ["ringtone", _ringtone],
    ["magId", _magId]
];

if (_prop != "") exitWith { _res getOrDefault [_prop, nil] };
_res
