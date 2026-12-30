// Category: _fm (Simple FM/AM Radio Transmitter & Receiver — 80.00 to 120.00 MHz)
#ifdef BBUS_PHONES_INCLUDE_VEHICLES
class Land_PortableLongRangeRadio_F;
class bbus_phones_fm_transmitter : Land_PortableLongRangeRadio_F {
    scope = 2;
    displayName = "[BBUS FM/AM] Radio Transmitter (80.00-120.00)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_ew";
    ace_dragging_canCarry = 1;
    ace_dragging_carryPosition[] = {0, 0.8, 0.45};
    ace_dragging_carryDirection = 0;
    ace_cargo_size = 1;
    ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_fmFreq {
            displayName = "FM/AM Frequency (80.00 - 120.00)";
            tooltip = "Up to two decimals, e.g. 98.50";
            property = "BBUS_PHONES_fmFreq";
            control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_fmFreq', _value, true];";
            defaultValue = """98.50""";
            typeName = "STRING";
        };
    };
};

class Land_FMradio_F;
class bbus_phones_fm_receiver : Land_FMradio_F {
    scope = 2;
    displayName = "[BBUS FM/AM] Radio Receiver (80.00-120.00)";
    editorCategory = "bbus_phones_cat_phones";
    editorSubcategory = "bbus_phones_subcat_ew";
    ace_dragging_canCarry = 1;
    ace_dragging_carryPosition[] = {0, 0.8, 0.45};
    ace_dragging_carryDirection = 0;
    ace_cargo_size = 1;
    ace_cargo_canLoad = 1;
    class Attributes {
        class BBUS_PHONES_fmFreq {
            displayName = "FM/AM Frequency (80.00 - 120.00)";
            tooltip = "Up to two decimals, e.g. 98.50";
            property = "BBUS_PHONES_fmFreq";
            control = "Edit";
            expression = "_this setVariable ['BBUS_PHONES_fmFreq', _value, true];";
            defaultValue = """98.50""";
            typeName = "STRING";
        };
        class BBUS_PHONES_fmOn {
            displayName = "Power ON";
            tooltip = "Initial receiver power state when mission starts.";
            property = "BBUS_PHONES_fmOn"; control = "Checkbox";
            expression = "_this setVariable ['BBUS_PHONES_fmOn', _value, true];";
            defaultValue = "false"; typeName = "BOOL";
        };
    };
};
#endif
