/*
 * BBUS_PHONES_fnc_initPhoneItem (Server)
 * Mission-maker wrapper around BBUS_PHONES_fnc_dbPhones ("INIT_PHONE_ITEM").
 * Cleanly creates/adds a pre-initialized phone item into a box/holder/unit with a forced _magId,
 * OR reconfigures an existing _magId without adding a new item (preserving owner & cleaning old DB keys).
 *
 * Params:
 *   0: _container (Object) — Box/holder/unit to add magazine to (pass objNull to only reconfigure _magId)
 *   1: _class     (String) — Magazine classname (e.g. "bbus_phones_cell_t2", "bbus_phones_sat_t3"); "" to only reconfigure
 *   2: _magId     (Number|String) — Forced ID / ammo count (1..998). Use 0 or "" to auto-assign.
 *   3: _opts      (Array)  — Optional key-value pairs:
 *        ["netId", "5G-Netpek"], ["number", "55501"], ["satId", "SAT-HQ"],
 *        ["ringtone", "bbus_phone_altRingtone"], ["dnd", true/false],
 *        ["vibrate", true/false], ["messages", [...]], ["contacts", [...]]
 *
 * Returns: String _magId (e.g. "42"), or "" if failed.
 */
params [
    ["_container", objNull, [objNull]],
    ["_class", "", [""]],
    ["_magId", 0, [0, ""]],
    ["_opts", [], [[]]]
];
if (!isServer) exitWith { "" };
["INIT_PHONE_ITEM", _container, _class, _magId, _opts] call BBUS_PHONES_fnc_dbPhones
