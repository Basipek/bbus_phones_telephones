// Tier-specific Satellite Phone UI Dialogs (T1, T2, T3, T3-P Packable, T4)
// All share idd = 9500 and IDCs 9501..9507 so fn_satUI.sqf and fn_clientAudio.sqf stay unified.

// ---- T1: Sa-7 (thick left antenna, olive LCD screen in middle) ----
class BBUS_PHONES_SatT1_Dialog {
    idd = 9500;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1; text = "\bbus_phones_main\ui\textures\sat_t1.paa";
            x = 0.16; y = -0.04; w = 0.68; h = 1.08;
        };
        class PanelTint : RscText {
            idc = -1; x = 0.405; y = 0.352; w = 0.190; h = 0.148;
            colorBackground[] = {0.58, 0.66, 0.48, 0.90};
        };
        class Title : RscText {
            idc = 9501; text = "SA-7 | TIER 1";
            x = 0.415; y = 0.360; w = 0.170; h = 0.026; sizeEx = 0.026; colorText[] = {0.08,0.14,0.06,1};
        };
    };

    class controls {
        class SelfIdEdit : RscEdit { idc = 9507; text = ""; x = 0.415; y = 0.39; w = 0.115; h = 0.032; sizeEx = 0.026; };
        class SetIdBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SET"; x = 0.533; y = 0.39; w = 0.052; h = 0.032; sizeEx = 0.024; action = "['SET_ID', ctrlText 9507] call BBUS_PHONES_fnc_satUI;"; };
        class StatusText : RscText { idc = 9502; text = "IDLE"; x = 0.415; y = 0.425; w = 0.17; h = 0.028; sizeEx = 0.026; colorText[] = {0.08,0.14,0.06,1}; };
        class TargetEdit : RscEdit { idc = 9503; text = ""; tooltip = "Target Sat ID"; x = 0.415; y = 0.456; w = 0.17; h = 0.034; sizeEx = 0.027; };

        class PingBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "PING"; x = 0.40; y = 0.62; w = 0.064; h = 0.036; sizeEx = 0.024; action = "['PING', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.468; y = 0.62; w = 0.064; h = 0.036; sizeEx = 0.024; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class EndBtn : RscButton { idc = -1; text = "END"; x = 0.536; y = 0.62; w = 0.064; h = 0.036; sizeEx = 0.024; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_satUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANSWER"; x = 0.40; y = 0.662; w = 0.098; h = 0.034; action = "['ANSWER'] call BBUS_PHONES_fnc_satUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9505; text = "SPEAKER: OFF"; x = 0.502; y = 0.662; w = 0.098; h = 0.034; sizeEx = 0.024; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_satUI;"; };

        class RelayList : RscListBox { idc = 9504; x = 0.65; y = 0.36; w = 0.19; h = 0.18; onLBSelChanged = "['SELECT_RELAY', _this select 1] call BBUS_PHONES_fnc_satUI;"; };
        class CallHistBox : RscText { idc = 9506; style = 16; text = "(none)"; x = 0.65; y = 0.55; w = 0.19; h = 0.11; colorBackground[] = {0.03,0.04,0.03,0.88}; };
        class RingBtn : BBUS_PHONES_ButtonLight { idc = 9508; text = "RING: PBX"; x = 0.65; y = 0.67; w = 0.19; h = 0.036; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_satUI;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.65; y = 0.712; w = 0.19; h = 0.038; action = "closeDialog 0;"; };
    };
};

