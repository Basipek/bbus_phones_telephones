// Category: _pbx (Unified Analogue/SIP PBX & Wired Point-to-Point Landline)
#ifdef BBUS_PHONES_INCLUDE_VEHICLES
class Land_PortableServer_01_olive_F;
class bbus_phones_pbx_unit : Land_PortableServer_01_olive_F {
    scope = 2;
    displayName = "[BBUS] Unified PBX (Analogue + SIP)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_defaultNetId = "PBX-MAIN";
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.85, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_pbxId {
            displayName = "PBX ID";
            tooltip = "Identifier SIP/Analogue phones register to.";
            property = "BBUS_PHONES_pbxId"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_pbxId', _value, true];";
            defaultValue = """PBX-MAIN"""; typeName = "STRING";
        };
        class BBUS_PHONES_powerOn {
            displayName = "Power ON";
            tooltip = "Initial power state when mission starts.";
            property = "BBUS_PHONES_powerOn"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_powerOn', _value, true];";
            defaultValue = "true"; typeName = "BOOL";
        };
        class BBUS_PHONES_uid {
            displayName = "PBX UID (optional)";
            tooltip = "Leave blank to auto-generate on init. Allows being called directly over the Internet.";
            property = "BBUS_PHONES_uid"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_uid', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };
        class BBUS_PHONES_connectedModemVar {
            displayName = "Connected Modem/Router (Var Name)";
            tooltip = "Variable name of the Modem or Router to connect this PBX to.";
            property = "BBUS_PHONES_connectedModemVar"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_connectedModemVar', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };
        class BBUS_PHONES_allowCellCalls {
            displayName = "Allow Cell Calls to UID (5G)";
            tooltip = "When connected to a 5G modem, incoming cell calls ring extension 's'.";
            property = "BBUS_PHONES_allowCellCalls"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_allowCellCalls', _value, true];";
            defaultValue = "false"; typeName = "BOOL";
        };
        class BBUS_PHONES_pbxCellNum {
            displayName = "PBX Cell Number (optional)";
            tooltip = "Custom cell number (DID) assigned when Allow Cell Calls is enabled.";
            property = "BBUS_PHONES_pbxCellNum"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_pbxCellNum', _value, true];";
            defaultValue = """"""; typeName = "STRING";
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

class Land_IPPhone_01_olive_F;
class Land_IPPhone_01_sand_F;
class Land_IPPhone_01_black_F;

class bbus_phones_phone_analogue : Land_IPPhone_01_olive_F {
    scope = 2;
    displayName = "[BBUS] Analogue Desk Phone (Wired)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_category = "pbx"; bbus_phones_brand = "PyrgoCom"; bbus_phones_tier = 1; bbus_phones_isAnalogue = 1; bbus_phones_wifiCapable = 0; bbus_phones_encrypted = 0;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.8, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_pbxExt {
            displayName = "Phone Extension ID";
            tooltip = "Extension ID (auto-assigned if blank). Set Network Target (Var Name) below to connect on init.";
            property = "BBUS_PHONES_pbxExt"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_pbxExt', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };
        class BBUS_PHONES_connectedModemVar {
            displayName = "Network Target (Var Name)";
            tooltip = "Variable name of the PBX, Modem, or Router to connect this phone to.";
            property = "BBUS_PHONES_connectedModemVar"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_connectedModemVar', _value, true];";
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

class bbus_phones_landline_phone : Land_IPPhone_01_black_F {
    scope = 2;
    displayName = "[BBUS] Wired Landline Phone (Point-to-Point)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_category = "landline"; bbus_phones_brand = "FieldLine"; bbus_phones_tier = 1; bbus_phones_isLandline = 1;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.8, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
};

class bbus_phones_phone_sip_t2 : Land_IPPhone_01_olive_F {
    scope = 2;
    displayName = "[BBUS] Desk SIP Phone (T2, Wired - Olive)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_category = "pbx"; bbus_phones_tier = 2; bbus_phones_isAnalogue = 0; bbus_phones_wifiCapable = 0; bbus_phones_encrypted = 0;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.8, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_pbxId {
            displayName = "PBX ID";
            tooltip = "PBX ID this phone registers to. Set Network Target (Var Name) below to connect on init.";
            property = "BBUS_PHONES_pbxId"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_pbxId', _value, true];";
            defaultValue = """PBX-MAIN"""; typeName = "STRING";
        };
        class BBUS_PHONES_pbxExt {
            displayName = "Extension ID";
            tooltip = "Alphanumeric, max 10 chars.";
            property = "BBUS_PHONES_pbxExt"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_pbxExt', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };

