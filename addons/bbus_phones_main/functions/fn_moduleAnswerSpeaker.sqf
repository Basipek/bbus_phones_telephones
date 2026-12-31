/*
 * BBUS_PHONES_fnc_moduleAnswerSpeaker (Zeus Module Wrapper)
 * Answers an incoming call on the attached phone on speaker and connects Zeus to it.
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
    ["ANSWER_CALL", _attached, true] call BBUS_PHONES_fnc_zeusModules;
};
if (isServer) then { deleteVehicle _logic; };
true