// ---- T2: AN/PSC-4 (Iridium angled antenna, lower dark-green screen) ----
class BBUS_PHONES_SatT2_Dialog {
    idd = 9500;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1; text = "\bbus_phones_main\ui\textures\sat_t2.paa";
            x = 0.16; y = -0.04; w = 0.68; h = 1.08;
        };
        class PanelTint : RscText {
            idc = -1; x = 0.305; y = 0.517; w = 0.170; h = 0.138;
            colorBackground[] = {0.02, 0.06, 0.03, 0.88};
        };
        class Title : RscText {
            idc = 9501; text = "AN/PSC-4 | TIER 2";
            x = 0.315; y = 0.525; w = 0.150; h = 0.026; sizeEx = 0.025; colorText[] = {0.72,0.98,0.82,1};
        };
    };

    class controls {
        class SelfIdEdit : RscEdit { idc = 9507; text = ""; x = 0.315; y = 0.553; w = 0.10; h = 0.03; sizeEx = 0.025; };
        class SetIdBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SET"; x = 0.418; y = 0.553; w = 0.047; h = 0.03; sizeEx = 0.022; action = "['SET_ID', ctrlText 9507] call BBUS_PHONES_fnc_satUI;"; };
        class StatusText : RscText { idc = 9502; text = "IDLE"; x = 0.315; y = 0.586; w = 0.15; h = 0.026; sizeEx = 0.024; colorText[] = {0.82,1,0.86,1}; };
        class TargetEdit : RscEdit { idc = 9503; text = ""; tooltip = "Target Sat ID"; x = 0.315; y = 0.614; w = 0.15; h = 0.032; sizeEx = 0.025; };

        class PingBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "PING"; x = 0.310; y = 0.725; w = 0.05; h = 0.034; sizeEx = 0.022; action = "['PING', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.364; y = 0.725; w = 0.05; h = 0.034; sizeEx = 0.022; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class EndBtn : RscButton { idc = -1; text = "END"; x = 0.418; y = 0.725; w = 0.05; h = 0.034; sizeEx = 0.022; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_satUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANS"; x = 0.310; y = 0.764; w = 0.077; h = 0.032; action = "['ANSWER'] call BBUS_PHONES_fnc_satUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9505; text = "SPKR: OFF"; x = 0.391; y = 0.764; w = 0.077; h = 0.032; sizeEx = 0.022; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_satUI;"; };

        class RelayList : RscListBox { idc = 9504; x = 0.62; y = 0.42; w = 0.21; h = 0.18; onLBSelChanged = "['SELECT_RELAY', _this select 1] call BBUS_PHONES_fnc_satUI;"; };
        class CallHistBox : RscText { idc = 9506; style = 16; text = "(none)"; x = 0.62; y = 0.61; w = 0.21; h = 0.11; colorBackground[] = {0.03,0.04,0.03,0.88}; };
        class MsgBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SMS"; x = 0.62; y = 0.728; w = 0.10; h = 0.038; action = "['OPEN', 'sat'] call BBUS_PHONES_fnc_msgUI;"; };
        class RingBtn : BBUS_PHONES_ButtonLight { idc = 9508; text = "RING: PBX"; x = 0.62; y = 0.772; w = 0.21; h = 0.036; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_satUI;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.73; y = 0.728; w = 0.10; h = 0.038; action = "closeDialog 0;"; };
    };
};