        class BBUS_PHONES_uid { displayName = "MAC (optional)"; tooltip = "Leave blank to auto-generate on init. Allows being called directly over the Internet."; property = "BBUS_PHONES_uid"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_uid', _value, true];"; defaultValue = """"""; typeName = "STRING"; };
        class BBUS_PHONES_connectedModemVar { displayName = "Network Target (Var Name)"; tooltip = "Variable name of the PBX, Modem, or Router to connect this phone to."; property = "BBUS_PHONES_connectedModemVar"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_connectedModemVar', _value, true];"; defaultValue = """"""; typeName = "STRING"; };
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

class bbus_phones_phone_sip_t3 : Land_IPPhone_01_sand_F {
    scope = 2;
    displayName = "[BBUS] Desk SIP Phone (T3, Wi-Fi/Enc - Sand)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_category = "pbx"; bbus_phones_tier = 3; bbus_phones_isAnalogue = 0; bbus_phones_wifiCapable = 1; bbus_phones_encrypted = 1;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.8, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_pbxId { displayName = "PBX ID"; tooltip = "PBX ID this phone registers to. Set Network Target (Var Name) below to connect on init."; property = "BBUS_PHONES_pbxId"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_pbxId', _value, true];"; defaultValue = """PBX-MAIN"""; typeName = "STRING"; };
        class BBUS_PHONES_pbxExt { displayName = "Extension ID"; property = "BBUS_PHONES_pbxExt"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_pbxExt', _value, true];"; defaultValue = """"""; typeName = "STRING"; };

        class BBUS_PHONES_uid { displayName = "MAC (optional)"; tooltip = "Leave blank to auto-generate on init. Allows being called directly over the Internet."; property = "BBUS_PHONES_uid"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_uid', _value, true];"; defaultValue = """"""; typeName = "STRING"; };
        class BBUS_PHONES_connectedModemVar { displayName = "Network Target (Var Name)"; tooltip = "Variable name of the PBX, Modem, or Router to connect this phone to."; property = "BBUS_PHONES_connectedModemVar"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_connectedModemVar', _value, true];"; defaultValue = """"""; typeName = "STRING"; };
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

class bbus_phones_phone_sip_t4 : Land_IPPhone_01_black_F {
    scope = 2;
    displayName = "[BBUS] Desk SIP Phone (T4, Wi-Fi/SMTP - Black)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_category = "pbx"; bbus_phones_tier = 4; bbus_phones_isAnalogue = 0; bbus_phones_wifiCapable = 1; bbus_phones_encrypted = 1;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.8, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_pbxId { displayName = "PBX ID"; tooltip = "PBX ID this phone registers to. Set Network Target (Var Name) below to connect on init."; property = "BBUS_PHONES_pbxId"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_pbxId', _value, true];"; defaultValue = """PBX-MAIN"""; typeName = "STRING"; };
        class BBUS_PHONES_pbxExt { displayName = "Extension ID"; property = "BBUS_PHONES_pbxExt"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_pbxExt', _value, true];"; defaultValue = """"""; typeName = "STRING"; };

        class BBUS_PHONES_uid { displayName = "MAC (optional)"; tooltip = "Leave blank to auto-generate on init. Allows being called directly over the Internet."; property = "BBUS_PHONES_uid"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_uid', _value, true];"; defaultValue = """"""; typeName = "STRING"; };
        class BBUS_PHONES_connectedModemVar { displayName = "Network Target (Var Name)"; tooltip = "Variable name of the PBX, Modem, or Router to connect this phone to."; property = "BBUS_PHONES_connectedModemVar"; control = "Edit"; expression = "_this setVariable ['BBUS_PHONES_connectedModemVar', _value, true];"; defaultValue = """"""; typeName = "STRING"; };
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

class Land_Computer_01_black_F;
class bbus_phones_router : Land_Computer_01_black_F {
    scope = 2;
    displayName = "[BBUS] Network Router (Chainable, 20m)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_isRouter = 1;
    ace_dragging_canCarry = 1; ace_dragging_carryPosition[] = {0, 0.8, 0.45}; ace_dragging_carryDirection = 0;
    ace_cargo_size = 1; ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_routerTargetVar {
            displayName = "Target Object (Var Name)";
            tooltip = "Optional variable name of a Modem or PBX to target directly (overrides Master).";
            property = "BBUS_PHONES_routerTargetVar"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_routerTargetVar', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };
        class BBUS_PHONES_routerMasterVar {
            displayName = "Master Router (Var Name)";
            tooltip = "Optional variable name of a parent Router to inherit target from.";
            property = "BBUS_PHONES_routerMasterVar"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_routerMasterVar', _value, true];";
            defaultValue = """"""; typeName = "STRING";
        };
    };
};
#endif
