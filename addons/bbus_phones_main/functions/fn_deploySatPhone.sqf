/*
 * BBUS_PHONES_fnc_deploySatPhone (Client)
 * Deploys a packable satellite phone item into the world or packs a deployed unit back into inventory.
 *
 * Params:
 *   0: _action   (String) — "DEPLOY" | "PACK"
 *   1: _target   (Object) — Deployed sat phone object (for PACK)
 *   2: _savedKey (String) — Saved persistent ID key (optional)
 */
params ["_action", ["_target", objNull], ["_savedKey", ""]];
if (_action == "DEPLOY") then {
    if !("bbus_phones_sat_packable" in magazines player) exitWith {};
    player removeMagazine "bbus_phones_sat_packable";
    private _pos = player modelToWorld [0, 1.2, 0];
    private _sat = createVehicle ["bbus_phones_sat_deployed", _pos, [], 0, "CAN_COLLIDE"];
    _sat setDir (getDir player);

    if (_savedKey != "" && {_savedKey in BBUS_PHONES_packedSatMeta}) then {
        (BBUS_PHONES_packedSatMeta get _savedKey) params ["_satId", "_relay", "_lastTgt", "_hist", "_msgs"];
        private _newKey = format ["satobj_%1", netId _sat];
        BBUS_PHONES_satIdCache set [_newKey, _satId];
        BBUS_PHONES_satRelayCache set [_newKey, _relay];
        BBUS_PHONES_satLastTargetCache set [_newKey, _lastTgt];
        BBUS_PHONES_satCallHistCache set [_newKey, _hist];
        BBUS_PHONES_msgCache set [_newKey, _msgs];
        _sat setVariable ["BBUS_PHONES_satId", _satId, true];
        if (!isNull _relay) then { _sat setVariable ["BBUS_PHONES_selectedRelay", _relay, true]; };
        BBUS_PHONES_packedSatMeta deleteAt _savedKey;
    };
};

if (_action == "PACK" && {!isNull _target}) then {
    ["STOP", _target] call BBUS_PHONES_fnc_worldSpeaker;
    private _key = format ["satobj_%1", netId _target];
    private _satId = BBUS_PHONES_satIdCache getOrDefault [_key, _target getVariable ["BBUS_PHONES_satId", format ["SAT-%1", 100 + floor random 899]]];
    BBUS_PHONES_packedSatMeta set [_satId, [
        _satId,
        BBUS_PHONES_satRelayCache getOrDefault [_key, _target getVariable ["BBUS_PHONES_selectedRelay", objNull]],
        BBUS_PHONES_satLastTargetCache getOrDefault [_key, ""],
        BBUS_PHONES_satCallHistCache getOrDefault [_key, []],
        BBUS_PHONES_msgCache getOrDefault [_key, []]
    ]];
    deleteVehicle _target;
    player addMagazine "bbus_phones_sat_packable";
};
