params [["_logic", objNull], ["_units", []], ["_activated", true]];
if (!_activated || {isNull _logic}) exitWith { true };
private _attached = attachedTo _logic;
if (hasInterface && {local _logic}) then {
    ["OPEN_INJECT_LISTENER", _attached] call BBUS_PHONES_fnc_zeusModules;
};
if (isServer) then { deleteVehicle _logic; };
true
