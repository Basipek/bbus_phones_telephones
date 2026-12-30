// Category: _cell
#ifdef BBUS_PHONES_INCLUDE_MAGAZINES
class bbus_phones_phone_mag_base : CA_Magazine {
    scope = 0;
    author = "BBUS";
    count = 999; // 999 = unregistered fresh item; 1..998 = persistent item ID mapped to BBUS_PHONES_phoneMeta
    mass = 3;
    picture = "\bbus_phones_main\images\cell_t1.paa";
    model = "\a3\structures_f\items\electronics\mobilephone_old_f.p3d";
};

class bbus_phones_cell_t1 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "Nokii (Cell T1)"; descriptionShort = "LQ-V only. Classic rugged burner handset.";
    bbus_phones_category = "cell"; bbus_phones_brand = "Nokii"; bbus_phones_tier = 1; bbus_phones_voiceQuality = "LQ"; bbus_phones_hasSMS = 0; bbus_phones_hasSMTP = 0; bbus_phones_msgCharLimit = 0; bbus_phones_encrypted = 0;
};
class bbus_phones_cell_t2 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "Vofon (Cell T2)"; descriptionShort = "LQ-V + SMS (140 chars). Unencrypted.";
    bbus_phones_category = "cell"; bbus_phones_brand = "Vofon"; bbus_phones_tier = 2; bbus_phones_voiceQuality = "LQ"; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 0; bbus_phones_msgCharLimit = 140; bbus_phones_encrypted = 0;
};
class bbus_phones_cell_t3 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "SkyCell (Cell T3)"; descriptionShort = "HD-V + SMS (160 chars). End-to-end encrypted.";
    model = "\a3\structures_f\items\electronics\mobilephone_smart_f.p3d";
    bbus_phones_category = "cell"; bbus_phones_brand = "SkyCell"; bbus_phones_tier = 3; bbus_phones_voiceQuality = "HD"; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 0; bbus_phones_msgCharLimit = 160; bbus_phones_encrypted = 1;
};
class bbus_phones_cell_t4 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "Tekniko (Cell T4)"; descriptionShort = "HD-V + SMTP (1000 chars). End-to-end encrypted.";
    model = "\a3\structures_f\items\electronics\mobilephone_smart_f.p3d";
    bbus_phones_category = "cell"; bbus_phones_brand = "Tekniko"; bbus_phones_tier = 4; bbus_phones_voiceQuality = "HD"; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 1; bbus_phones_msgCharLimit = 1000; bbus_phones_encrypted = 1;
};
class bbus_phones_voip_t2 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "ChadNet T2 VoIP"; descriptionShort = "Wi-Fi VoIP PBX handset (50m). LQ-V + SMS (140 chars).";
    picture = "\bbus_phones_main\images\cell_t2.paa";
    bbus_phones_category = "pbx"; bbus_phones_brand = "ChadNet"; bbus_phones_tier = 2; bbus_phones_voiceQuality = "LQ"; bbus_phones_wifiCapable = 1; bbus_phones_wifiRange = 50; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 0; bbus_phones_msgCharLimit = 140; bbus_phones_encrypted = 0;
};
class bbus_phones_voip_t4 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "Denwa T4 VoIP"; descriptionShort = "Wi-Fi VoIP PBX handset (50m). HD-V + SMTP (1000 chars). Encrypted.";
    model = "\a3\structures_f\items\electronics\mobilephone_smart_f.p3d";
    picture = "\bbus_phones_main\images\cell_t3.paa";
    bbus_phones_category = "pbx"; bbus_phones_brand = "Denwa"; bbus_phones_tier = 4; bbus_phones_voiceQuality = "HD"; bbus_phones_wifiCapable = 1; bbus_phones_wifiRange = 50; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 1; bbus_phones_msgCharLimit = 1000; bbus_phones_encrypted = 1;
};
#endif

#ifdef BBUS_PHONES_INCLUDE_VEHICLES
class Land_Communication_F;
class bbus_phones_cell_tower : Land_Communication_F {
    scope = 2;
    displayName = "[BBUS] Cell Tower";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_cell";
    bbus_phones_range = 3500;
    bbus_phones_defaultNetId = "5G-Netpek";
    class Attributes {
        class BBUS_PHONES_netId {
            displayName = "Network ID";
            tooltip = "Cell network this tower belongs to.";
            property = "BBUS_PHONES_netId"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_netId', _value, true];";
            defaultValue = """5G-Netpek"""; typeName = "STRING";
        };
        class BBUS_PHONES_powerOn {
            displayName = "Power ON";
            tooltip = "Initial power state when mission starts.";
            property = "BBUS_PHONES_powerOn"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_powerOn', _value, true];";
            defaultValue = "true"; typeName = "BOOL";
        };
        class BBUS_PHONES_tapped {
            displayName = "Wiretapped?";
            tooltip = "Starts with a physical wiretap bug installed.";
            property = "BBUS_PHONES_tapped"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_tapped', _value, true];";
            defaultValue = "false"; typeName = "BOOL";
        };
        class BBUS_PHONES_markOnMap {
            displayName = "Mark on Map?";
            tooltip = "Places a civilian map marker at this object on mission init.";
            property = "BBUS_PHONES_markOnMap"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_markOnMap', _value, true];";
            defaultValue = "true"; typeName = "BOOL";
        };
    };
};

