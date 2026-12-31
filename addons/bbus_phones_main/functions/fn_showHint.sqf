/*
 * BBUS_PHONES_fnc_showHint (Client)
 * Displays a tokenized hintSilent message that auto-clears after _duration seconds without clobbering newer hints.
 *
 * Params:
 *   0: _msg      (String) — Hint text
 *   1: _duration (Number) — Display duration in seconds (default 5)
 */
params ["_msg", ["_duration", 5]];
if (!hasInterface) exitWith {};
hintSilent _msg;
private _token = diag_tickTime;
player setVariable ["BBUS_PHONES_lastHintToken", _token];
[{
    params ["_t"];
    if ((player getVariable ["BBUS_PHONES_lastHintToken", -1]) == _t) then {
        hintSilent "";
    };
}, [_token], _duration] call CBA_fnc_waitAndExecute;
