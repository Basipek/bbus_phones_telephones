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

class bbus_phones_module_repair : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Repair Phone Device";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\repair_ca.paa";
    function = "BBUS_PHONES_fnc_moduleRepair";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_send_sms : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Send SMS (Zeus)";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\intel_ca.paa";
    function = "BBUS_PHONES_fnc_moduleSendSms";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_place_call : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Place a Call (Zeus)";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\talk_ca.paa";
    function = "BBUS_PHONES_fnc_modulePlaceCall";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_answer_call : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Answer Call";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\interact_ca.paa";
    function = "BBUS_PHONES_fnc_moduleAnswerCall";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_answer_speaker : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Answer Call (Speaker)";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\interact_ca.paa";
    function = "BBUS_PHONES_fnc_moduleAnswerSpeaker";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_turn_into_phone : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Turn Object Into Phone";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\intel_ca.paa";
    function = "BBUS_PHONES_fnc_moduleTurnIntoPhone";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_open_panel : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Open Phone Panel";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\interact_ca.paa";
    function = "BBUS_PHONES_fnc_moduleOpenPanel";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_show_items : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Show Item Phones";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\search_ca.paa";
    function = "BBUS_PHONES_fnc_moduleShowItems";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_clear_listener : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Clear Listener Cache";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\destroy_ca.paa";
    function = "BBUS_PHONES_fnc_moduleClearListener";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_recharge_listener : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Recharge Listener";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\rearm_ca.paa";
    function = "BBUS_PHONES_fnc_moduleRechargeListener";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};

class bbus_phones_module_inject_listener : Module_F {
    scope = 1;
    scopeCurator = 2;
    displayName = "Inject Listener Record";
    category = "bbus_phones_cat_phones";
    icon = "\a3\ui_f\data\igui\cfg\simpletasks\types\intel_ca.paa";
    function = "BBUS_PHONES_fnc_moduleInjectListener";
    functionPriority = 1;
    isGlobal = 1;
    isTriggerActivated = 0;
    isDisposable = 1;
    curatorCanAttach = 1;
};
#endif
