params [["_logic", objNull], ["_units", []], ["_activated", true]];
if (!_activated || {isNull _logic}) exitWith { true };

private _attached = attachedTo _logic;
if (hasInterface && {!isNull _attached}) then {
    ["OPEN", _attached, "ZEUS"] call BBUS_PHONES_fnc_reconfigUI;
};

if (isServer) then {
    deleteVehicle _logic;
};
true
