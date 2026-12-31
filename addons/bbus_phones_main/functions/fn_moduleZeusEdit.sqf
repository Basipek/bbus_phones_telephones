/*
 * BBUS_PHONES_fnc_moduleZeusEdit (Zeus Module Wrapper)
 * Opens the Zeus-privileged reconfiguration dialog (including wiretap & lock toggles) for the attached device.
 *
 * Params:
 *   0: _logic     (Object) — Module logic object
 *   1: _units     (Array)  — Synchronized units (unused)
 *   2: _activated (Bool)   — Activation flag
 */
params [["_logic", objNull], ["_units", []], ["_activated", true]];
if (!_activated || {isNull _logic}) exitWith { true };

private _attached = attachedTo _logic;
if (hasInterface && {local _logic} && {!isNull _attached}) then {
    ["OPEN", _attached, "ZEUS"] call BBUS_PHONES_fnc_reconfigUI;
};

if (isServer) then {
    deleteVehicle _logic;
};
true
