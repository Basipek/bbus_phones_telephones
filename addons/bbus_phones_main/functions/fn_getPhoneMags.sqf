/*
 * Returns every physical BBUS phone magazine in a unit's inventory with its persistent ID.
 * Magazine limit is 999:
 *   - ammo 1..998 => registered persistent item ID (survives drop & pickup!)
 *   - ammo 999    => fresh unregistered item from Arsenal/Eden
 *
 * INPUT:  [_unit, _catFilter]  (_catFilter: "cell" | "sat" | "" for all)
 * OUTPUT: Array of [_magClass, _magIdStr, _cat, _tier, _brand, _ammo]
 */
params [["_unit", player], ["_filter", ""]];

private _prefix = switch (_filter) do {
    case "cell": { "bbus_phones_cell_" };
    case "sat":  { "bbus_phones_sat_" };
    case "pbx":  { "bbus_phones_voip_" };
    case "voip": { "bbus_phones_voip_" };
    default      { "bbus_phones_" };
};

private _results = [];
{
    _x params ["_cls", "_ammo"];
    if (_cls find _prefix == 0 && {_cls find "bbus_phones_cell_" == 0 || {_cls find "bbus_phones_sat_" == 0 || {_cls find "bbus_phones_voip_" == 0}}}) then {
        private _magId = if (_ammo >= 1 && {_ammo < 999}) then {
            str _ammo
        } else {
            format ["UNREG_%1_%2", _cls, _forEachIndex]
        };
        private _cat   = getText (configFile >> "CfgMagazines" >> _cls >> "bbus_phones_category");
        private _tier  = getNumber (configFile >> "CfgMagazines" >> _cls >> "bbus_phones_tier");
        private _brand = getText (configFile >> "CfgMagazines" >> _cls >> "bbus_phones_brand");
        _results pushBack [_cls, _magId, _cat, _tier, _brand, _ammo];
    };
} forEach (magazinesAmmoFull _unit);

_results
