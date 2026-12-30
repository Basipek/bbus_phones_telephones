#include "script_component.hpp"

class CfgPatches {
    class bbus_phones_main {
        name = "BBUS Phones and Telephones";
        author = "BBUS";
        units[] = {
            "bbus_phones_cell_tower",
            "bbus_phones_cell_datacentre",
            "bbus_phones_payphone",
            "bbus_phones_sat_relay",
            "bbus_phones_sat_deployed",
            "bbus_phones_modem_vdsl",
            "bbus_phones_vdsl_provider",
            "bbus_phones_modem_5g",
            "bbus_phones_pbx_unit",
            "bbus_phones_router",
            "bbus_phones_phone_analogue",
            "bbus_phones_landline_phone",
            "bbus_phones_phone_sip_t2",
            "bbus_phones_phone_sip_t3",
            "bbus_phones_phone_sip_t4",
            "bbus_phones_jammer_cell",
            "bbus_phones_jammer_sat",
            "bbus_phones_jammer_wifi",
            "bbus_phones_listener_cell",
            "bbus_phones_listener_sat",
            "bbus_phones_listener_rf",
            "bbus_phones_fm_transmitter",
            "bbus_phones_fm_receiver",
            "bbus_phones_module_zeus_edit",
            "bbus_phones_module_landline_link",
            "bbus_phones_module_repair",
            "bbus_phones_module_send_sms",
            "bbus_phones_module_place_call",
            "bbus_phones_module_answer_call",
            "bbus_phones_module_answer_speaker",
            "bbus_phones_module_turn_into_phone",
            "bbus_phones_module_open_panel",
            "bbus_phones_module_show_items",
            "bbus_phones_module_clear_listener",
            "bbus_phones_module_recharge_listener",
            "bbus_phones_module_inject_listener"
        };
        magazines[] = {
            "bbus_phones_cell_t1", "bbus_phones_cell_t2", "bbus_phones_cell_t3", "bbus_phones_cell_t4",
            "bbus_phones_voip_t2", "bbus_phones_voip_t4",
            "bbus_phones_sat_t1",  "bbus_phones_sat_t2",  "bbus_phones_sat_t3",  "bbus_phones_sat_t4",
            "bbus_phones_sat_packable",
            "bbus_phones_ew_tap",
            "bbus_phones_ew_tap_receiver"
        };
        requiredVersion = 2.02;
        requiredAddons[] = {
            "cba_main",
            "cba_settings",
            "cba_common",
            "ace_interact_menu",
            "ace_common",
            "task_force_radio",
            "A3_Modules_F",
            "A3_Structures_F_Items",
            "A3_Structures_F_Ind_Transmitter_Tower"
        };
    };
};

class CfgFactionClasses {
    class NO_CATEGORY;
    class bbus_phones_cat_phones : NO_CATEGORY {
        displayName = "Phones and Telephones";
    };
};

class CfgEditorCategories {
    class bbus_phones_cat_phones {
        displayName = "Phones and Telephones";
    };
};

class CfgEditorSubcategories {
    class bbus_phones_subcat_cell  { displayName = "Cellular"; };
    class bbus_phones_subcat_sat   { displayName = "Satellite"; };
    class bbus_phones_subcat_pbx   { displayName = "PBX & Modems"; };
    class bbus_phones_subcat_ew    { displayName = "Electronic Warfare"; };
};

#include "bbus_cfgPhones.hpp"
#include "ui\bbus_ui_base.hpp"
#include "ui\bbus_reconfig_ui.hpp"
#include "ui\bbus_cell_ui.hpp"
#include "ui\bbus_sat_ui.hpp"
#include "ui\bbus_sip_ui.hpp"
#include "ui\bbus_tap_ui.hpp"
#include "ui\bbus_payphone_ui.hpp"
#include "ui\bbus_fm_ui.hpp"
#include "ui\bbus_listener_ui.hpp"
#include "ui\bbus_pbx_ui.hpp"
#include "ui\bbus_zeus_ui.hpp"

