/*
 * BBUS_PHONES_fnc_moduleClearListener (Zeus Module Wrapper)
 * Clears captured logs/SMS/call cache on the attached SIGINT listener.
 *
 * Params:
 *   0: _logic     (Object) — Module logic object
 *   1: _units     (Array)  — Synchronized units (unused)
 *   2: _activated (Bool)   — Activation flag
 */
params [["_logic", objNull], ["_units", []], ["_activated", true]];
if (!_activated || {isNull _logic}) exitWith { true };
private _attached = attachedTo _logic;
if (hasInterface && {local _logic}) then {
    ["CLEAR_LISTENER", _attached] call BBUS_PHONES_fnc_zeusModules;
};
if (isServer) then { deleteVehicle _logic; };
true