// ---- T3: CoSat Rugged Military Handheld ----
class BBUS_PHONES_SatT3_Dialog {
    idd = 9500;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1; text = "\bbus_phones_main\ui\textures\sat_t3.paa";
            x = 0.16; y = -0.04; w = 0.68; h = 1.08;
        };
        class PanelTint : RscText {
            idc = -1; x = 0.365; y = 0.34; w = 0.27; h = 0.32;
            colorBackground[] = {0.02, 0.03, 0.02, 0.72};
        };
        class Title : RscText {
            idc = 9501; text = "COSAT | TIER 3";
            x = 0.39; y = 0.355; w = 0.22; h = 0.028; sizeEx = 0.027; colorText[] = {0.72,1,0.72,1};
        };
    };

    class controls {
        class SelfIdEdit : RscEdit { idc = 9507; text = ""; x = 0.39; y = 0.386; w = 0.15; h = 0.032; sizeEx = 0.026; };
        class SetIdBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SET"; x = 0.545; y = 0.386; w = 0.065; h = 0.032; action = "['SET_ID', ctrlText 9507] call BBUS_PHONES_fnc_satUI;"; };
        class StatusText : RscText { idc = 9502; text = "IDLE"; x = 0.39; y = 0.422; w = 0.22; h = 0.028; sizeEx = 0.026; colorText[] = {0.85,1,0.78,1}; };
        class TargetEdit : RscEdit { idc = 9503; text = ""; x = 0.39; y = 0.453; w = 0.22; h = 0.034; };

        class PingBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "PING"; x = 0.38; y = 0.56; w = 0.075; h = 0.036; action = "['PING', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.462; y = 0.56; w = 0.075; h = 0.036; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class EndBtn : RscButton { idc = -1; text = "END"; x = 0.544; y = 0.56; w = 0.075; h = 0.036; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_satUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANSWER"; x = 0.38; y = 0.602; w = 0.115; h = 0.036; action = "['ANSWER'] call BBUS_PHONES_fnc_satUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9505; text = "SPEAKER: OFF"; x = 0.504; y = 0.602; w = 0.115; h = 0.036; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_satUI;"; };

        class RelayList : RscListBox { idc = 9504; x = 0.66; y = 0.34; w = 0.20; h = 0.19; onLBSelChanged = "['SELECT_RELAY', _this select 1] call BBUS_PHONES_fnc_satUI;"; };
        class CallHistBox : RscText { idc = 9506; style = 16; text = "(none)"; x = 0.66; y = 0.54; w = 0.20; h = 0.11; colorBackground[] = {0.03,0.04,0.03,0.88}; };
        class MsgBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SMS"; x = 0.66; y = 0.66; w = 0.095; h = 0.038; action = "['OPEN', 'sat'] call BBUS_PHONES_fnc_msgUI;"; };
        class RingBtn : BBUS_PHONES_ButtonLight { idc = 9508; text = "RING: PBX"; x = 0.66; y = 0.704; w = 0.20; h = 0.036; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_satUI;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.765; y = 0.66; w = 0.095; h = 0.038; action = "closeDialog 0;"; };
    };
};

// ---- T3-P: CoSat-P Deployable Camo Terminal (wide 1024x1024 square chassis!) ----
class BBUS_PHONES_SatT3P_Dialog {
    idd = 9500;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1; text = "\bbus_phones_main\ui\textures\sat_t3p.paa";
            x = 0.10; y = -0.03; w = 0.80; h = 1.06;
        };
        class PanelTint : RscText {
            idc = -1; x = 0.32; y = 0.39; w = 0.36; h = 0.295;
            colorBackground[] = {0.02, 0.03, 0.02, 0.72};
        };
        class Title : RscText {
            idc = 9501; text = "COSAT-P | TIER 3 DEPLOYABLE";
            x = 0.345; y = 0.405; w = 0.31; h = 0.03; colorText[] = {0.88,0.94,0.86,1};
        };
    };

    class controls {
        class SelfIdEdit : RscEdit { idc = 9507; text = ""; x = 0.345; y = 0.44; w = 0.22; h = 0.036; };
        class SetIdBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SET ID"; x = 0.57; y = 0.44; w = 0.085; h = 0.036; action = "['SET_ID', ctrlText 9507] call BBUS_PHONES_fnc_satUI;"; };
        class StatusText : RscText { idc = 9502; text = "IDLE"; x = 0.345; y = 0.482; w = 0.31; h = 0.03; colorText[] = {0.95,0.95,0.72,1}; };
        class TargetEdit : RscEdit { idc = 9503; text = ""; tooltip = "Target Sat ID"; x = 0.345; y = 0.516; w = 0.31; h = 0.036; };

        class PingBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "PING"; x = 0.335; y = 0.575; w = 0.098; h = 0.04; action = "['PING', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.443; y = 0.575; w = 0.098; h = 0.04; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class EndBtn : RscButton { idc = -1; text = "END CALL"; x = 0.551; y = 0.575; w = 0.114; h = 0.04; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_satUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANSWER"; x = 0.335; y = 0.625; w = 0.155; h = 0.038; action = "['ANSWER'] call BBUS_PHONES_fnc_satUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9505; text = "SPEAKER: OFF"; x = 0.50; y = 0.625; w = 0.165; h = 0.038; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_satUI;"; };

        class RelayList : RscListBox { idc = 9504; x = 0.72; y = 0.36; w = 0.21; h = 0.19; onLBSelChanged = "['SELECT_RELAY', _this select 1] call BBUS_PHONES_fnc_satUI;"; };
        class CallHistBox : RscText { idc = 9506; style = 16; text = "(none)"; x = 0.72; y = 0.56; w = 0.21; h = 0.12; colorBackground[] = {0.03,0.04,0.03,0.88}; };
        class MsgBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "MESSAGES"; x = 0.72; y = 0.69; w = 0.10; h = 0.038; action = "['OPEN', 'sat'] call BBUS_PHONES_fnc_msgUI;"; };
        class RingBtn : BBUS_PHONES_ButtonLight { idc = 9508; text = "RING: PBX"; x = 0.72; y = 0.734; w = 0.21; h = 0.036; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_satUI;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.83; y = 0.69; w = 0.10; h = 0.038; action = "closeDialog 0;"; };
    };
};

