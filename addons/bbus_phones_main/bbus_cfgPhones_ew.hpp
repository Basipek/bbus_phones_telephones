// Category: _ew (Jammers, Physical Taps, Tap Receiver & Async SIGINT Listeners)
#ifdef BBUS_PHONES_INCLUDE_MAGAZINES
class bbus_phones_ew_tap : bbus_phones_phone_mag_base {
    scope = 2; count = 1;
    displayName = "Physical Line/Relay Tap Bug";
    descriptionShort = "Install on Cell Towers, Sat Relays, Modems, or PBX units to intercept unencrypted comms.";
    model = "\a3\structures_f\items\electronics\handycam_f.p3d"; mass = 2; bbus_phones_ewType = "TAP";
    picture = "\bbus_phones_main\images\wiretap.paa";
};

class bbus_phones_ew_tap_receiver : bbus_phones_phone_mag_base {
    scope = 2; count = 1;
    displayName = "Tap Receiver";
    descriptionShort = "Scan & listen to active unencrypted calls on tapped devices within 50m.";
    model = "\a3\structures_f\items\electronics\handycam_f.p3d"; mass = 4; bbus_phones_ewType = "TAP_RX";
    picture = "\bbus_phones_main\images\wiretap_receiver.paa";
};
#endif

#ifdef BBUS_PHONES_INCLUDE_VEHICLES
class Land_PowerGenerator_F;
class bbus_phones_jammer_cell : Land_PowerGenerator_F {
    scope = 2; displayName = "[BBUS EW] Cellular Jammer (T1, Max 500m)";
    editorCategory = "bbus_phones_cat_phones"; editorSubcategory = "bbus_phones_subcat_ew";
    bbus_phones_jamBand = "cell"; bbus_phones_jamTier = 1; bbus_phones_jamRadius = 500; bbus_phones_jamMaxTier1 = 500; bbus_phones_jamMaxTier2 = 1500;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.9, 0.4}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_powerOn {
            displayName = "Power ON";
            tooltip = "Initial jammer power state (OFF by default).";
            property = "BBUS_PHONES_powerOn"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_powerOn', _value, true];";
            defaultValue = "false"; typeName = "BOOL";
        };
        class BBUS_PHONES_jamTier {
            displayName = "Jammer Tier (1 or 2)";
            tooltip = "Tier 1 max 500m, Tier 2 max 1500m.";
            property = "BBUS_PHONES_jamTier"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_jamTier', ((parseNumber _value) max 1) min 2, true];";
            defaultValue = """1"""; typeName = "STRING";
        };
        class BBUS_PHONES_jamRadius {
            displayName = "Jammer Range (m)";
            tooltip = "Clamped to 500m (T1) or 1500m (T2) on init.";
            property = "BBUS_PHONES_jamRadius"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_jamRadius', (parseNumber _value) max 10, true];";
            defaultValue = """500"""; typeName = "STRING";
        };
    };
};
class bbus_phones_jammer_sat : bbus_phones_jammer_cell {
    displayName = "[BBUS EW] Satellite Jammer (T1, Max 500m)";
    bbus_phones_jamBand = "sat"; bbus_phones_jamTier = 1; bbus_phones_jamRadius = 500;
};
class bbus_phones_jammer_wifi : bbus_phones_jammer_cell {
    displayName = "[BBUS EW] Wi-Fi / 5G Jammer (T1, Max 500m)";
    bbus_phones_jamBand = "wifi"; bbus_phones_jamTier = 1; bbus_phones_jamRadius = 350;
};

class Land_Laptop_03_black_F;
class bbus_phones_listener_cell : Land_Laptop_03_black_F {
    scope = 2; displayName = "[BBUS EW] Cell SIGINT Listener";
    editorCategory = "bbus_phones_cat_phones"; editorSubcategory = "bbus_phones_subcat_ew";
    bbus_phones_listenBand = "cell"; bbus_phones_listenRange = 3500; bbus_phones_scanDuration = 20;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.75, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
};
class bbus_phones_listener_sat : bbus_phones_listener_cell {
    displayName = "[BBUS EW] Satellite SIGINT Listener";
    bbus_phones_listenBand = "sat"; bbus_phones_listenRange = 5000; bbus_phones_scanDuration = 25;
};
class bbus_phones_listener_rf : bbus_phones_listener_cell {
    displayName = "[BBUS EW] RF / TFAR Signal Listener";
    bbus_phones_listenBand = "rf"; bbus_phones_listenRange = 3500; bbus_phones_scanDuration = 15;
};
#endif
