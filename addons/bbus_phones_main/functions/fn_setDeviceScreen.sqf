/*
 * Procedural screen textures via ArmA 3 setObjectTextureGlobal (#(rgb,...)text(...)).
 * - Laptops (bbus_phones_listener_*) display their listener type + scan state on selection 1.
 * - Desk / Sat / Landline phones display digital clock on top line, status/ext on line 2, peer/status on line 3.
 */
params ["_obj", ["_line1", ""], ["_line2", ""], ["_fgHex", "#66ff88"], ["_bgHex", "#08120d"], ["_line3", ""]];
if (isNull _obj || {_obj isKindOf "CAManBase"}) exitWith {};

private _cls = typeOf _obj;
private _selNames = getArray (configFile >> "CfgVehicles" >> _cls >> "hiddenSelections");
if (count _selNames == 0) exitWith {};

// Prefer a screen/display selection if defined, otherwise fall back to selection 0
private _selIdx = -1;
{
    private _n = toLower _x;
    if (_n find "screen" >= 0 || {_n find "display" >= 0 || {_n find "lcd" >= 0}}) exitWith {
        _selIdx = _forEachIndex;
    };
} forEach _selNames;
if (_selIdx < 0) then { _selIdx = 0; };

if (_line1 == "") then {
    switch (true) do {
        case (_obj isKindOf "bbus_phones_listener_rf"): {
            _line1 = "RF LISTENER";
            _line2 = if (_obj getVariable ["BBUS_PHONES_scanning", false]) then { "SCANNING..." } else { "READY" };
            _fgHex = "#ff8866";
            _bgHex = "#180a08";
        };
        case (_obj isKindOf "bbus_phones_listener_sat"): {
            _line1 = "SAT LISTENER";
            _line2 = if (_obj getVariable ["BBUS_PHONES_scanning", false]) then { "SCANNING..." } else { "READY" };
            _fgHex = "#ffcc66";
            _bgHex = "#181004";
        };
        case (_obj isKindOf "bbus_phones_listener_cell"): {
            _line1 = "CELL LISTENER";
            _line2 = if (_obj getVariable ["BBUS_PHONES_scanning", false]) then { "SCANNING..." } else { "READY" };
            _fgHex = "#66ddff";
            _bgHex = "#061018";
        };
        case (_obj isKindOf "bbus_phones_sat_deployed"): {
            private _sId = _obj getVariable ["BBUS_PHONES_satId", "SAT"];
            private _peer = _obj getVariable ["BBUS_PHONES_displayPeer", ""];
            private _st = _obj getVariable ["BBUS_PHONES_displayStatus", ""];
            if (_peer != "") then {
                _line1 = _st;
                _line2 = _peer;
                _fgHex = "#66ff88";
            } else {
                private _relay = _obj getVariable ["BBUS_PHONES_selectedRelay", objNull];
                private _strTxt = "NO RELAY";
                if (!isNull _relay && {alive _relay}) then {
                    private _r = _relay getVariable ["BBUS_PHONES_relayMaxRange", getNumber (configFile >> "CfgVehicles" >> typeOf _relay >> "bbus_phones_relayRange")];
                    private _d = _obj distance _relay;
                    private _pct = if (_r > 0 && {_d > _r}) then { 0 } else {
                        private _loss = (damage _relay * 0.65) + (if (_r > 0) then { (_d / _r) * 0.35 } else { 0 });
                        round ((1 - (_loss min 1)) * 100) max 0
                    };
                    _strTxt = format ["SIG: %1%%", _pct];
                };
                private _satMwi = _obj getVariable ["BBUS_PHONES_hasUnreadMsg", false];
                _line1 = format ["CoSat-P %1", _sId];
                _line2 = if (_satMwi) then { format ["%1 [MSG]", _strTxt] } else { _strTxt };
                _fgHex = if (_satMwi) then { "#ffcc44" } else { "#99ffbb" };
            };
        };
        case (_obj isKindOf "bbus_phones_landline_phone"): {
            private _peer = _obj getVariable ["BBUS_PHONES_landlinePeer", objNull];
            _line1 = "LANDLINE";
            _line2 = if (!isNull _peer && {alive _peer}) then {
                if (_obj getVariable ["BBUS_PHONES_llOffHook", false]) then { "ACTIVE CALL" } else { "LINKED" }
            } else {
                "UNLINKED"
            };
            _fgHex = "#ffdd88";
            _bgHex = "#100c04";
        };
        case (_obj getVariable ["BBUS_PHONES_damaged", false] || {!alive _obj}): {
            _line1 = "OFFLINE";
            _line2 = "DAMAGED";
            _fgHex = "#ff4444";
            _bgHex = "#180404";
        };
        default {
            // SIP / Analogue desk phones: clock moved one line UP (its own top line)
            private _dt = daytime;
            private _hh = floor _dt;
            private _mm = floor ((_dt - _hh) * 60);
            private _clk = format ["%1:%2", if (_hh < 10) then { format ["0%1", _hh] } else { str _hh }, if (_mm < 10) then { format ["0%1", _mm] } else { str _mm }];
            private _ext = _obj getVariable ["BBUS_PHONES_pbxExt", "---"];
            private _peer = _obj getVariable ["BBUS_PHONES_displayPeer", ""];
            private _st = _obj getVariable ["BBUS_PHONES_displayStatus", ""];
            private _hasMsg = _obj getVariable ["BBUS_PHONES_hasUnreadMsg", false];
            _line1 = if (_hasMsg) then { format ["%1 [MSG]", _clk] } else { _clk };
            if (_peer != "") then {
                _line2 = if (_st != "") then { _st } else { "CALL" };
                _line3 = _peer;
                _fgHex = switch (_st) do {
                    case "ON HOLD":  { "#ffd600" };
                    case "INCOMING": { "#ffcc44" };
                    case "DIALING":  { "#88ddff" };
                    default          { "#66ff88" };
                };
            } else {
                private _sipSt = _obj getVariable ["BBUS_PHONES_sipStatus", "NONE"];
                _line2 = format ["EXT:%1", if (_ext == "") then {"---"} else {_ext}];
                _line3 = if (_hasMsg) then { format ["%1 | MSG", _sipSt] } else { _sipSt };
                _fgHex = if (_hasMsg) then { "#ffcc44" } else { if (_sipSt == "REGISTERED") then { "#88ffaa" } else { "#ffcc66" } };
            };
        };
    };
};

// Escape quotes and build newline-separated text for procedural syntax
private _safe1 = (_line1 splitString '"') joinString "'";
private _safe2 = (_line2 splitString '"') joinString "'";
private _safe3 = (_line3 splitString '"') joinString "'";
private _parts = [_safe1];
if (_safe2 != "") then { _parts pushBack _safe2; };
if (_safe3 != "") then { _parts pushBack _safe3; };
private _texText = _parts joinString "\n";

private _isListener = (_obj isKindOf "bbus_phones_listener_cell");
if (_isListener && {count _selNames > 1}) then { _selIdx = 1; };
private _proc = if (_isListener) then {
    format ['#(rgb,1024,512,3)text(1,0,"EtelkaMonospaceProBold",0.12,"%1","%2","%3")', _bgHex, _fgHex, _texText]
} else {
    format ['#(rgb,512,256,3)text(1,0,"PuristaMedium",0.11,"%1","%2","%3")', _bgHex, _fgHex, _texText]
};
_obj setObjectTextureGlobal [_selIdx, _proc];
