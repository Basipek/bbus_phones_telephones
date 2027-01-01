# BBUS Phones and Telephones

An Arma 3 telecommunications & electronic warfare mod built on **CBA_A3**, **ACE 3**, and **TFAR**. Features tiered cell phones, satellite phones, PBX desk phones (analogue & SIP); payphones, one-way routers, simplified Internet and Cellular infrastructure, Intercell calls, jammers and listeners for each domain, and wiretaps.

Also sorry for using AI for code .(

---

## Credits

- **`bbus_phone_cell_turnMeOn.ogg`**: *Turn Me On* [LG Lotus ringtone]
- **`bbus_phone_pbx_ringtone.ogg`**: *GTA 3 Pager*
- **`bbus_phone_altRingtone.ogg`**: *Saints Row The Third Ringtone*
- **WW2 Phones Mod**: Inspiration & reference - https://steamcommunity.com/sharedfiles/filedetails/?id=2423977008

---

## Dependencies

- CBA_A3
- ACE 3
- Task Force Arrowhead Radio (TFAR Beta)

---

## Key Features

- **Magazines as Items**: Using ammo count to track item ID for cell phones allows following calls and settings across inventories.
- **Uses TFAR**: Creates mock radios each time you connect to a call, and puts a radio on the ground if you turn on speakerphone.
- **Satellite Phones**: Satellite phone items and objects use **Sat Relays** to reach a target ID, and can change own target ID freely.
- **Cellular Infrastructure**: Cellphones, Modems and Payphones register to a **Cell Centre** to acquire a number and/or internet access. **Cell Towers** must connect devices to the centre. A centre can have its network ID changed to isolate systems.
- **Simple Private Branch Exchange**: Simple PBX desk phones with **Transfer**, **Register**, **Direct IP Calling** and **DID**. The desk phones connect to modems, routers or directly to PBX servers in order to register to an extension. PBX Servers can connect to **5G Modem**s to receive a DID number for Cell devices to reach, for now it just rings PBX extension 's'.
- **Tiered Items**: Phones and Jammers are written in tiers with increasing quality. While Jammers get increased max-range, phones get encryption, longer SMS and better UI.

--
- **Electronic Warfare**: Each domain has its own **Listener** and **Jammer**, allowing you to triangulate, tap or jam communications. As well as wiretap and tap listener objects that allow close-range espionage on specific network objects or phones directly.

--
- **Zeus Modules**: Many helpful Zeus modules to curate the mission and control telecommunication devices.
- **Eden Attributes**: Most if not all configurations - such as **On/Off**, **Network ID**, **Cell Range**, **PBX ID** - can be set in the Eden editor using object attributes to allow mission-makers a lot more freedom.
- **ACE Actions**: Apart from a few exceptions, all objects and items use the ACE Interaction system to configure, use and hack systems.
- **CBA Settings**: Things like cell tower coverage and call health check intervals can be configured in Addon Settings.

<img width="276" height="347" alt="image" src="https://github.com/user-attachments/assets/a1848a96-4880-4805-8ce4-297a472a8257" />
<img width="336" height="1017" alt="image" src="https://github.com/user-attachments/assets/cf1718f4-c2cb-4946-a407-547c3987831b" />
<img width="1197" height="760" alt="image" src="https://github.com/user-attachments/assets/0d268bf7-03fb-4e1f-b79f-e09d12ebca81" />
<img width="1576" height="907" alt="image" src="https://github.com/user-attachments/assets/d1ff249c-7cb5-4926-a685-0ca6d30bfef1" />

---

## Quick n Dirty Tutorial
### 1. Satellite (Easy)

**Sat Phones**: These phones send CALLs and MSGs with just a Target ID to guide them. Can have custom ID.
**Sat Relay**: This thing *relays* **Sat Phone** signals so that the intended recipient can hear it. Has a max range setting but doesn't need one.

1. Put a **Sat Relay** down, set its max range (0 for infinite).
2. Get a **Sat Phone**. You may choose your ID.
3. Choose the **Relay** you want to use.
4. Set a target ID.
5. That relay will now relay your CALL or PING to every Sat phone in its range (silently) and the correct one will ring.

### 2. Cellular (Easy)

**Cell Data Centre**: Acts as the registry for *Cellular* phone numbers. Logs calls, shows connections and does not work without a **Cell Tower**.
**Cell Towers**: They connect *Cellular* devices by providing coverage for a specific Network ID.
**Cellphones**: Phones that use a *Cellular* network to acquire a number, make calls and send messages.

1. Put a **Cell Centre** down. Set its Network ID. (You may choose its prefix but in-network calls don't need it)
2. Put a **Cell Tower** down near the **Cell Centre**. Don't forget to give it the same Network ID, towers *do not* relay *all* networks.
3. Get a **Cellphone**. Go into CONFIG to set Network ID. It should assign you a number. Now you can make calls to other Cellphones in the same network.

#### *Advanced*
**Global Prefix**: This is a prefix set for or given randomly to **Cell Centre**s to allow **Intercell** or **DID** calls.
If your target is in another network, you can dial them with
<prefix>-<number> *e.g. 00-911*
You do not need to connect the two networks with towers, it's assumed that they're connected via bureaucratic means. And for now there is no **Intercell** fee.

### 3. PBX (Medium)
The problem with this one is that there are a lot of alternative solutions!

**PBX Server**: This is a device that hosts multiple SIP (Session Initiation Protocol, but we can also just call it PBX for simplicity) phones at unique and custom addresses. It can connect to the internet for both incoming registrations and outgoing calls, or to the *Cellular Network* for a **DID Number**.
**PBX Phone**: These phones use Internet Protocol to communicate and, unlike **Cellphones** that rely on the **Cell Centre and Towers** to route calls, can make direct calls to other PBX devices. However, they can also REGISTER to a **PBX Server** to get a custom address.

(Fastest)
1. Put down a **PBX Server** and set its PBX ID. (This is what phones use to find the server within the network)
2. Put down a **PBX Phone** and set its Network Target to be the server you just placed. Now there is a Local Area Network (LAN) without internet.
3. Set the phone's PBX ID to REGISTER to the server, and choose a custom ID for each phone.

Now you can place calls and send messages between desks!

**Master/Slave Router**: These routers act as Network extenders for Modems or PBXs. They work one-way only. If the mastermost (head) router has no target, it acts as the LAN root/propagator for everything chained under it.

(Extended)
1. Put down a **PBX Server**.
2. Put down a **Router** and set its TARGET to be the PBX.
3. Put down a **PBX Phone** and set its Network Target to be the router.
Now your phone is directly connected to the server. You can chain routers, but the tail end will always point at the target of the head router.

**VDSL Modem**: Connects devices to the internet via a **VDSL Provider** via infinite-length cable.
**5G Modem**: Connects devices to the internet via a **Cell Centre**, specified with a Network ID, and allows PBXs to acquire a **DID Number**. Needs tower coverage.
Modems, routers and the **PBX Server** create a **LAN (Local Area Network)** that allow devices to contact each other, even without *Internet* access.

**VDSL Provider**: Just a big box that can be turned on and off. Or destroyed. Nothing special to this guy.

(Over Internet)
1. Put down a **PBX Server**.
2. Put down a **Modem of any kind** and set the **PBX Server's** Network Target to be the modem.
3. Connect the modem to the internet.
Now any PBX Phone also connected to the internet can REGISTER to this **PBX Server**, using its **PBX ID**.
4. Put down a **PBX Phone** far away.
5. Put down a **Modem of any kind**.
6. Connect the modem to the internet and set the **PBX Phone's** Network Target to be the modem.

Now this phone can REGISTER to any **PBX Server** connected to the internet, using their **PBX ID**.

**MAC to MAC Calling**: In LAN or via Internet, allows calling specific PBX devices without having to register anywhere. **Cellphones** can also call **MAC** addresses as long as the target is connected to the internet.
MAC-<address>
*e.g. MAC-U019*

**DID**: a **PBX Server** with a **5G Modem** connecting it to a **Cell Centre** acquires a **DID Number** that can be called by **Cellphones**. The call is directed to any phone registered to the server with address `s`, and any phone registered to the server can make *Cellular* calls using **Global Prefixes**.

### Other

**Repairing damaged phones**: World phones flagged `BBUS_PHONES_damaged` can be repaired via ACE Interaction if the player carries a `ToolKit` (`10s` untrained, `5s` engineer, `2s` advanced engineer).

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

["CHANGE_CELL_NUM", _netId, _oldNum, _newNum, _caller or objNull] call BBUS_PHONES_fnc_dbPhones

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

//Listener refresh battery status
[_listener] call BBUS_PHONES_fnc_updateListenerBattery

// Register or unregister a phone programmatically on server
["REGISTER_PBX", "PBX-HQ", "101", mySipPhone, objNull, 2] call BBUS_PHONES_fnc_dbPhones;
["UNREGISTER_PBX", "PBX-HQ", "101", mySipPhone] call BBUS_PHONES_fnc_dbPhones;
["REGISTER_SAT", "SAT-ALPHA", mySatObj, format ["satobj_%1", netId mySatObj], 3, mySatObj] call BBUS_PHONES_fnc_dbPhones;
["REGISTER_PAYPHONE", format ["payobj_%1", netId myPayphone], myPayphone, "5G-Netpek", myPayphone, "77700"] call BBUS_PHONES_fnc_dbPhones;

// Link a PBX to a 5G modem for DID Cell calls & SMS (extension 's')
["SET_PBX_CELL_MODEM", myPbx, my5gModem, true] call BBUS_PHONES_fnc_dbPhones;

["GET_LAN_ROOT", mySipPhone] call BBUS_PHONES_fnc_routerNet;
["SAME_LAN", phoneA, phoneB] call BBUS_PHONES_fnc_routerNet;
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

Listeners:
BBUS_PHONES_battery     : Current battery level in seconds
BBUS_PHONES_capturedSms : Captured sms array, max 20
BBUS_PHONES_callLog     : Last 30 ended calls with bearing + duration
BBUS_PHONES_scanResults : Last snapshot
BBUS_PHONES_batteryTs   : Last battery update timestamp

Phone Objects (Deployed Sat, PBX, Payphone...):
      BBUS_PHONES_locked     : bool - Read-only lock; hides ACE Reconfigure for non-Zeus players (Zeus can still edit/unlock).
      BBUS_PHONES_damaged    : bool - set on Hit > 0.001 or Killed; makes phone inoperable and shows OFFLINE / DAMAGED
[PBX] BBUS_PHONES_autoAnswer : bool - PBX phones auto-answer incoming calls in 3s on speaker
	  BBUS_PHONES_ringtone   : string - classname of sound to play as ringtone, from CfgSounds.
[PBX Server] BBUS_PHONES_edenDid   \
[PBX] BBUS_PHONES_edenExt           : The number given to device in Eden, preserved when reconnecting or reregistering.
[Payphone] BBUS_PHONES_edenNum     /

//_magId or phone object | get different kinds of information from a phone
[42, "inCall"] call BBUS_PHONES_fnc_getPhoneState
[42, "ringing"] call BBUS_PHONES_fnc_getPhoneState
([42, "lastSms"] call BBUS_PHONES_fnc_getPhoneState) == "SecretPassword"
[myDeskPhone, "damaged"] call BBUS_PHONES_fnc_getPhoneState
// Or omit the 2nd arg to get a HashMap of all fields:
private _st = [42] call BBUS_PHONES_fnc_getPhoneState;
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

//Cell-to-MAC
// Direct IP calls use the "MAC-" prefix. Cell phones can dial MAC-<id> one-way
// (target desk phone must still have Internet; MAC cannot dial Cell back).
["DIAL", "cell", "12345", "5G-Netpek", "MAC-A1B2C3"] remoteExecCall ["BBUS_PHONES_fnc_callRouter", 2];

// Set ringtone on server ("bbus_phone_pbx_ringtone" | "bbus_phone_cell_turnMeOn" | "bbus_phone_altRingtone")
["SET_RINGTONE", _magId, "bbus_phone_altRingtone"] remoteExecCall ["BBUS_PHONES_fnc_dbPhones", 2];
```

### 5. Getting Active Calls, CDR & Databases
```sqf
// HashMap: callId -> [fromId, toId, freq, quality, state, cat, netId, route, createdAt, toCat, toNetId, calleeDisplay]
private _activeCalls = missionNamespace getVariable ["BBUS_PHONES_activeCalls", createHashMap];

// CDR Array: [missionTime, from, to, cat, route, callId,  state ("ACCEPTED" | "DECLINED" | "UNANSWERED"), answeredAt, durationSec]
private _cdr = missionNamespace getVariable ["BBUS_PHONES_cdrLog", []];
// Accessible in-game via ACE "View CDR" on Cell Centres, Sat Relays, and PBXs (+ 15m scroll on Sat Relays)

// Server-side databases
BBUS_PHONES_cellDatabases // HashMap: netId -> HashMap(number -> entry)
BBUS_PHONES_pbxDatabases  // HashMap: pbxId -> HashMap(ext -> entry)
BBUS_PHONES_satRegistry   // HashMap: satId -> entry
BBUS_PHONES_phoneMeta     // HashMap: magId -> [netId, lastNumber, dnd, vibrate, contactsHM, messagesArr, satId]
BBUS_PHONES_ringtoneMap   // HashMap: magId -> soundClass
BBUS_PHONES_ipRegistry // HashMap: mac -> entry (unregistered T2+ SIP desk phones)
```

### 6. Initialising Item Phones
```sqf
//Crate/holder Init. spawn a pre-configured cell phone with _magId = 42
if (isServer) then {
    [this, "bbus_phones_cell_t2", 42, [
        ["netId", "5G-Netpek"],
        ["number", "55501"],
        ["ringtone", "bbus_phone_altRingtone"],
        ["dnd", false],
        ["vibrate", false],
        ["messages", [["UNKNOWN", "SecretPassword", "SMS", "IN"]]],
        ["contacts", [["HQ", "100"]]]
    ]] call BBUS_PHONES_fnc_initPhoneItem;
};

//Crate/holder Init. spawn a SAT phone with _magId = 55
if (isServer) then {
    [this, "bbus_phones_sat_t3", 55, [
        ["satId", "SAT-HQ"]
    ]] call BBUS_PHONES_fnc_initPhoneItem;
};

//Pass 0 or "" for _magId if you want it to auto-assign the next free ID and return it as a string

//reconfigure an existing _magId
[objNull, "", 42, [
    ["number", "77777"],
    ["ringtone", "MyCustomSound"]
]] call BBUS_PHONES_fnc_initPhoneItem;
```

### 7. CBA Event Handlers

```sqf
// Listen on any machine via CBA_fnc_addEventHandler
["BBUS_PHONES_CallStarted",        { params ["_callId", "_from", "_to", "_fromCat", "_toCat", "_route"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_CallAnswered",       { params ["_callId", "_from", "_to", "_fromCat", "_toCat"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_CallEnded",          { params ["_callId", "_from", "_to", "_fromCat", "_toCat", "_reason"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_MsgSent",            { params ["_from", "_to", "_text", "_type", "_cat"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_DeviceReconfigured", { params ["_obj", "_action", "_value"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_PowerChanged",       { params ["_obj", "_isOn"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_DeviceDamaged",      { params ["_obj"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_DeviceRepaired",     { params ["_obj", "_repairer"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_DeviceConnected",    { params ["_obj", "_type", "_netOrPbxId", "_extOrNum"]; }] call CBA_fnc_addEventHandler;
["BBUS_PHONES_DeviceDisconnected", { params ["_obj", "_type", "_netOrPbxId", "_extOrNum"]; }] call CBA_fnc_addEventHandler;
```

---

## Classnames

### Magazines / Inventory Items
- `bbus_phones_cell_t1` - Nokii (Cell T1, LQ voice)
- `bbus_phones_cell_t2` - Vofon (Cell T2, LQ voice + SMS)
- `bbus_phones_cell_t3` - SkyCell (Cell T3, HD encrypted + SMS)
- `bbus_phones_cell_t4` - Tekniko (Cell T4, HD encrypted + SMS/SMTP)
- `bbus_phones_sat_t1` - Satellite Phone T1
- `bbus_phones_sat_t2` - Satellite Phone T2
- `bbus_phones_sat_t3` - Satellite Phone T3
- `bbus_phones_sat_t4` - Constellation-9 (Satellite Phone T4)
- `bbus_phones_sat_packable` - Packable CoSat-P Satellite Phone
- `bbus_phones_ew_tap` - Wiretap Bug
- `bbus_phones_ew_tap_receiver` - Tap Receiver
- `bbus_phones_voip_t2` - ChadNet T2 VoIP (Wi-Fi PBX handset, 50m range, LQ voice + SMS)
- `bbus_phones_voip_t4` - Denwa T4 VoIP (Wi-Fi PBX handset, 50m range, HD encrypted + SMS/SMTP)

### Vehicles / World Objects
**Cellular**
- `bbus_phones_cell_datacentre` (`RuggedTerminal_01_F`) - Cell Centre
- `bbus_phones_cell_tower` (`Land_Communication_F`) - Cell Tower
- `bbus_phones_payphone` (`Land_PhoneBooth_01_F`) - Payphone

**Satellite**
- `bbus_phones_sat_deployed` (`Land_SatellitePhone_F`) - Deployed CoSat-P
- `bbus_phones_sat_relay` (`Land_Radar_Small_F`) - Satellite Relay

**PBX, Modems & Networking**
- `bbus_phones_pbx_unit` (`Land_PortableServer_01_olive_F`) - Unified PBX Server
- `bbus_phones_phone_analogue` (`Land_IPPhone_01_olive_F`) - Analogue Desk Phone
- `bbus_phones_phone_sip_t2` (`Land_IPPhone_01_olive_F`) - Desk SIP Phone T2 (Wired)
- `bbus_phones_phone_sip_t3` (`Land_IPPhone_01_sand_F`) - Desk SIP Phone T3
- `bbus_phones_phone_sip_t4` (`Land_IPPhone_01_black_F`) - Desk SIP Phone T4
- `bbus_phones_landline_phone` (`Land_IPPhone_01_black_F`) - Point-to-Point Landline Phone
- `bbus_phones_modem_5g` (`Land_Router_01_olive_F`) - TeleXi 5G Modem
- `bbus_phones_modem_vdsl` (`Land_PCSet_01_case_F`) - PyrgoCom VDSL Modem
- `bbus_phones_vdsl_provider` (`Land_dp_transformer_F`) - VDSL Provider
- `bbus_phones_router` (`Land_Computer_01_black_F`) - Master/Slave Network Router

**Electronic Warfare**
- `bbus_phones_jammer_cell` (`Land_PowerGenerator_F`) - Cell Jammer
- `bbus_phones_jammer_sat` - Satellite Jammer
- `bbus_phones_jammer_wifi` - Wi-Fi Jammer
- `bbus_phones_listener_cell` (`Land_Laptop_03_black_F`) - Cell Listener
- `bbus_phones_listener_sat` - Satellite Listener
- `bbus_phones_listener_rf` - RF/TFAR Listener

**FM/AM Radio**
- `bbus_phones_fm_transmitter` (`Land_PortableLongRangeRadio_F`) - FM/AM Transmitter
- `bbus_phones_fm_receiver` (`Land_FMradio_F`) - FM/AM Receiver

**Eden / Zeus Modules**
- `bbus_phones_module_zeus_edit` - Zeus Config Module
- `bbus_phones_module_landline_link` - Link Wired Landline Phones
- `bbus_phones_module_repair` - Repair Phone Device
- `bbus_phones_module_send_sms` - Send SMS (Zeus, bypasses network)
- `bbus_phones_module_place_call` - Place a Call (Zeus)
- `bbus_phones_module_answer_call` - Answer Call
- `bbus_phones_module_answer_speaker` - Answer Call (Speaker)
- `bbus_phones_module_turn_into_phone` - Turn Object Into Phone (`Phone Actions` ACE menu)
- `bbus_phones_module_open_panel` - Open Phone Panel
- `bbus_phones_module_show_items` - Show Item Phones (list & edit unit/container phones)
- `bbus_phones_module_clear_listener` - Clear Listener Cache
- `bbus_phones_module_recharge_listener` - Recharge Listener (100%)
- `bbus_phones_module_inject_listener` - Inject Listener Record (SMS or Call)

---
