/*
 * TFAR Phone Radio Link/Unlink (compatible with TFAR Beta & v0.9.12).
 * - Preserves player's own SW radio(s) and settings across calls.
 * - Uses a generation token so ending a call before TFAR finishes initializing
 *   the temporary radio never leaves the player stuck with it or loses their radio.
 * - Optional _pressTangent param (false for Tap Receiver/Listener listening).
 */
params ["_mode", ["_freqStr", ""], ["_vol", 7], ["_speaker", false], ["_pressTangent", true]];
if (!hasInterface) exitWith {};

private _restoreSaved = {
    params ["_saved"];
    {
        _x params ["_origItem", "_origSettings"];
        if !(_origItem in (assignedItems player)) then {
            player linkItem _origItem;
        };
        if (!isNil "_origSettings" && {!isNil "TFAR_fnc_setSwSettings"}) then {
            [_origItem, _origSettings] call TFAR_fnc_setSwSettings;
        };
    } forEach _saved;
};

if (_mode == "LINK") exitWith {
    // Already linked: retune the existing mock radio immediately (e.g. when switching calls)
    if (player getVariable ["BBUS_PHONES_tempRadioGiven", false]) exitWith {
        player setVariable ["BBUS_PHONES_pendingLinkArgs", [_freqStr, _vol, _speaker, _pressTangent]];
        private _radio = player getVariable ["BBUS_PHONES_tempRadioId", ""];
        if (_radio == "" && {!isNil "TFAR_fnc_activeSwRadio"}) then { _radio = call TFAR_fnc_activeSwRadio; };
        if (!isNil "_radio" && {_radio != ""} && {_radio != "TFAR_anprc152"}) then {
            if (!isNil "TFAR_fnc_setChannelFrequency") then {
                for "_ch" from 1 to 8 do {
                    [_radio, _ch, _freqStr] call TFAR_fnc_setChannelFrequency;
                };
            };
            if (!isNil "TFAR_fnc_setSwFrequency") then {
                [_radio, _freqStr] call TFAR_fnc_setSwFrequency;
            };
            if (!isNil "TFAR_fnc_setSwVolume") then {
                [_radio, _vol] call TFAR_fnc_setSwVolume;
            };
            if (!isNil "TFAR_fnc_setSwSpeaker") then {
                [_radio, _speaker] call TFAR_fnc_setSwSpeaker;
            };
            // Release tangent briefly so TFAR/TS3 restarts transmitting on the new frequency
            if (!isNil "TFAR_fnc_onSwTangentReleased") then {
                call TFAR_fnc_onSwTangentReleased;
            };
            if (_pressTangent) then {
                private _txGen = player getVariable ["BBUS_PHONES_linkGen", 0];
                [{
                    params ["_expectedGen"];
                    if ((player getVariable ["BBUS_PHONES_linkGen", 0]) == _expectedGen && {player getVariable ["BBUS_PHONES_tempRadioGiven", false]}) then {
                        if (!isNil "TFAR_fnc_onSwTangentPressed") then {
                            call TFAR_fnc_onSwTangentPressed;
                        };
                    };
                }, [_txGen], 0.08] call CBA_fnc_waitAndExecute;
            };
        };
    };
    player setVariable ["BBUS_PHONES_pendingLinkArgs", [_freqStr, _vol, _speaker, _pressTangent]];

    private _myGen = (player getVariable ["BBUS_PHONES_linkGen", 0]) + 1;
    player setVariable ["BBUS_PHONES_linkGen", _myGen];

    // 1. Save & unlink player's existing SW radio(s)
    private _saved = [];
    {
        if (!isNil "TFAR_fnc_isRadio" && {_x call TFAR_fnc_isRadio}) then {
            _saved pushBack [_x, _x call TFAR_fnc_getSwSettings];
            player unlinkItem _x;
        };
    } forEach (assignedItems player);
    player setVariable ["BBUS_PHONES_savedSwRadios", _saved];

    // 2. Grant temporary AN/PRC-152
    player linkItem "TFAR_anprc152";
    player setVariable ["BBUS_PHONES_tempRadioGiven", true];
    player setVariable ["BBUS_PHONES_tempRadioId", ""];

    // 3. Wait for TFAR to initialize the radio instance ID
    [
        {
            params ["", "", "", "", "_gen"];
            if ((player getVariable ["BBUS_PHONES_linkGen", 0]) != _gen) exitWith { true };
            private _r = call TFAR_fnc_activeSwRadio;
            (!isNil "_r" && {_r != ""} && {_r != "TFAR_anprc152"})
        },
        {
            params ["_freq", "_v", "_sp", "_doTx", "_gen", "_savedList"];
            private _radio = call TFAR_fnc_activeSwRadio;

            // Call ended / UNLINK ran before TFAR finished initializing
            if ((player getVariable ["BBUS_PHONES_linkGen", 0]) != _gen || {!(player getVariable ["BBUS_PHONES_tempRadioGiven", false])}) exitWith {
                private _savedNames = _savedList apply { _x # 0 };
                if (!isNil "_radio" && {_radio != ""} && {!(_radio in _savedNames)}) then {
                    player unlinkItem _radio;
                };
                if ("TFAR_anprc152" in (assignedItems player) && {!("TFAR_anprc152" in _savedNames)}) then {
                    player unlinkItem "TFAR_anprc152";
                };
                {
                    _x params ["_origItem", "_origSettings"];
                    if !(_origItem in (assignedItems player)) then { player linkItem _origItem; };
                    if (!isNil "_origSettings" && {!isNil "TFAR_fnc_setSwSettings"}) then {
                        [_origItem, _origSettings] call TFAR_fnc_setSwSettings;
                    };
                } forEach _savedList;
            };

            if (isNil "_radio" || {_radio == ""}) exitWith {};

            player setVariable ["BBUS_PHONES_tempRadioId", _radio];
            private _latest = player getVariable ["BBUS_PHONES_pendingLinkArgs", []];
            if (count _latest == 4) then {
                _latest params ["_lFreq", "_lVol", "_lSp", "_lTx"];
                _freq = _lFreq; _v = _lVol; _sp = _lSp; _doTx = _lTx;
            };
            private _uid = getPlayerUID player;

            if (!isNil "TFAR_fnc_setRadioOwner") then {
                [_radio, _uid] call TFAR_fnc_setRadioOwner;
            };
            if (!isNil "TFAR_fnc_setChannelFrequency") then {
                for "_ch" from 1 to 8 do {
                    [_radio, _ch, _freq] call TFAR_fnc_setChannelFrequency;
                };
            };
            if (!isNil "TFAR_fnc_setSwFrequency") then {
                [_radio, _freq] call TFAR_fnc_setSwFrequency;
            };
            if (!isNil "TFAR_fnc_setSwVolume") then {
                [_radio, _v] call TFAR_fnc_setSwVolume;
            };
            if (!isNil "TFAR_fnc_setSwSpeaker") then {
                [_radio, _sp] call TFAR_fnc_setSwSpeaker;
            };

            if (_doTx) then {
                [{
                    params ["_txGen"];
                    if ((player getVariable ["BBUS_PHONES_linkGen", 0]) == _txGen && {player getVariable ["BBUS_PHONES_tempRadioGiven", false]}) then {
                        if (!isNil "TFAR_fnc_onSwTangentPressed") then {
                            call TFAR_fnc_onSwTangentPressed;
                        };
                    };
                }, [_gen], 0.1] call CBA_fnc_waitAndExecute;
            };
        },
        [_freqStr, _vol, _speaker, _pressTangent, _myGen, _saved],
        3,
        {
            // Timeout fallback: clean up uninitialized mock radio & restore player's radio
            params ["", "", "", "", "_gen", "_savedList"];
            if ((player getVariable ["BBUS_PHONES_linkGen", 0]) != _gen) exitWith {};
            private _savedNames = _savedList apply { _x # 0 };
            if ("TFAR_anprc152" in (assignedItems player) && {!("TFAR_anprc152" in _savedNames)}) then {
                player unlinkItem "TFAR_anprc152";
            };
            private _cur = call TFAR_fnc_activeSwRadio;
            if (!isNil "_cur" && {_cur != ""} && {!(_cur in _savedNames)}) then {
                player unlinkItem _cur;
            };
            player setVariable ["BBUS_PHONES_tempRadioGiven", false];
            player setVariable ["BBUS_PHONES_tempRadioId", ""];
            {
                _x params ["_origItem", "_origSettings"];
                if !(_origItem in (assignedItems player)) then { player linkItem _origItem; };
                if (!isNil "_origSettings" && {!isNil "TFAR_fnc_setSwSettings"}) then {
                    [_origItem, _origSettings] call TFAR_fnc_setSwSettings;
                };
            } forEach _savedList;
            player setVariable ["BBUS_PHONES_savedSwRadios", []];
        }
    ] call CBA_fnc_waitUntilAndExecute;
};

if (_mode == "UNLINK") exitWith {
    player setVariable ["BBUS_PHONES_linkGen", (player getVariable ["BBUS_PHONES_linkGen", 0]) + 1];
    if (!isNil "TFAR_fnc_onSwTangentReleased") then {
        call TFAR_fnc_onSwTangentReleased;
    };

    private _saved = player getVariable ["BBUS_PHONES_savedSwRadios", []];
    private _savedNames = _saved apply { _x # 0 };

    if (player getVariable ["BBUS_PHONES_tempRadioGiven", false]) then {
        private _tempId = player getVariable ["BBUS_PHONES_tempRadioId", ""];
        if (_tempId != "" && {!(_tempId in _savedNames)}) then {
            player unlinkItem _tempId;
        };
        if ("TFAR_anprc152" in (assignedItems player) && {!("TFAR_anprc152" in _savedNames)}) then {
            player unlinkItem "TFAR_anprc152";
        };
        private _curSw = if (!isNil "TFAR_fnc_activeSwRadio") then { call TFAR_fnc_activeSwRadio } else { "" };
        if (!isNil "_curSw" && {_curSw != ""} && {!(_curSw in _savedNames)}) then {
            player unlinkItem _curSw;
        };
        player setVariable ["BBUS_PHONES_tempRadioGiven", false];
        player setVariable ["BBUS_PHONES_tempRadioId", ""];
    };

    [_saved] call _restoreSaved;
    player setVariable ["BBUS_PHONES_savedSwRadios", []];
};
