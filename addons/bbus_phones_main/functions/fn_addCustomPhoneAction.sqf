/*
 * BBUS_PHONES_fnc_addCustomPhoneAction (Client)
 * Attaches an ACE "Phone Actions" menu to an arbitrary world object (used by Turn Into Phone Zeus module).
 *
 * Params:
 *   0: _obj (Object) — Target world object
 *   1: _cat (String) — Phone category ("cell" | "sat" | "pbx")
 */
params [["_obj", objNull], ["_cat", "cell"]];
if (!hasInterface || {isNull _obj}) exitWith {};
if (_obj getVariable ["BBUS_PHONES_customActionAdded", false]) exitWith {};
_obj setVariable ["BBUS_PHONES_customActionAdded", true];

private _act = [
    "BBUS_PHONES_CustomPhoneOpen",
    "Phone Actions",
    "",
    {
        params ["_target"];
        private _c = _target getVariable ["BBUS_PHONES_customPhoneCat", "cell"];
        switch (_c) do {
            case "cell": { ["OPEN", _target] call BBUS_PHONES_fnc_payphoneUI; };
            case "sat":  { ["OPEN", _target] call BBUS_PHONES_fnc_satUI; };
            default      { ["OPEN", _target] call BBUS_PHONES_fnc_sipUI; };
        };
    },
    { alive _target && {!(_target getVariable ["BBUS_PHONES_damaged", false])} }
] call ace_interact_menu_fnc_createAction;
[_obj, 0, ["ACE_MainActions"], _act] call ace_interact_menu_fnc_addActionToObject;
