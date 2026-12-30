// Category: _sat (Satellite Magazine Items, Packable CoSat-P & Relays)
#ifdef BBUS_PHONES_INCLUDE_MAGAZINES
class bbus_phones_sat_t1 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "Sa-7 (Sat T1)"; descriptionShort = "LQ-V only.";
    model = "\a3\structures_f\items\electronics\satellitephone_f.p3d"; mass = 8; picture = "\bbus_phones_main\images\sat_t2.paa";
    bbus_phones_category = "sat"; bbus_phones_brand = "Sa-7"; bbus_phones_tier = 1; bbus_phones_voiceQuality = "LQ"; bbus_phones_hasSMS = 0; bbus_phones_hasSMTP = 0; bbus_phones_msgCharLimit = 0; bbus_phones_encrypted = 0;
};
class bbus_phones_sat_t2 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "AN/PSC-4 (Sat T2)"; descriptionShort = "LQ-V + SMS (140 chars).";
    model = "\a3\structures_f\items\electronics\satellitephone_f.p3d"; mass = 9; picture = "\bbus_phones_main\images\sat_t2.paa";
    bbus_phones_category = "sat"; bbus_phones_brand = "AN/PSC-4"; bbus_phones_tier = 2; bbus_phones_voiceQuality = "LQ"; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 0; bbus_phones_msgCharLimit = 140; bbus_phones_encrypted = 0;
};
class bbus_phones_sat_t3 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "CoSat (Sat T3)"; descriptionShort = "HD-V + SMS (160 chars). End-to-end encrypted.";
    model = "\a3\structures_f\items\electronics\satellitephone_f.p3d"; mass = 10; picture = "\bbus_phones_main\images\sat_t2.paa";
    bbus_phones_category = "sat"; bbus_phones_brand = "CoSat"; bbus_phones_tier = 3; bbus_phones_voiceQuality = "HD"; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 0; bbus_phones_msgCharLimit = 160; bbus_phones_encrypted = 1;
};
class bbus_phones_sat_t4 : bbus_phones_phone_mag_base {
    scope = 2; displayName = "Constillation-9 (Sat T4)"; descriptionShort = "HD-V + SMTP (1000 chars). End-to-end encrypted.";
    model = "\a3\structures_f\items\electronics\satellitephone_f.p3d"; mass = 5; picture = "\bbus_phones_main\images\sat_t2.paa";
    bbus_phones_category = "sat"; bbus_phones_brand = "Constillation-9"; bbus_phones_tier = 4; bbus_phones_voiceQuality = "HD"; bbus_phones_hasSMS = 1; bbus_phones_hasSMTP = 1; bbus_phones_msgCharLimit = 1000; bbus_phones_encrypted = 1;
};
class bbus_phones_sat_packable : bbus_phones_sat_t3 {
    displayName = "CoSat-P Packable (Sat T3)";
    descriptionShort = "Deployable satellite terminal (can be packed up).";
    bbus_phones_brand = "CoSat-P";
    mass = 20;
    bbus_phones_packable = 1;
    picture = "\bbus_phones_main\images\sat_t3p.paa";
};
#endif

#ifdef BBUS_PHONES_INCLUDE_VEHICLES
class Land_SatellitePhone_F;
class bbus_phones_sat_deployed : Land_SatellitePhone_F {
    scope = 2;
    displayName = "[BBUS] Deployed CoSat-P Terminal";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_sat";
    bbus_phones_category = "sat";
    bbus_phones_brand = "CoSat-P";
    bbus_phones_tier = 3;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.85, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_satId {
            displayName = "Deployed Satphone ID";
            tooltip = "Custom Sat ID (any text allowed).";
            property = "BBUS_PHONES_satId"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_satId', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };
        class BBUS_PHONES_tapped {
            displayName = "Wiretapped?";
            tooltip = "Starts with a physical wiretap bug installed.";
            property = "BBUS_PHONES_tapped"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_tapped', _value, true];";
            defaultValue = "false"; typeName = "BOOL";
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

class Land_Radar_Small_F;
class bbus_phones_sat_relay : Land_Radar_Small_F {
    scope = 2;
    displayName = "[BBUS] Satellite Relay";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_sat";
    bbus_phones_relayRange = 0;
    bbus_phones_defaultRelayId = "SAT-RELAY-1";
    class Attributes {
        class BBUS_PHONES_relayId {
            displayName = "Sat Relay ID";
            property = "BBUS_PHONES_relayId"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_relayId', _value, true];";
            defaultValue = """SAT-RELAY-1"""; typeName = "STRING";
        };
        class BBUS_PHONES_relayMaxRange {
            displayName = "Max Range (m, 0 = Unlimited)";
            property = "BBUS_PHONES_relayMaxRange"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_relayMaxRange', (parseNumber _value) max 0, true];";
            defaultValue = """0"""; typeName = "STRING";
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
    };
};
#endif
