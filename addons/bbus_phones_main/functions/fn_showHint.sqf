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
