// Tier-specific Cell Phone UI Dialogs (T1 Brick, T2 Flip, T3 Smartphone, T4 Flagship)
// All share idd = 9300 and IDCs 9301..9308 so fn_cellUI.sqf and fn_clientAudio.sqf stay unified.
// Textures live in \bbus_phones_main\ui\textures\cell_t*.paa (converted from provided PNGs).

class RscPicture;

// ---- T1: Nokii Brick Phone (tall narrow brick, tiny middle LCD) ----
class BBUS_PHONES_CellT1_Dialog {
    idd = 9300;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1;
            text = "\bbus_phones_main\ui\textures\cell_t1.paa";
            x = 0.20; y = -0.02; w = 0.60; h = 1.04;
        };
        class LcdTint : RscText {
            idc = -1;
            x = 0.422; y = 0.415; w = 0.156; h = 0.148;
            colorBackground[] = {0.04, 0.09, 0.05, 0.96};
        };
        class Header : RscText {
            idc = 9301; text = "NOKII | T1";
            x = 0.430; y = 0.425; w = 0.092; h = 0.026;
            colorText[] = {0.72, 0.98, 0.72, 1};
            sizeEx = 0.024;
        };
        class ClockText : RscText {
            idc = 9309; style = 1; text = "00:00";
            x = 0.522; y = 0.425; w = 0.048; h = 0.026;
            colorText[] = {0.72, 0.98, 0.72, 1};
            sizeEx = 0.024;
        };
    };

    class controls {
        class SelfNum : RscText { idc = 9302; text = "---"; x = 0.430; y = 0.454; w = 0.140; h = 0.025; sizeEx = 0.025; colorText[] = {0.8,1,0.8,1}; };
        class StatusText : RscText { idc = 9303; text = "IDLE"; x = 0.430; y = 0.482; w = 0.140; h = 0.025; sizeEx = 0.024; colorText[] = {0.9,1,0.8,1}; };
        class TargetEdit : RscEdit { idc = 9304; text = ""; x = 0.430; y = 0.512; w = 0.140; h = 0.036; sizeEx = 0.028; };

        class Key1 : BBUS_PHONES_ButtonLight { idc = -1; text = "1"; x = 0.44; y = 0.575; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','1'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key2 : BBUS_PHONES_ButtonLight { idc = -1; text = "2"; x = 0.481; y = 0.575; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','2'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key3 : BBUS_PHONES_ButtonLight { idc = -1; text = "3"; x = 0.522; y = 0.575; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','3'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key4 : BBUS_PHONES_ButtonLight { idc = -1; text = "4"; x = 0.44; y = 0.61; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','4'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key5 : BBUS_PHONES_ButtonLight { idc = -1; text = "5"; x = 0.481; y = 0.61; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','5'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key6 : BBUS_PHONES_ButtonLight { idc = -1; text = "6"; x = 0.522; y = 0.61; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','6'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key7 : BBUS_PHONES_ButtonLight { idc = -1; text = "7"; x = 0.44; y = 0.645; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','7'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key8 : BBUS_PHONES_ButtonLight { idc = -1; text = "8"; x = 0.481; y = 0.645; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','8'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key9 : BBUS_PHONES_ButtonLight { idc = -1; text = "9"; x = 0.522; y = 0.645; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','9'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyStar : BBUS_PHONES_ButtonLight { idc = -1; text = "*"; x = 0.44; y = 0.68; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','*'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key0 : BBUS_PHONES_ButtonLight { idc = -1; text = "0"; x = 0.481; y = 0.68; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','0'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyHash : BBUS_PHONES_ButtonLight { idc = -1; text = "#"; x = 0.522; y = 0.68; w = 0.038; h = 0.032; sizeEx = 0.028; action = "['KEY','#'] call BBUS_PHONES_fnc_cellUI;"; };

        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.44; y = 0.72; w = 0.058; h = 0.034; sizeEx = 0.024; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9304] call BBUS_PHONES_fnc_cellUI;"; };
        class EndBtn  : RscButton { idc = -1; text = "END";  x = 0.502; y = 0.72; w = 0.058; h = 0.034; sizeEx = 0.024; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_cellUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANS"; x = 0.44; y = 0.758; w = 0.058; h = 0.03; sizeEx = 0.024; action = "['ANSWER'] call BBUS_PHONES_fnc_cellUI;"; };
        class ClearBtn  : BBUS_PHONES_ButtonLight { idc = -1; text = "CLR"; x = 0.502; y = 0.758; w = 0.058; h = 0.03; sizeEx = 0.024; action = "['CLEAR'] call BBUS_PHONES_fnc_cellUI;"; };
        class DndBtn : BBUS_PHONES_ButtonLight { idc = 9305; text = "DND: OFF"; x = 0.44; y = 0.792; w = 0.12; h = 0.028; sizeEx = 0.024; action = "['TOGGLE_DND'] call BBUS_PHONES_fnc_cellUI;"; };
        class VibBtn : BBUS_PHONES_ButtonLight { idc = 9306; text = "VIB: OFF"; x = 0.44; y = 0.822; w = 0.12; h = 0.028; sizeEx = 0.024; action = "['TOGGLE_VIBRATE'] call BBUS_PHONES_fnc_cellUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9307; text = "SPKR: OFF"; x = 0.44; y = 0.852; w = 0.12; h = 0.028; sizeEx = 0.024; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_cellUI;"; };
        class CallHistBox : RscText { idc = 9308; style = 16; text = "(none)"; x = 0.62; y = 0.43; w = 0.16; h = 0.14; sizeEx = 0.026; colorBackground[] = {0.04,0.05,0.04,0.88}; };
        class ConfigBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "NET CFG"; x = 0.62; y = 0.58; w = 0.16; h = 0.036; action = "['OPEN_CONFIG'] call BBUS_PHONES_fnc_cellUI;"; };
        class RingBtn   : BBUS_PHONES_ButtonLight { idc = 9310; text = "RING: CELL"; x = 0.62; y = 0.625; w = 0.16; h = 0.036; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_cellUI;"; };
        class CloseBtn  : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE";   x = 0.62; y = 0.668; w = 0.16; h = 0.036; action = "closeDialog 0;"; };
    };
};

// ---- T2: Vofon Flip Phone (open clamshell: big top screen + physical bottom keypad) ----
class BBUS_PHONES_CellT2_Dialog {
    idd = 9300;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1;
            text = "\bbus_phones_main\ui\textures\cell_t2.paa";
            x = 0.21; y = -0.01; w = 0.58; h = 1.02;
        };
        class VofonScreenBg : RscText {
            idc = -1;
            x = 0.375; y = 0.105; w = 0.25; h = 0.335;
            colorBackground[] = {0.02, 0.04, 0.03, 1.0};
        };
        class Header : RscText {
            idc = 9301; text = "VOFON | T2";
            x = 0.385; y = 0.115; w = 0.165; h = 0.038;
            colorText[] = {0.78, 0.98, 0.78, 1};
            sizeEx = 0.034;
        };
        class ClockText : RscText {
            idc = 9309; style = 1; text = "00:00";
            x = 0.552; y = 0.115; w = 0.063; h = 0.038;
            colorText[] = {0.78, 0.98, 0.78, 1};
            sizeEx = 0.032;
        };
    };

    class controls {
        class SelfNum : RscText { idc = 9302; text = "NUM: ---"; x = 0.385; y = 0.158; w = 0.23; h = 0.036; sizeEx = 0.034; colorText[] = {0.85,1,0.85,1}; };
        class StatusText : RscText { idc = 9303; text = "IDLE"; x = 0.385; y = 0.198; w = 0.23; h = 0.036; sizeEx = 0.033; colorText[] = {0.95,0.95,0.65,1}; };
        class TargetEdit : RscEdit { idc = 9304; text = ""; x = 0.385; y = 0.242; w = 0.23; h = 0.044; sizeEx = 0.034; };
        class CallHistBox : RscText { idc = 9308; style = 16; text = "(none)"; x = 0.385; y = 0.296; w = 0.23; h = 0.125; sizeEx = 0.030; colorBackground[] = {0.01,0.02,0.01,1.0}; };

        // Flip phone bottom-half action & keypad overlay
        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.395; y = 0.525; w = 0.065; h = 0.04; colorBackground[] = {0.10,0.42,0.16,0.92}; action = "['DIAL', ctrlText 9304] call BBUS_PHONES_fnc_cellUI;"; };
        class EndBtn  : RscButton { idc = -1; text = "END";  x = 0.54; y = 0.525; w = 0.065; h = 0.04; colorBackground[] = {0.50,0.12,0.12,0.92}; action = "['HANGUP'] call BBUS_PHONES_fnc_cellUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANS"; x = 0.395; y = 0.57; w = 0.065; h = 0.036; action = "['ANSWER'] call BBUS_PHONES_fnc_cellUI;"; };
        class ClearBtn  : BBUS_PHONES_ButtonLight { idc = -1; text = "CLR"; x = 0.54; y = 0.57; w = 0.065; h = 0.036; action = "['CLEAR'] call BBUS_PHONES_fnc_cellUI;"; };

        class Key1 : BBUS_PHONES_ButtonLight { idc = -1; text = "1"; x = 0.40; y = 0.655; w = 0.06; h = 0.04; action = "['KEY','1'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key2 : BBUS_PHONES_ButtonLight { idc = -1; text = "2"; x = 0.47; y = 0.655; w = 0.06; h = 0.04; action = "['KEY','2'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key3 : BBUS_PHONES_ButtonLight { idc = -1; text = "3"; x = 0.54; y = 0.655; w = 0.06; h = 0.04; action = "['KEY','3'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key4 : BBUS_PHONES_ButtonLight { idc = -1; text = "4"; x = 0.40; y = 0.70; w = 0.06; h = 0.04; action = "['KEY','4'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key5 : BBUS_PHONES_ButtonLight { idc = -1; text = "5"; x = 0.47; y = 0.70; w = 0.06; h = 0.04; action = "['KEY','5'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key6 : BBUS_PHONES_ButtonLight { idc = -1; text = "6"; x = 0.54; y = 0.70; w = 0.06; h = 0.04; action = "['KEY','6'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key7 : BBUS_PHONES_ButtonLight { idc = -1; text = "7"; x = 0.40; y = 0.745; w = 0.06; h = 0.04; action = "['KEY','7'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key8 : BBUS_PHONES_ButtonLight { idc = -1; text = "8"; x = 0.47; y = 0.745; w = 0.06; h = 0.04; action = "['KEY','8'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key9 : BBUS_PHONES_ButtonLight { idc = -1; text = "9"; x = 0.54; y = 0.745; w = 0.06; h = 0.04; action = "['KEY','9'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyStar : BBUS_PHONES_ButtonLight { idc = -1; text = "*"; x = 0.40; y = 0.79; w = 0.06; h = 0.04; action = "['KEY','*'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key0 : BBUS_PHONES_ButtonLight { idc = -1; text = "0"; x = 0.47; y = 0.79; w = 0.06; h = 0.04; action = "['KEY','0'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyHash : BBUS_PHONES_ButtonLight { idc = -1; text = "#"; x = 0.54; y = 0.79; w = 0.06; h = 0.04; action = "['KEY','#'] call BBUS_PHONES_fnc_cellUI;"; };

        class DndBtn : BBUS_PHONES_ButtonLight { idc = 9305; text = "DND: OFF"; x = 0.64; y = 0.25; w = 0.14; h = 0.036; action = "['TOGGLE_DND'] call BBUS_PHONES_fnc_cellUI;"; };
        class VibBtn : BBUS_PHONES_ButtonLight { idc = 9306; text = "VIB: OFF"; x = 0.64; y = 0.295; w = 0.14; h = 0.036; action = "['TOGGLE_VIBRATE'] call BBUS_PHONES_fnc_cellUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9307; text = "SPEAKER: OFF"; x = 0.64; y = 0.34; w = 0.14; h = 0.036; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_cellUI;"; };
        class MsgAppBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SMS"; x = 0.64; y = 0.39; w = 0.14; h = 0.038; action = "['OPEN', 'cell'] call BBUS_PHONES_fnc_msgUI;"; };
        class ConfigBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CONFIG"; x = 0.64; y = 0.435; w = 0.14; h = 0.038; action = "['OPEN_CONFIG'] call BBUS_PHONES_fnc_cellUI;"; };
        class RingBtn   : BBUS_PHONES_ButtonLight { idc = 9310; text = "RING: CELL"; x = 0.64; y = 0.48; w = 0.14; h = 0.038; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_cellUI;"; };
        class CloseBtn  : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.64; y = 0.525; w = 0.14; h = 0.038; action = "closeDialog 0;"; };
    };
};

// ---- T3: SkyCell Smartphone (enlarged inner interface, original bezel bg) ----
class BBUS_PHONES_CellT3_Dialog {
    idd = 9300;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1;
            text = "\bbus_phones_main\ui\textures\cell_t3.paa";
            x = 0.22; y = -0.01; w = 0.56; h = 1.02;
        };
        class SkyScreenBg : RscText {
            idc = -1;
            x = 0.29; y = 0.07; w = 0.42; h = 0.86;
            colorBackground[] = {0.03, 0.04, 0.06, 0.98};
        };
        class Header : RscText {
            idc = 9301; text = "SKYCELL | T3";
            x = 0.31; y = 0.088; w = 0.28; h = 0.044;
            sizeEx = 0.038;
            colorText[] = {0.72, 0.94, 0.98, 1};
        };
        class ClockText : RscText {
            idc = 9309; style = 1; text = "00:00";
            x = 0.595; y = 0.088; w = 0.095; h = 0.044;
            sizeEx = 0.038;
            colorText[] = {0.72, 0.94, 0.98, 1};
        };
    };

    class controls {
        class SelfNum : RscText { idc = 9302; text = "NUM: ---"; x = 0.31; y = 0.140; w = 0.38; h = 0.036; sizeEx = 0.034; };
        class StatusText : RscText { idc = 9303; text = "IDLE"; x = 0.31; y = 0.180; w = 0.38; h = 0.036; sizeEx = 0.034; };
        class TargetEdit : RscEdit { idc = 9304; text = ""; x = 0.31; y = 0.224; w = 0.38; h = 0.050; sizeEx = 0.036; };

        class Key1 : BBUS_PHONES_ButtonLight { idc = -1; text = "1"; x = 0.31; y = 0.286; w = 0.120; h = 0.050; action = "['KEY','1'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key2 : BBUS_PHONES_ButtonLight { idc = -1; text = "2"; x = 0.44; y = 0.286; w = 0.120; h = 0.050; action = "['KEY','2'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key3 : BBUS_PHONES_ButtonLight { idc = -1; text = "3"; x = 0.57; y = 0.286; w = 0.120; h = 0.050; action = "['KEY','3'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key4 : BBUS_PHONES_ButtonLight { idc = -1; text = "4"; x = 0.31; y = 0.344; w = 0.120; h = 0.050; action = "['KEY','4'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key5 : BBUS_PHONES_ButtonLight { idc = -1; text = "5"; x = 0.44; y = 0.344; w = 0.120; h = 0.050; action = "['KEY','5'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key6 : BBUS_PHONES_ButtonLight { idc = -1; text = "6"; x = 0.57; y = 0.344; w = 0.120; h = 0.050; action = "['KEY','6'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key7 : BBUS_PHONES_ButtonLight { idc = -1; text = "7"; x = 0.31; y = 0.402; w = 0.120; h = 0.050; action = "['KEY','7'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key8 : BBUS_PHONES_ButtonLight { idc = -1; text = "8"; x = 0.44; y = 0.402; w = 0.120; h = 0.050; action = "['KEY','8'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key9 : BBUS_PHONES_ButtonLight { idc = -1; text = "9"; x = 0.57; y = 0.402; w = 0.120; h = 0.050; action = "['KEY','9'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyStar : BBUS_PHONES_ButtonLight { idc = -1; text = "*"; x = 0.31; y = 0.460; w = 0.120; h = 0.050; action = "['KEY','*'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key0 : BBUS_PHONES_ButtonLight { idc = -1; text = "0"; x = 0.44; y = 0.460; w = 0.120; h = 0.050; action = "['KEY','0'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyHash : BBUS_PHONES_ButtonLight { idc = -1; text = "#"; x = 0.57; y = 0.460; w = 0.120; h = 0.050; action = "['KEY','#'] call BBUS_PHONES_fnc_cellUI;"; };

        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.31; y = 0.520; w = 0.120; h = 0.050; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9304] call BBUS_PHONES_fnc_cellUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANS"; x = 0.44; y = 0.520; w = 0.120; h = 0.050; action = "['ANSWER'] call BBUS_PHONES_fnc_cellUI;"; };
        class EndBtn : RscButton { idc = -1; text = "END"; x = 0.57; y = 0.520; w = 0.120; h = 0.050; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_cellUI;"; };

        class DndBtn : BBUS_PHONES_ButtonLight { idc = 9305; text = "DND: OFF"; x = 0.31; y = 0.580; w = 0.184; h = 0.042; action = "['TOGGLE_DND'] call BBUS_PHONES_fnc_cellUI;"; };
        class VibBtn : BBUS_PHONES_ButtonLight { idc = 9306; text = "VIB: OFF"; x = 0.506; y = 0.580; w = 0.184; h = 0.042; action = "['TOGGLE_VIBRATE'] call BBUS_PHONES_fnc_cellUI;"; };
        class ClearBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLR"; x = 0.31; y = 0.628; w = 0.184; h = 0.042; action = "['CLEAR'] call BBUS_PHONES_fnc_cellUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9307; text = "SPEAKER: OFF"; x = 0.506; y = 0.628; w = 0.184; h = 0.042; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_cellUI;"; };
        class MsgAppBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "MESSAGES"; x = 0.31; y = 0.676; w = 0.184; h = 0.042; action = "['OPEN', 'cell'] call BBUS_PHONES_fnc_msgUI;"; };
        class ConfigBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CONFIG"; x = 0.506; y = 0.676; w = 0.184; h = 0.042; action = "['OPEN_CONFIG'] call BBUS_PHONES_fnc_cellUI;"; };
        class CallHistBox : RscText { idc = 9308; style = 16; text = "(none)"; x = 0.31; y = 0.726; w = 0.38; h = 0.094; sizeEx = 0.030; colorBackground[] = {0.02,0.03,0.04,0.88}; };
        class RingBtn : BBUS_PHONES_ButtonLight { idc = 9310; text = "RING: CELL"; x = 0.31; y = 0.828; w = 0.38; h = 0.042; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_cellUI;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "HOME / CLOSE"; x = 0.31; y = 0.876; w = 0.38; h = 0.042; action = "closeDialog 0;"; };
    };
};

// ---- T4: Tekniko Flagship (edge-to-edge full-screen blue glass) ----
class BBUS_PHONES_CellT4_Dialog {
    idd = 9300;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone; playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class PhoneBg : RscPicture {
            idc = -1;
            text = "\bbus_phones_main\ui\textures\cell_t4.paa";
            x = 0.25; y = 0.02; w = 0.50; h = 0.96;
        };
        class GlassDim : RscText {
            idc = -1;
            x = 0.355; y = 0.095; w = 0.29; h = 0.805;
            colorBackground[] = {0.02, 0.05, 0.10, 0.76};
        };
        class Header : RscText {
            idc = 9301; text = "TEKNIKO | T4";
            x = 0.365; y = 0.11; w = 0.195; h = 0.038;
            colorText[] = {0.92, 0.97, 1, 1};
        };
        class ClockText : RscText {
            idc = 9309; style = 1; text = "00:00";
            x = 0.562; y = 0.11; w = 0.073; h = 0.038;
            colorText[] = {0.92, 0.97, 1, 1};
        };
    };

    class controls {
        class SelfNum : RscText { idc = 9302; text = "NUM: ---"; x = 0.365; y = 0.155; w = 0.27; h = 0.032; };
        class StatusText : RscText { idc = 9303; text = "IDLE"; x = 0.365; y = 0.192; w = 0.27; h = 0.032; colorText[] = {0.8,0.95,1,1}; };
        class TargetEdit : RscEdit { idc = 9304; text = ""; x = 0.365; y = 0.235; w = 0.27; h = 0.044; };

        class Key1 : BBUS_PHONES_ButtonLight { idc = -1; text = "1"; x = 0.365; y = 0.29; w = 0.086; h = 0.046; action = "['KEY','1'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key2 : BBUS_PHONES_ButtonLight { idc = -1; text = "2"; x = 0.457; y = 0.29; w = 0.086; h = 0.046; action = "['KEY','2'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key3 : BBUS_PHONES_ButtonLight { idc = -1; text = "3"; x = 0.549; y = 0.29; w = 0.086; h = 0.046; action = "['KEY','3'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key4 : BBUS_PHONES_ButtonLight { idc = -1; text = "4"; x = 0.365; y = 0.342; w = 0.086; h = 0.046; action = "['KEY','4'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key5 : BBUS_PHONES_ButtonLight { idc = -1; text = "5"; x = 0.457; y = 0.342; w = 0.086; h = 0.046; action = "['KEY','5'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key6 : BBUS_PHONES_ButtonLight { idc = -1; text = "6"; x = 0.549; y = 0.342; w = 0.086; h = 0.046; action = "['KEY','6'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key7 : BBUS_PHONES_ButtonLight { idc = -1; text = "7"; x = 0.365; y = 0.394; w = 0.086; h = 0.046; action = "['KEY','7'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key8 : BBUS_PHONES_ButtonLight { idc = -1; text = "8"; x = 0.457; y = 0.394; w = 0.086; h = 0.046; action = "['KEY','8'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key9 : BBUS_PHONES_ButtonLight { idc = -1; text = "9"; x = 0.549; y = 0.394; w = 0.086; h = 0.046; action = "['KEY','9'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyStar : BBUS_PHONES_ButtonLight { idc = -1; text = "*"; x = 0.365; y = 0.446; w = 0.086; h = 0.046; action = "['KEY','*'] call BBUS_PHONES_fnc_cellUI;"; };
        class Key0 : BBUS_PHONES_ButtonLight { idc = -1; text = "0"; x = 0.457; y = 0.446; w = 0.086; h = 0.046; action = "['KEY','0'] call BBUS_PHONES_fnc_cellUI;"; };
        class KeyHash : BBUS_PHONES_ButtonLight { idc = -1; text = "#"; x = 0.549; y = 0.446; w = 0.086; h = 0.046; action = "['KEY','#'] call BBUS_PHONES_fnc_cellUI;"; };

        class CallBtn : RscButton { idc = -1; text = "CALL"; x = 0.365; y = 0.502; w = 0.086; h = 0.046; colorBackground[] = {0.10,0.42,0.16,0.95}; action = "['DIAL', ctrlText 9304] call BBUS_PHONES_fnc_cellUI;"; };
        class AnswerBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "ANSWER"; x = 0.457; y = 0.502; w = 0.086; h = 0.046; action = "['ANSWER'] call BBUS_PHONES_fnc_cellUI;"; };
        class EndBtn : RscButton { idc = -1; text = "END"; x = 0.549; y = 0.502; w = 0.086; h = 0.046; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['HANGUP'] call BBUS_PHONES_fnc_cellUI;"; };

        class DndBtn : BBUS_PHONES_ButtonLight { idc = 9305; text = "DND: OFF"; x = 0.365; y = 0.558; w = 0.132; h = 0.04; action = "['TOGGLE_DND'] call BBUS_PHONES_fnc_cellUI;"; };
        class VibBtn : BBUS_PHONES_ButtonLight { idc = 9306; text = "VIB: OFF"; x = 0.503; y = 0.558; w = 0.132; h = 0.04; action = "['TOGGLE_VIBRATE'] call BBUS_PHONES_fnc_cellUI;"; };
        class ClearBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLR"; x = 0.365; y = 0.605; w = 0.132; h = 0.04; action = "['CLEAR'] call BBUS_PHONES_fnc_cellUI;"; };
        class SpeakerBtn : BBUS_PHONES_ButtonLight { idc = 9307; text = "SPEAKER: OFF"; x = 0.503; y = 0.605; w = 0.132; h = 0.04; action = "['TOGGLE_SPEAKER'] call BBUS_PHONES_fnc_cellUI;"; };
        class MsgAppBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SMTP / SMS"; x = 0.365; y = 0.652; w = 0.132; h = 0.042; action = "['OPEN', 'cell'] call BBUS_PHONES_fnc_msgUI;"; };
        class ConfigBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CONFIG"; x = 0.503; y = 0.652; w = 0.132; h = 0.042; action = "['OPEN_CONFIG'] call BBUS_PHONES_fnc_cellUI;"; };
        class CallHistBox : RscText { idc = 9308; style = 16; text = "(none)"; x = 0.365; y = 0.704; w = 0.27; h = 0.084; sizeEx = 0.026; colorBackground[] = {0.02,0.04,0.07,0.82}; };
        class RingBtn : BBUS_PHONES_ButtonLight { idc = 9310; text = "RING: CELL"; x = 0.365; y = 0.794; w = 0.27; h = 0.040; action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_cellUI;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.365; y = 0.84; w = 0.27; h = 0.042; action = "closeDialog 0;"; };
    };
};

// Small Cell Network Config popup (9350)
class BBUS_PHONES_CellConfig_Dialog {
    idd = 9350;
    movingEnable = 1;
    enableSimulation = 1;

    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.38; y = 0.34; w = 0.24; h = 0.22; colorBackground[] = {0.07,0.08,0.09,0.96}; };
        class Title : RscText { idc = -1; text = "CELL NETWORK ID"; x = 0.39; y = 0.355; w = 0.22; h = 0.04; };
    };
    class controls {
        class NetEdit : RscEdit { idc = 9351; text = "5G-Netpek"; x = 0.39; y = 0.405; w = 0.22; h = 0.05; };
        class ApplyBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "APPLY"; x = 0.39; y = 0.475; w = 0.105; h = 0.045; action = "['APPLY_CONFIG', ctrlText 9351] call BBUS_PHONES_fnc_cellUI;"; };
        class CancelBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CANCEL"; x = 0.505; y = 0.475; w = 0.105; h = 0.045; action = "closeDialog 0; ['OPEN'] call BBUS_PHONES_fnc_cellUI;"; };
    };
};

// Message App Dialog (9400) — Scrollable inbox, Delete, scrollable body viewer, bigger SMTP draft box
class BBUS_PHONES_MsgApp_Dialog {
    idd = 9400;
    movingEnable = 1;
    enableSimulation = 1;

    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.25; y = 0.12; w = 0.50; h = 0.74; colorBackground[] = {0.05,0.06,0.07,0.96}; };
        class Title : RscText { idc = 9401; text = "MESSAGES"; x = 0.265; y = 0.132; w = 0.47; h = 0.04; };
        class InboxLbl : RscText { idc = -1; text = "INBOX / SENT (SCROLL TO BROWSE):"; x = 0.265; y = 0.175; w = 0.33; h = 0.028; sizeEx = 0.026; colorText[] = {0.78,0.86,0.92,1}; };
        class ActiveLbl : RscText { idc = -1; text = "ACTIVE MESSAGE:"; x = 0.265; y = 0.382; w = 0.47; h = 0.028; sizeEx = 0.026; colorText[] = {0.78,0.86,0.92,1}; };
    };
    class controls {
        class MsgList : RscListBox {
            idc = 9402;
            x = 0.265; y = 0.205; w = 0.37; h = 0.17;
            onLBSelChanged = "['READ', _this select 1] call BBUS_PHONES_fnc_msgUI;";
        };
        class DeleteBtn : RscButton {
            idc = 9406; text = "DELETE";
            x = 0.642; y = 0.205; w = 0.093; h = 0.05;
            colorBackground[] = {0.50,0.12,0.12,0.95};
            action = "['DELETE', lbCurSel 9402] call BBUS_PHONES_fnc_msgUI;";
        };
        class ReplyBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "REPLY";
            x = 0.642; y = 0.265; w = 0.093; h = 0.05;
            action = "['REPLY'] call BBUS_PHONES_fnc_msgUI;";
        };
        class NewBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "NEW";
            x = 0.642; y = 0.325; w = 0.093; h = 0.05;
            action = "['DRAFT'] call BBUS_PHONES_fnc_msgUI;";
        };

        // Scrollable active SMS / SMTP viewer
        class BodyScrollGroup : RscControlsGroup {
            idc = 9408;
            x = 0.265; y = 0.412; w = 0.47; h = 0.145;
            class Controls {
                class BodyView : RscText {
                    idc = 9403;
                    style = 16;
                    text = "Select a message or draft a new one.";
                    x = 0; y = 0; w = 0.45; h = 0.55;
                    sizeEx = 0.032;
                    colorBackground[] = {0.02,0.03,0.04,0.90};
                };
            };
        };

        class ToEdit : RscEdit {
            idc = 9404; text = "";
            tooltip = "Recipient Number / Sat ID";
            x = 0.265; y = 0.57; w = 0.15; h = 0.045;
        };
        // Dynamically resized taller when SMTP (_tier >= 4) is supported!
        class DraftEdit : RscEdit {
            idc = 9405; style = 16; text = "";
            tooltip = "Message text...";
            x = 0.425; y = 0.57; w = 0.31; h = 0.065;
        };
        class SendBtn : RscButton {
            idc = 9407; text = "SEND MESSAGE";
            x = 0.265; y = 0.725; w = 0.23; h = 0.048;
            colorBackground[] = {0.10,0.42,0.16,0.95};
            action = "['SEND', ctrlText 9404, ctrlText 9405] call BBUS_PHONES_fnc_msgUI;";
        };
        class BackBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "BACK TO PHONE";
            x = 0.505; y = 0.725; w = 0.23; h = 0.048;
            action = "['BACK'] call BBUS_PHONES_fnc_msgUI;";
        };
    };
};
