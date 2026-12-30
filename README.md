# BBUS Phones and Telephones

An Arma 3 telecommunications & electronic warfare mod built on **CBA_A3**, **ACE 3**, and **TFAR** (TeamSpeak 3). Features tiered cell phones, satellite phones, PBX desk phones (analogue & SIP); payphones, one-way routers, simplified Internet and Cellular infrastructure, Intercell calls, FM/AM radio transmitter and receiver, jammers and listeners for each domain, and wiretaps.

---

## Credits

- **`bbus_phone_cell_turnMeOn.ogg`**: *Turn Me On* [LG Lotus ringtone]
- **`bbus_phone_pbx_ringtone.ogg`**: *GTA 3 Pager*
- **`bbus_phone_altRingtone.ogg`**: *Saints Row The Third Ringtone*
- **WW2 Phones Mod**: Inspiration & reference — https://steamcommunity.com/sharedfiles/filedetails/?id=2423977008

---

## Dependencies

- CBA_A3
- ACE 3
- Task Force Arrowhead Radio (TFAR Beta)

---

## Key Features

- **Uses TFAR**: Creates mock radios each time you connect to a call, and puts a radio on the ground if you turn on speakerphone.
- **Satellite Phones**: Satellite phone items and objects use **Sat Relays** to reach a target ID, and can change own target ID freely.
- **Cellular Infrastructure**: Cellphones, Modems and Payphones register to a **Cell Centre** to acquire a number and/or internet access. **Cell Towers** must connect devices to the centre. A centre can have its network ID changed to isolate systems.
- **Simple Private Branch Exchange**: Simple/Broken PBX desk phones with **Transfer**, **Register**, **Direct IP Calling** and **DID**. The desk phones connect to modems, routers or directly to PBX servers in order to register to an extension. PBX Servers can connect to **5G Modem**s to receive a DID number for Cell devices to reach, for now it just rings PBX extension 's'.
- **Tiered Items**: Phones and Jammers are written in tiers with increasing quality. While Jammers get increased max-range, phones get encryption, longer SMS and better UI.
- **Eden Attributes**: Most if not all configurations - such as **On/Off**, **Network ID**, **Cell Range**, **PBX ID** - can be set in the Eden editor using object attributes to allow mission-makers a lot more freedom.
- **ACE Actions**: Apart from a few exceptions, all objects and items use the ACE Interaction system to configure, use and hack systems.
- **Electronic Warfare**: Each domain has its own **Listener** and **Jammer**, allowing you to triangulate, tap or jam communications. As well as wiretap and tap listener objects that allow close-range espionage on specific network objects or phones directly.

---

## Mission-Making Reference

All phone/PBX/modem/router/VDSL-provider links in Eden use **Variable Names** (Eden object syncing is not used at all).

### 1. Turning Devices On / Off
```sqf
// Power OFF / ON any infrastructure object (Cell Centre, Tower, Sat Relay, PBX, VDSL Provider, Jammer)
myPbx setVariable ["BBUS_PHONES_powerOn", false, true];
myPbx setVariable ["BBUS_PHONES_powerOn", true, true];

// FM/AM Transmitter or Receiver
myFmTx setVariable ["BBUS_PHONES_fmOn", true, true];
myFmTx setVariable ["BBUS_PHONES_fmOn", false, true];
```

### 2. Reconfiguring Devices
```sqf
// Cell Centre / Tower / Payphone network ID & Intercell prefix (00-99)
myCellCentre setVariable ["BBUS_PHONES_netId", "5G-Netpek", true];
myCellCentre setVariable ["BBUS_PHONES_globalPrefix", "01", true];

// PBX config
myPbx setVariable ["BBUS_PHONES_pbxId", "PBX-HQ", true];
myPbx setVariable ["BBUS_PHONES_connectedModemVar", "my5gModem", true];
myPbx setVariable ["BBUS_PHONES_allowCellCalls", true, true];
myPbx setVariable ["BBUS_PHONES_pbxCellNum", "50123", true];

// Link VDSL Modem to a VDSL Provider
myVdslModem setVariable ["BBUS_PHONES_vdslProvider", myTransformer, true];

// Router target / master (single-target master/slave model)
["SET_TARGET", myRouter, myPbx] call BBUS_PHONES_fnc_routerNet;
["SET_MASTER", mySlaveRouter, myMasterRouter] call BBUS_PHONES_fnc_routerNet;

// Jammer tier (1 = max 500m, 2 = max 1500m) & radius
myJammer setVariable ["BBUS_PHONES_jamTier", 2, true];
myJammer setVariable ["BBUS_PHONES_jamRadius", 800, true];

// Register or unregister a phone programmatically on server
["REGISTER_PBX", "PBX-HQ", "101", mySipPhone, objNull, 2] call BBUS_PHONES_fnc_dbPhones;
["UNREGISTER_PBX", "PBX-HQ", "101", mySipPhone] call BBUS_PHONES_fnc_dbPhones;
["REGISTER_SAT", "SAT-ALPHA", mySatObj, format ["satobj_%1", netId mySatObj], 3, mySatObj] call BBUS_PHONES_fnc_dbPhones;
["REGISTER_PAYPHONE", format ["payobj_%1", netId myPayphone], myPayphone, "5G-Netpek", myPayphone, "77700"] call BBUS_PHONES_fnc_dbPhones;

// Link a PBX to a 5G modem for DID Cell calls & SMS (extension 's')
["SET_PBX_CELL_MODEM", myPbx, my5gModem, true] call BBUS_PHONES_fnc_dbPhones;
```

