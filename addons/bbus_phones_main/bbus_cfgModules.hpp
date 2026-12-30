// Zeus & Eden Modules (infra config module replaced by per-object Eden Attributes + Zeus Edit module)
#ifdef BBUS_PHONES_INCLUDE_VEHICLES
class bbus_phones_module_zeus_edit : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Edit Telecom / Phone Properties";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\intel_ca.paa";
    function = "BBUS_PHONES_fnc_moduleZeusEdit";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_landline_link : Module_F {
    scope = 2;
    scopeCurator = 2;
    displayName = "Link Wired Landline Phones";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\interact_ca.paa";
    function = "BBUS_PHONES_fnc_moduleLandlineLink";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;

    class Attributes : AttributesBase {
        class BBUS_PHONES_guide : Edit {
            property = "BBUS_PHONES_landline_guide";
            displayName = "GUIDE (Sync 2+ phones)";
            tooltip = "Sync two wired landline phones to this module in Eden (or click A then B in Zeus).";
            typeName = "STRING";
            defaultValue = """Sync two or more wired landline phones to this module.""";
        };
    };
};
#endif