class RuggedTerminal_01_F;
class bbus_phones_cell_datacentre : RuggedTerminal_01_F {
    scope = 2;
    displayName = "[BBUS] Cell Data Centre";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_cell";
    bbus_phones_defaultNetId = "5G-Netpek";
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.85, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_netId {
            displayName = "Network ID";
            tooltip = "Cell centre database network ID.";
            property = "BBUS_PHONES_netId"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_netId', _value, true];";
            defaultValue = """5G-Netpek"""; typeName = "STRING";
        };
        class BBUS_PHONES_powerOn {
            displayName = "Power ON";
            tooltip = "Initial power state when mission starts.";
            property = "BBUS_PHONES_powerOn"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_powerOn', _value, true];";
            defaultValue = "true"; typeName = "BOOL";
        };
        class BBUS_PHONES_tapped {
            displayName = "Wiretapped?";
            tooltip = "Starts with a physical wiretap bug installed.";
            property = "BBUS_PHONES_tapped"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_tapped', _value, true];";
            defaultValue = "false"; typeName = "BOOL";
        };
        class BBUS_PHONES_globalPrefix {
            displayName = "Global Prefix (Intercell)";
            tooltip = "2-digit prefix for Intercell dialing (<Prefix>-<Number>). Blank = random.";
            property = "BBUS_PHONES_globalPrefix"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_globalPrefix', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };
    };
};

class Land_PhoneBooth_01_F;
class bbus_phones_payphone : Land_PhoneBooth_01_F {
    scope = 2;
    displayName = "[BBUS] Street Payphone";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_cell";
    bbus_phones_category = "cell";
    bbus_phones_defaultNetId = "5G-Netpek";
    bbus_phones_isPayphone = 1;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 1.0, 0.3}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_payphoneNum {
            displayName = "Payphone ID (Numbers Only)";
            tooltip = "Digits only. Leave blank for auto-generated.";
            property = "BBUS_PHONES_payphoneNum"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_payphoneNum', (_value select [0,10]) splitString 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!@#$%^&*()-_=+[]{}|;:,.<>?/ ' joinString '', true];";
            defaultValue = """"""; typeName = "STRING";
        };
        class BBUS_PHONES_netId {
            displayName = "Cell Centre Network ID";
            tooltip = "Connects directly to this cell centre regardless of tower range.";
            property = "BBUS_PHONES_netId"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_netId', _value, true];";
            defaultValue = """5G-Netpek"""; typeName = "STRING";
        };
        class BBUS_PHONES_tapped {
            displayName = "Wiretapped?";
            tooltip = "Starts with a physical wiretap bug installed.";
            property = "BBUS_PHONES_tapped"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_tapped', _value, true];";
            defaultValue = "false"; typeName = "BOOL";
        };
        class BBUS_PHONES_markOnMap {
            displayName = "Mark on Map?";
            tooltip = "Places a civilian map marker at this object on mission init.";
            property = "BBUS_PHONES_markOnMap"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_markOnMap', _value, true];";
            defaultValue = "true"; typeName = "BOOL";
        };
        class BBUS_PHONES_ringtonePreset {
            displayName = "Ringtone";
            tooltip = "Select a built-in ringtone or CUSTOM (use Custom Sound Class below).";
            property = "BBUS_PHONES_ringtonePreset";
            control = "Combo";
            expression = "_this setVariable ['BBUS_PHONES_ringtonePreset', _value, true];";
            defaultValue = """bbus_phone_pbx_ringtone""";
            typeName = "STRING";
            class Values {
                class pbx    { name = "PBX (GTA 3 Pager)";         value = "bbus_phone_pbx_ringtone"; };
                class cell   { name = "CELL (Turn Me On)";         value = "bbus_phone_cell_turnMeOn"; };
                class alt    { name = "ALT (Saints Row 3)";        value = "bbus_phone_altRingtone"; };
                class custom { name = "CUSTOM (Sound Class)";      value = "CUSTOM"; };
            };
        };
        class BBUS_PHONES_ringtoneCustom {
            displayName = "Custom Ringtone Class";
            tooltip = "CfgSounds classname used when Ringtone is set to CUSTOM.";
            property = "BBUS_PHONES_ringtoneCustom";
            control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_ringtoneCustom', _value, true];";
            defaultValue = """""";
            typeName = "STRING";
        };
    };
};
#endif