### 3. Reading Device Config & Power States
```sqf
private _isOn      = myPbx getVariable ["BBUS_PHONES_powerOn", true];
private _netId     = myCellCentre getVariable ["BBUS_PHONES_netId", "5G-Netpek"];
private _prefix    = myCellCentre getVariable ["BBUS_PHONES_globalPrefix", ""];
private _pbxId     = mySipPhone getVariable ["BBUS_PHONES_pbxId", ""];
private _ext       = mySipPhone getVariable ["BBUS_PHONES_pbxExt", ""];
private _mac       = mySipPhone getVariable ["BBUS_PHONES_uid", ""];
private _sipStatus = mySipPhone getVariable ["BBUS_PHONES_sipStatus", "NONE"];
private _tapped    = myTarget getVariable ["BBUS_PHONES_tapped", false];
private _hasMsg    = mySipPhone getVariable ["BBUS_PHONES_hasUnreadMsg", false];
private _fmFreq    = myFmTx getVariable ["BBUS_PHONES_fmFreq", "98.50"];
private _fmOn      = myFmTx getVariable ["BBUS_PHONES_fmOn", false];
```

### 4. Making, Answering & Ending Calls / SMS
```sqf
// Server-side call routing: ["ACTION", _cat, _fromId, _netId, _extra]
// _cat: "cell" | "sat" | "pbx" | "ip"
["DIAL", "cell", "12345", "5G-Netpek", "02-54321"] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["ANSWER", "cell", "54321", "5G-Netpek", player] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["HANGUP", "cell", "12345", "5G-Netpek", ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];

// Intercell & DID SMS (Cell -> PBX DID routes to ext 's' when Allow Cell Calls is ON)
["MSG", "cell", "12345", "5G-Netpek", ["02-54321", "Meet at LZ"]] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];

// Anonymous SMS from mission scripts (server-side, no sender phone required)
private _db = BBUS_PHONES_cellDatabases getOrDefault ["5G-Netpek", createHashMap];
private _to = _db getOrDefault ["123", []];
if !(_to isEqualTo []) then {
    ["STORE_MSG", _to # 0, "UNKNOWN", "Meet at the pier at 0200.", "SMS", "IN"] call BBUS_PHONES_fnc_dbPhones;
    if (!isNull (_to # 1)) then {
        ["MSG_RX", _to # 1, "UNKNOWN", format ["%1|%2", _to # 0, "Meet at the pier at 0200."], 0, "SMS"] remoteExecCall ["BBUS_PHONES_fnc_clientAudio", if (isPlayer (_to # 1)) then {_to # 1} else {0}];
    };
};

// PBX transfers, conference, hold, switch & reboot
["BLIND_XFER", "pbx", "101", "PBX-HQ", "102"] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["ATTENDED_XFER", "pbx", "101", "PBX-HQ", "102"] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["COMPLETE_XFER", "pbx", "101", "PBX-HQ", ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["HOLD", "pbx", "101", "PBX-HQ", true] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["SWITCH_CALL", "pbx", "101", "PBX-HQ", _callId] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["CONFERENCE", "pbx", "101", "PBX-HQ", "103"] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["END_CALL_ID", "pbx", "101", "PBX-HQ", _callId] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["REBOOT_PHONE", "pbx", "101", "PBX-HQ", ""] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];

// Unregistered IP (MAC-to-MAC / MAC-to-PBX ext 's')
["DIAL", "ip", _myMac, "", [_targetMac, player]] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];
["MSG", "ip", _myMac, "", [_targetMac, "Check channel"]] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];

// Set ringtone on server ("bbus_phone_pbx_ringtone" | "bbus_phone_cell_turnMeOn" | "bbus_phone_altRingtone")
["SET_RINGTONE", _magId, "bbus_phone_altRingtone"] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
```

