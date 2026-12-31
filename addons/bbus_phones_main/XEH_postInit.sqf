if (isServer) then {
    call BBUS_PHONES_fnc_initServer;
};

if (hasInterface) then {
    if (isNil "BBUS_PHONES_statusCache")        then { BBUS_PHONES_statusCache = createHashMap; };
    if (isNil "BBUS_PHONES_unreadCache")        then { BBUS_PHONES_unreadCache = createHashMap; };
    if (isNil "BBUS_PHONES_msgCache")           then { BBUS_PHONES_msgCache = createHashMap; };
    if (isNil "BBUS_PHONES_cellNumCache")       then { BBUS_PHONES_cellNumCache = createHashMap; };
    if (isNil "BBUS_PHONES_cellNetCache")       then { BBUS_PHONES_cellNetCache = createHashMap; };
    if (isNil "BBUS_PHONES_dndCache")           then { BBUS_PHONES_dndCache = createHashMap; };
    if (isNil "BBUS_PHONES_vibCache")           then { BBUS_PHONES_vibCache = createHashMap; };
    if (isNil "BBUS_PHONES_satIdCache")         then { BBUS_PHONES_satIdCache = createHashMap; };
    if (isNil "BBUS_PHONES_satRelayCache")      then { BBUS_PHONES_satRelayCache = createHashMap; };
    if (isNil "BBUS_PHONES_satLastTargetCache") then { BBUS_PHONES_satLastTargetCache = createHashMap; };
    if (isNil "BBUS_PHONES_satCallHistCache")   then { BBUS_PHONES_satCallHistCache = createHashMap; };
    if (isNil "BBUS_PHONES_cellCallHistCache")  then { BBUS_PHONES_cellCallHistCache = createHashMap; };
    if (isNil "BBUS_PHONES_sipCallHistCache")   then { BBUS_PHONES_sipCallHistCache = createHashMap; };
    if (isNil "BBUS_PHONES_sipHoldCache")       then { BBUS_PHONES_sipHoldCache = createHashMap; };
    if (isNil "BBUS_PHONES_speakerCache")       then { BBUS_PHONES_speakerCache = createHashMap; };
    if (isNil "BBUS_PHONES_ringtoneCache")      then { BBUS_PHONES_ringtoneCache = createHashMap; };
    if (isNil "BBUS_PHONES_previewRingPFH")     then { BBUS_PHONES_previewRingPFH = -1; };

    BBUS_PHONES_fnc_previewRingtone = {
        params ["_mode", ["_sndCls", ""]];
        if (BBUS_PHONES_previewRingPFH != -1) then {
            [BBUS_PHONES_previewRingPFH] call CBA_fnc_removePerFrameHandler;
            BBUS_PHONES_previewRingPFH = -1;
        };
        private _oldEm = player getVariable ["BBUS_PHONES_previewEmitter", objNull];
        if (!isNull _oldEm) then { deleteVehicle _oldEm; };
        player setVariable ["BBUS_PHONES_previewEmitter", objNull];

        if (_mode == "PLAY" && {_sndCls != ""}) then {
            private _em = "Land_HelipadEmpty_F" createVehicleLocal (getPosATL player);
            _em attachTo [player, [0, 0, 1.2]];
            _em say3D [_sndCls, 10];
            player setVariable ["BBUS_PHONES_previewEmitter", _em];
            if (_sndCls == "bbus_phone_pbx_ringtone") then {
                BBUS_PHONES_previewRingPFH = [{
                    params ["_args", "_pfh"];
                    _args params ["_e", "_s"];
                    if (isNull _e) exitWith { [_pfh] call CBA_fnc_removePerFrameHandler; BBUS_PHONES_previewRingPFH = -1; };
                    _e say3D [_s, 10];
                }, 6, [_em, _sndCls]] call CBA_fnc_addPerFrameHandler;
            };
        };
    };
    if (isNil "BBUS_PHONES_packedSatMeta")      then { BBUS_PHONES_packedSatMeta = createHashMap; };
    if (isNil "BBUS_PHONES_ringLoopHandle")     then { BBUS_PHONES_ringLoopHandle = -1; };
    if (isNil "BBUS_PHONES_dialToneHandle")     then { BBUS_PHONES_dialToneHandle = -1; };
    if (isNil "BBUS_PHONES_phoneObjects")       then { BBUS_PHONES_phoneObjects = createHashMap; };

    // Dropping an item phone during an active call does NOT end the call:
    // unlink player's radio, enable speaker automatically, and attach TFAR worldSpeaker to the container (GroundWeaponHolder or vehicle).
    // Bound via CBA "unit" player EH so it survives respawns and unit switches.
    BBUS_PHONES_fnc_attachPutEH = {
        params ["_u"];
        if (isNull _u || {_u getVariable ["BBUS_PHONES_putEhAdded", false]}) exitWith {};
        _u setVariable ["BBUS_PHONES_putEhAdded", true];
        _u addEventHandler ["Put", {
            params ["_unit", "_container", "_item"];
            if (isNull _container) exitWith {};
            private _cat = getText (configFile >> "CfgMagazines" >> _item >> "bbus_phones_category");
            if (_cat != "cell" && {_cat != "sat"} && {_cat != "pbx"}) exitWith {};

            private _activeFreq = _unit getVariable ["BBUS_PHONES_activeCallFreq", ""];
            if (_activeFreq != "") then {
                ["UNLINK"] call BBUS_PHONES_fnc_linkPhoneRadio;
                ["START", _container, _activeFreq, 10] call BBUS_PHONES_fnc_worldSpeaker;
                private _mId = if (_cat == "sat") then {
                    uiNamespace getVariable ["BBUS_PHONES_activeSatMagId", ""]
                } else {
                    uiNamespace getVariable ["BBUS_PHONES_activeCellMagId", ""]
                };
                if (_mId != "") then {
                    BBUS_PHONES_speakerCache set [_mId, true];
                    BBUS_PHONES_phoneObjects set [_mId, _container];
                };
                ["Phone dropped — call stays live on SPEAKER.", 4] call BBUS_PHONES_fnc_showHint;
            };
        }];
    };
    ["unit", { params ["_newUnit"]; [_newUnit] call BBUS_PHONES_fnc_attachPutEH; }, true] call CBA_fnc_addPlayerEventHandler;

    private _phoneChildren = {
        params ["_target"];
        private _actions = [];
        {
            _x params ["_cls", "_magId", "_cat", "_tier", "_brand", "_ammo"];
            private _numStr = if (_cat == "sat") then {
                BBUS_PHONES_satIdCache getOrDefault [_magId, if (_ammo >= 1 && {_ammo < 999}) then { format ["ID#%1", _ammo] } else { "Unregistered" }]
            } else {
                BBUS_PHONES_cellNumCache getOrDefault [_magId, if (_ammo >= 1 && {_ammo < 999}) then { format ["ID#%1", _ammo] } else { "Unregistered" }]
            };
            private _unread = if (BBUS_PHONES_unreadCache getOrDefault [_magId, false]) then { " *" } else { "" };
            private _st = BBUS_PHONES_statusCache getOrDefault [_magId, ""];
            private _inc = if (_st find "INCOMING" == 0) then { " [INCOMING]" } else { "" };
            private _label = format ["%1 (%2)%3%4", _brand, _numStr, _unread, _inc];

            private _act = [
                format ["BBUS_PHONES_Phone_%1", _magId],
                _label,
                "",
                {
                    params ["_t", "_p", "_params"];
                    _params params ["_c", "_id", "_catg", "_ammoVal"];
                    switch (_catg) do {
                        case "sat": { ["OPEN", player, _id, _c] call BBUS_PHONES_fnc_satUI; };
                        case "pbx": { ["OPEN", player, _id, _c] call BBUS_PHONES_fnc_sipUI; };
                        default     { ["OPEN", "", _id, _c] call BBUS_PHONES_fnc_cellUI; };
                    };
                },
                { true },
                {},
                [_cls, _magId, _cat, _ammo]
            ] call ace_interact_menu_fnc_createAction;
            _actions pushBack [_act, [], _target];
        } forEach ([_target, ""] call BBUS_PHONES_fnc_getPhoneMags);

        if ("bbus_phones_sat_packable" in magazines _target) then {
            private _savedKeys = keys BBUS_PHONES_packedSatMeta;
            if (count _savedKeys > 0) then {
                {
                    private _dep = [
                        format ["BBUS_PHONES_DeploySat_%1", _x],
                        format ["Deploy CoSat-P (%1)", _x],
                        "",
                        { params ["_t", "_p", "_params"]; ["DEPLOY", objNull, _params # 0] call BBUS_PHONES_fnc_deploySatPhone; },
                        { true }, {}, [_x]
                    ] call ace_interact_menu_fnc_createAction;
                    _actions pushBack [_dep, [], _target];
                } forEach _savedKeys;
            } else {
                private _dep = [
                    "BBUS_PHONES_DeploySat_New",
                    "Deploy CoSat-P (New)",
                    "",
                    { ["DEPLOY"] call BBUS_PHONES_fnc_deploySatPhone; },
                    { true }
                ] call ace_interact_menu_fnc_createAction;
                _actions pushBack [_dep, [], _target];
            };
        };

        if ("bbus_phones_ew_tap_receiver" in magazines _target) then {
            private _tapRx = [
                "BBUS_PHONES_OpenTapReceiver",
                "Tap Receiver (50m)",
                "\bbus_phones_main\images\wiretap_receiver.paa",
                { ["OPEN"] call BBUS_PHONES_fnc_tapUI; },
                { true }
            ] call ace_interact_menu_fnc_createAction;
            _actions pushBack [_tapRx, [], _target];
        };

        _actions
    };

    private _root = [
        "BBUS_PHONES_PhonesRoot",
        "Phones",
        "\a3\ui_f\data\igui\cfg\simpletasks\types\intel_ca.paa",
        {},
        { _target isEqualTo _player },
        _phoneChildren
    ] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _root, true] call ace_interact_menu_fnc_addActionToClass;

    call BBUS_PHONES_fnc_infraActions;
};
