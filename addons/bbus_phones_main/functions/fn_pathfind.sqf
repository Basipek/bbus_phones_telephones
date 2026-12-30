/*
 * Unified Network Pathfinder (Multi-Hop BFS for Cell Towers!)
 *
 * CELL:
 *   1. Find nearest alive/powered tower matching _netId within BBUS_PHONES_cellTowerRange.
 *   2. BFS across other alive/powered towers matching _netId to reach the matching Cell Centre.
 *   3. Returns [_ok, _strengthPct0to100, _loss0to1, _routeArray, _reason].
 *
 * SAT:
 *   Checks distance & damage to selected bbus_phones_sat_relay.
 */
params ["_cat", "_fromObj", ["_toObj", objNull], ["_netId", "5G-Netpek"]];

if (isNull _fromObj || {!alive _fromObj}) exitWith { [false, 0, 1, [], "ENDPOINT_INVALID"] };

private _range = missionNamespace getVariable ["BBUS_PHONES_cellTowerRange", 3500];
private _lossEnabled = missionNamespace getVariable ["BBUS_PHONES_enablePacketLoss", true];

if (["IS_JAMMED", "cell", getPosATL _fromObj] call BBUS_PHONES_fnc_ewSystem && {_cat == "cell"}) exitWith { [false, 0, 1, [], "FAILED"] };
if (_cat == "cell") exitWith {
    private _centres = (allMissionObjects "bbus_phones_cell_datacentre") select {
        alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _netId}
    };
    if (count _centres == 0) exitWith { [false, 0, 1, [], "NO_CELL_CENTRE"] };
    private _matchingTowers = (allMissionObjects "bbus_phones_cell_tower") select {
        alive _x && {(_x getVariable ["BBUS_PHONES_powerOn", true])} && {(_x getVariable ["BBUS_PHONES_netId", "5G-Netpek"]) == _netId}
    };

    private _nearestTower = {
        params ["_obj"];
        private _best = objNull;
        private _bestDist = _range;
        {
            private _d = _obj distance _x;
            if (_d < _bestDist) then { _bestDist = _d; _best = _x; };
        } forEach _matchingTowers;
        [_best, _bestDist]
    };

    // BFS from entry tower -> other matching towers -> ANY matching Cell Centre in range
    private _bfsToCentre = {
        params ["_startTower"];
        private _queue = [[_startTower]];
        private _visited = [_startTower];
        private _found = [];
        while {count _queue > 0 && {count _found == 0}} do {
            private _path = _queue deleteAt 0;
            private _curr = _path select (count _path - 1);
            private _reachCentres = _centres select { (_curr distance _x) <= _range };
            if (count _reachCentres > 0) then {
                _found = _path + [_reachCentres # 0];
            } else {
                {
                    if (!(_x in _visited) && {(_curr distance _x) <= _range}) then {
                        _visited pushBack _x;
                        _queue pushBack (_path + [_x]);
                    };
                } forEach _matchingTowers;
            };
        };
        _found
    };

    ([_fromObj] call _nearestTower) params ["_fromTower", "_fromDist"];
    if (isNull _fromTower) exitWith { [false, 0, 1, [], "UNABLE"] };

    private _fromPath = [_fromTower] call _bfsToCentre;
    if (count _fromPath == 0) exitWith { [false, 0, 1, [], "FAILED"] };

    private _loss = if (_lossEnabled) then {
        ((_fromDist / _range) * 0.45) + (damage _fromTower * 0.45)
    } else { 0 };

    private _route = _fromPath;

    if (!isNull _toObj) then {
        ([_toObj] call _nearestTower) params ["_toTower", "_toDist"];
        if (isNull _toTower) exitWith { [false, 0, 1, [], "UNABLE"] };
        private _toPath = [_toTower] call _bfsToCentre;
        if (count _toPath == 0) exitWith { [false, 0, 1, [], "FAILED"] };
        _route = _route + _toPath;
        if (_lossEnabled) then {
            _loss = _loss max (((_toDist / _range) * 0.45) + (damage _toTower * 0.45));
        };
    };

    _loss = _loss min 1 max 0;
    private _strength = round ((1 - _loss) * 100);
    if (_strength <= 0) exitWith { [false, 0, 1, [], "UNABLE"] };
    [true, _strength, _loss, _route, "OK"]
};

if (["IS_JAMMED", "sat", getPosATL _fromObj] call BBUS_PHONES_fnc_ewSystem && {_cat == "sat"}) exitWith { [false, 0, 1, [], "FAILED"] };
if (_cat == "sat") exitWith {
    private _relay = _fromObj getVariable ["BBUS_PHONES_selectedRelay", objNull];
    if (isNull _relay || {!alive _relay} || {!(_relay getVariable ["BBUS_PHONES_powerOn", true])}) exitWith {
        // Caller must select a relay; receiver does not need to lock onto one
        [false, 0, 1, [], "NO_RELAY"]
    };

    // 0 = unlimited range unless reconfigured via Eden or ACE Reconfigure
    private _r = _relay getVariable ["BBUS_PHONES_relayMaxRange", getNumber (configFile >> "CfgVehicles" >> typeOf _relay >> "bbus_phones_relayRange")];

    private _loss = if (_lossEnabled) then { damage _relay * 0.65 } else { 0 };

    if (_r > 0) then {
        private _dFrom = _fromObj distance _relay;
        if (_dFrom > _r) exitWith { [false, 0, 1, [], "UNABLE"] };
        if (_lossEnabled) then { _loss = _loss + ((_dFrom / _r) * 0.35); };

        if (!isNull _toObj) then {
            private _dTo = _toObj distance _relay;
            if (_dTo > _r) exitWith { [false, 0, 1, [], "UNABLE"] };
            if (_lossEnabled) then { _loss = _loss max ((damage _relay * 0.65) + ((_dTo / _r) * 0.35)); };
        };
    };

    _loss = _loss min 1 max 0;
    private _strength = round ((1 - _loss) * 100);
    if (_strength <= 0) exitWith { [false, 0, 1, [], "UNABLE"] };
    [true, _strength, _loss, [_relay], "OK"]
};

[false, 0, 1, [], "UNKNOWN_CAT"]