// ---- T4: Constellation-9 Rugged Flagship ----
class BBUS_PHONES_SatT4_Dialog {
    idd = 9500;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1; text = "\bbus_phones_main\ui\textures\sat_t4.paa";
            x = 0.28; y = 0.00; w = 0.44; h = 1.00;
        };
        class PanelTint : RscText {
            idc = -1; x = 0.34; y = 0.16; w = 0.32; h = 0.68;
            colorBackground[] = {0.05, 0.05, 0.06, 0.82};
        };
        class Title : RscText {
            idc = 9501; text = "CONSTELLATION-9 | TIER 4";
            x = 0.355; y = 0.175; w = 0.29; h = 0.038; colorText[] = {1,0.72,0.32,1};
        };
    };

    class controls {
        class SelfIdEdit : RscEdit { idc = 9507; text = ""; x = 0.355; y = 0.22; w = 0.20; h = 0.038; };
        class SetIdBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SET"; x = 0.562; y = 0.22; w = 0.083; h = 0.038; action = "['SET_ID', ctrlText 9507] call BBUS_PHONES_fnc_satUI;"; };
        class StatusText : RscText { idc = 9502; text = "IDLE"; x = 0.355; y = 0.266; w = 0.29; h = 0.032; };
        class TargetEdit : RscEdit { idc = 9503; text = ""; tooltip = "Target Sat ID"; x = 0.355; y = 0.305; w = 0.29; h = 0.04; };
        class RelayList : RscListBox { idc = 9504; x = 0.355; y = 0.355; w = 0.29; h = 0.14; onLBSelChanged = "['SELECT_RELAY', _this select 1] call BBUS_PHONES_fnc_satUI;"; };

        class PingBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "PING"; x = 0.355; y = 0.505; w = 0.092; h = 0.04; action = "['PING', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.454; y = 0.505; w = 0.092; h = 0.04; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9503] call BBUS_PHONES_fnc_satUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANSWER"; x = 0.553; y = 0.505; w = 0.092; h = 0.04; action = "['ANSWER'] call BBUS_PHONES_fnc_satUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9505; text = "SPEAKER: OFF"; x = 0.355; y = 0.553; w = 0.142; h = 0.04; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_satUI;"; };
        class EndBtn : RscButton { idc = -1; text = "END CALL"; x = 0.503; y = 0.553; w = 0.142; h = 0.04; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_satUI;"; };
        class CallHistBox : RscText { idc = 9506; style = 16; text = "(none)"; x = 0.355; y = 0.605; w = 0.29; h = 0.13; colorBackground[] = {0.02,0.02,0.03,0.9}; };
        class MsgBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SMTP / SMS"; x = 0.355; y = 0.745; w = 0.142; h = 0.042; action = "['OPEN', 'sat'] call BBUS_PHONES_fnc_msgUI;"; };
        class RingBtn : BBUS_PHONES_ButtonLight { idc = 9508; text = "RING: PBX"; x = 0.355; y = 0.793; w = 0.29; h = 0.038; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_satUI;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.503; y = 0.745; w = 0.142; h = 0.042; action = "closeDialog 0;"; };
    };
};
