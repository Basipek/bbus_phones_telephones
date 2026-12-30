// Category: Modems & VDSL Provider
#ifdef BBUS_PHONES_INCLUDE_VEHICLES
class Land_dp_transformer_F;
class bbus_phones_vdsl_provider : Land_dp_transformer_F {
    scope = 2;
    displayName = "[BBUS] VDSL Provider (Transformer)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_isVdslProvider = 1;
    class Attributes {
        class BBUS_PHONES_powerOn {
            displayName = "Power ON";
            tooltip = "Initial power state when mission starts.";
            property = "BBUS_PHONES_powerOn"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_powerOn', _value, true];";
            defaultValue = "true"; typeName = "BOOL";
        };
    };
};

class Land_Router_01_olive_F;
class bbus_phones_modem_5g : Land_Router_01_olive_F {
    scope = 2;
    displayName = "[BBUS] TeleXi 5G Modem";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_modemType = "5G";
    bbus_phones_brand = "TeleXi";
    bbus_phones_defaultNetId = "5G-Netpek";
    bbus_phones_maxRange = 200;
    ace_dragging_canCarry = 1;
    ace_dragging_carryPosition[] = {0, 0.8, 0.45};
    ace_dragging_carryDirection = 0;
    ace_cargo_size = 1;
    ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_netId {
            displayName = "Cell Network ID";
            tooltip = "Network ID of the Cell Centre this 5G modem registers to.";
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
    };
};

class Land_PCSet_01_case_F;
class bbus_phones_modem_vdsl : Land_PCSet_01_case_F {
    scope = 2;
    displayName = "[BBUS] PyrgoCom VDSL Modem";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_pbx";
    bbus_phones_modemType = "VDSL";
    bbus_phones_brand = "PyrgoCom";
    bbus_phones_maxRange = 150;
    ace_dragging_canCarry = 1;
    ace_dragging_carryPosition[] = {0, 0.8, 0.45};
    ace_dragging_carryDirection = 0;
    ace_cargo_size = 1;
    ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_vdslProviderVar {
            displayName = "VDSL Provider (Var Name)";
            tooltip = "Optional variable name of a bbus_phones_vdsl_provider (can also wire in-person).";
            property = "BBUS_PHONES_vdslProviderVar"; control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_vdslProviderVar', _value, true];";
            defaultValue = """"""; typeName = "STRING";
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