class Extended_PreInit_EventHandlers {
    class bbus_phones_main {
        init = "call compile preprocessFileLineNumbers '\bbus_phones_main\XEH_preInit.sqf'";
    };
};

class Extended_PostInit_EventHandlers {
    class bbus_phones_main {
        init = "call compile preprocessFileLineNumbers '\bbus_phones_main\XEH_postInit.sqf'";
    };
};

class CfgFunctions {
    class bbus_phones_main {
        tag = "BBUS_PHONES";
        class Core {
            file = "\bbus_phones_main\functions";
            class initServer {};
            class getPhoneMags {};
            class initPhoneItem {};
            class getPhoneState {};
            class zeusModules {};
            class addCustomPhoneAction {};
            class moduleRepair {};
            class moduleSendSms {};
            class modulePlaceCall {};
            class moduleAnswerCall {};
            class moduleAnswerSpeaker {};
            class moduleTurnIntoPhone {};
            class moduleOpenPanel {};
            class moduleShowItems {};
            class moduleClearListener {};
            class moduleRechargeListener {};
            class moduleInjectListener {};
            class dbPhones {};
            class pathfind {};
            class pollCalls {};
            class infraActions {};
            class reconfigUI {};
            class moduleZeusEdit {};
            class moduleLandlineLink {};
            class callRouter {};
            class clientAudio {};
            class linkPhoneRadio {};
            class worldSpeaker {};
            class showHint {};
            class cellUI {};
            class msgUI {};
            class satUI {};
            class sipUI {};
            class tapUI {};
            class payphoneUI {};
            class fmRadio {};
            class deploySatPhone {};
            class ewSystem {};
            class setDeviceScreen {};
            class listenerUI {};
            class pbxUI {};
            class routerNet {};
        };
    };
};

class CfgRemoteExec {
    class Functions {
        mode = 2;
        jip = 1;
        class BBUS_PHONES_fnc_callRouter           { allowedTargets = 2; };
        class BBUS_PHONES_fnc_dbPhones             { allowedTargets = 2; };
        class BBUS_PHONES_fnc_initPhoneItem        { allowedTargets = 2; };
        class BBUS_PHONES_fnc_zeusModules          { allowedTargets = 2; };
        class BBUS_PHONES_fnc_clientAudio          { allowedTargets = 0; };
        class BBUS_PHONES_fnc_reconfigUI           { allowedTargets = 1; };
        class BBUS_PHONES_fnc_showHint             { allowedTargets = 1; };
        class BBUS_PHONES_fnc_ewSystem             { allowedTargets = 0; };
        class BBUS_PHONES_fnc_worldSpeaker         { allowedTargets = 0; };
        class BBUS_PHONES_fnc_addCustomPhoneAction { allowedTargets = 0; };
    };
};

class CfgSounds {
    sounds[] = {"bbus_phone_pbx_ringtone", "bbus_phone_cell_turnMeOn", "bbus_phone_altRingtone"};
    class bbus_phone_pbx_ringtone {
        name = "BBUS PBX / Handset Ringtone";
        sound[] = {"\bbus_phones_main\sounds\bbus_phone_pbx_ringtone.ogg", 2.2, 1.0, 33};
        titles[] = {};
    };
    class bbus_phone_cell_turnMeOn {
        name = "BBUS Cell Ringtone (Turn Me On)";
        sound[] = {"\bbus_phones_main\sounds\bbus_phone_cell_turnMeOn.ogg", 2.2, 1.0, 28};
        titles[] = {};
    };
    class bbus_phone_altRingtone {
        name = "BBUS Cell Ringtone T3+ (Alt)";
        sound[] = {"\bbus_phones_main\sounds\bbus_phone_altRingtone.ogg", 2.2, 1.0, 28};
        titles[] = {};
    };
};
