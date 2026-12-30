/*
 * FM/AM Radio Transmitter & Receiver controller (80.00 - 120.00 MHz).
 * Reuses BBUS_PHONES_fnc_worldSpeaker (GroundWeaponHolder TFAR initialized speaker radio).
 */
params ["_cmd", ["_arg", ""]];

private _obj = uiNamespace getVariable ["BBUS_PHONES_activeFmObj", objNull];
if (_cmd == "OPEN" && {_arg isEqualType objNull}) then {
    _obj = _arg;
    uiNamespace setVariable ["BBUS_PHONES_activeFmObj", _obj];
};
if (isNull _obj) exitWith {};

private _syncReceivers = {
    params ["_freqStr", "_active"];
    private _normF = (parseNumber _freqStr) toFixed 2;
    {
        if (alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]}) then {
            private _rxF = (parseNumber (_x getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2;
            if (_rxF == _normF) then {
                if (_active) then {
                    ["START", _x, _normF, 10] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0];
                } else {
                    private _stillHasTx = count ((allMissionObjects "bbus_phones_fm_transmitter") select {
                        alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]} && {((parseNumber (_x getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2) == _normF}
                    }) > 0;
                    if (!_stillHasTx) then { ["STOP", _x] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0]; };
                };
            };
        };
    } forEach (allMissionObjects "bbus_phones_fm_receiver");
};

switch (_cmd) do {
    case "OPEN": {
        createDialog "BBUS_PHONES_FmRadio_Dialog";
        playSound "click";
        private _isTx = (_obj isKindOf "bbus_phones_fm_transmitter");
        ctrlSetText [9901, if (_isTx) then { "FM/AM TRANSMITTER" } else { "FM/AM RECEIVER" }];
        ctrlSetText [9902, if (_obj getVariable ["BBUS_PHONES_fmOn", false]) then { format ["ON | %1 MHz", _obj getVariable ["BBUS_PHONES_fmFreq", "98.50"]] } else { "OFF" }];
        ctrlSetText [9903, _obj getVariable ["BBUS_PHONES_fmFreq", "98.50"]];
    };
    case "SET": {
        private _fNum = ((parseNumber _arg) max 80) min 120;
        private _fStr = _fNum toFixed 2;
        _obj setVariable ["BBUS_PHONES_fmFreq", _fStr, true];
        _obj setVariable ["BBUS_PHONES_fmOn", true, true];
        ctrlSetText [9903, _fStr];
        ctrlSetText [9902, format ["ON | %1 MHz", _fStr]];

        if (_obj isKindOf "bbus_phones_fm_transmitter") then {
            [_fStr, true] call _syncReceivers;
            ["LINK", _fStr, 0, false, true] call BBUS_PHONES_fnc_linkPhoneRadio;
            if (!isNil "BBUS_PHONES_fnc_pickupHandsetLocal") then {
                [_obj, false] call BBUS_PHONES_fnc_pickupHandsetLocal;
            };
        } else {
            private _hasTx = count ((allMissionObjects "bbus_phones_fm_transmitter") select {
                alive _x && {_x getVariable ["BBUS_PHONES_fmOn", false]} && {((parseNumber (_x getVariable ["BBUS_PHONES_fmFreq", "98.50"])) toFixed 2) == _fStr}
            }) > 0;
            if (_hasTx) then { ["START", _obj, _fStr, 10] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0]; } else { ["STOP", _obj] remoteExecCall ["BBUS_PHONES_fnc_worldSpeaker", 0]; };
        };
    };
    case "OFF": {
        private _oldF = _obj getVariable ["BBUS_PHONES_fmFreq", "98.50"];
        _obj setVariable ["BBUS_PHONES_fmOn", false, true];
        playSound "kestrel4500_exit_button_click";
        ctrlSetText [9902, "OFF"];
        if (_obj isKindOf "bbus_phones_fm_transmitter") then {
            [_oldF, false] call _syncReceivers;
            ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
            if ((player getVariable ["BBUS_PHONES_handsetBase", objNull]) isEqualTo _obj && {!isNil "BBUS_PHONES_fnc_putdownHandsetLocal"}) then {
                call BBUS_PHONES_fnc_putdownHandsetLocal;
            };
        } else {
            ["STOP", _obj] call BBUS_PHONES_fnc_worldSpeaker;
        };
    };
};