### 5. Getting Active Calls, CDR & Databases
```sqf
// HashMap: callId -> [fromId, toId, freq, quality, state, cat, netId, route, createdAt, toCat, toNetId, calleeDisplay]
private _activeCalls = missionNamespace getVariable ["BBUS_PHONES_activeCalls", createHashMap];

// CDR Array: [missionTime, from, to, cat, route, callId, state ("ACCEPTED" | "DECLINED" | "UNANSWERED")]
private _cdr = missionNamespace getVariable ["BBUS_PHONES_cdrLog", []];
// Accessible in-game via ACE "View CDR" on Cell Centres, Sat Relays, and PBXs (+ 15m scroll on Sat Relays)

// Server-side databases
BBUS_PHONES_cellDatabases // HashMap: netId -> HashMap(number -> entry)
BBUS_PHONES_pbxDatabases  // HashMap: pbxId -> HashMap(ext -> entry)
BBUS_PHONES_satRegistry   // HashMap: satId -> entry
BBUS_PHONES_phoneMeta     // HashMap: magId -> [netId, lastNumber, dnd, vibrate, contactsHM, messagesArr, satId]
BBUS_PHONES_ringtoneMap   // HashMap: magId -> soundClass
BBUS_PHONES_ipRegistry // HashMap: mac -> entry (unregistered T2+ SIP desk phones)
BBUS_PHONES_recentSmsLog  // Array of recent intercepted SMS (last 20)
```

---

## Classnames

### Magazines / Inventory Items
- `bbus_phones_cell_t1` — Nokii (Cell T1, LQ voice)
- `bbus_phones_cell_t2` — Vofon (Cell T2, LQ voice + SMS)
- `bbus_phones_cell_t3` — SkyCell (Cell T3, HD encrypted + SMS)
- `bbus_phones_cell_t4` — Tekniko (Cell T4, HD encrypted + SMS/SMTP)
- `bbus_phones_sat_t1` — Satellite Phone T1
- `bbus_phones_sat_t2` — Satellite Phone T2
- `bbus_phones_sat_t3` — Satellite Phone T3
- `bbus_phones_sat_t4` — Constellation-9 (Satellite Phone T4)
- `bbus_phones_sat_packable` — Packable CoSat-P Satellite Phone
- `bbus_phones_ew_tap` — Wiretap Bug
- `bbus_phones_ew_tap_receiver` — Tap Receiver

### Vehicles / World Objects
**Cellular**
- `bbus_phones_cell_datacentre` (`RuggedTerminal_01_F`) — Cell Centre
- `bbus_phones_cell_tower` (`Land_Communication_F`) — Cell Tower
- `bbus_phones_payphone` (`Land_PhoneBooth_01_F`) — Payphone

**Satellite**
- `bbus_phones_sat_deployed` (`Land_SatellitePhone_F`) — Deployed CoSat-P
- `bbus_phones_sat_relay` (`Land_Radar_Small_F`) — Satellite Relay

**PBX, Modems & Networking**
- `bbus_phones_pbx_unit` (`Land_PortableServer_01_olive_F`) — Unified PBX Server
- `bbus_phones_phone_analogue` (`Land_IPPhone_01_olive_F`) — Analogue Desk Phone
- `bbus_phones_phone_sip_t2` (`Land_IPPhone_01_olive_F`) — Desk SIP Phone T2 (Wired)
- `bbus_phones_phone_sip_t3` (`Land_IPPhone_01_sand_F`) — Desk SIP Phone T3
- `bbus_phones_phone_sip_t4` (`Land_IPPhone_01_black_F`) — Desk SIP Phone T4
- `bbus_phones_landline_phone` (`Land_IPPhone_01_black_F`) — Point-to-Point Landline Phone
- `bbus_phones_modem_5g` (`Land_Router_01_olive_F`) — TeleXi 5G Modem
- `bbus_phones_modem_vdsl` (`Land_PCSet_01_case_F`) — PyrgoCom VDSL Modem
- `bbus_phones_vdsl_provider` (`Land_dp_transformer_F`) — VDSL Provider
- `bbus_phones_router` (`Land_Computer_01_black_F`) — Master/Slave Network Router

**Electronic Warfare**
- `bbus_phones_jammer_cell` (`Land_PowerGenerator_F`) — Cell Jammer
- `bbus_phones_jammer_sat` — Satellite Jammer
- `bbus_phones_jammer_wifi` — Wi-Fi Jammer
- `bbus_phones_listener_cell` (`Land_Laptop_03_black_F`) — Cell Listener
- `bbus_phones_listener_sat` — Satellite Listener
- `bbus_phones_listener_rf` — RF/TFAR Listener

**FM/AM Radio**
- `bbus_phones_fm_transmitter` (`Land_PortableLongRangeRadio_F`) — FM/AM Transmitter
- `bbus_phones_fm_receiver` (`Land_FMradio_F`) — FM/AM Receiver

**Eden / Zeus Modules**
- `bbus_phones_module_zeus_edit` — Zeus Config Module
- `bbus_phones_module_landline_link` — Link Wired Landline Phones

---