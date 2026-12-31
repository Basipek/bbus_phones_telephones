// Zeus module helper dialogs (idd 9770..9795)
class BBUS_PHONES_ZeusSms_Dialog {
    idd = 9770; movingEnable = 1; enableSimulation = 1;
    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.32; y = 0.24; w = 0.36; h = 0.44; colorBackground[] = {0.06,0.07,0.09,0.97}; };
        class Title : RscText { idc = 9771; text = "ZEUS — SEND SMS"; x = 0.335; y = 0.255; w = 0.33; h = 0.036; colorText[] = {0.5,0.9,1,1}; };
        class SrcLbl : RscText { idc = -1; text = "SENDER ID (ALPHANUMERIC):"; x = 0.335; y = 0.30; w = 0.33; h = 0.028; };
        class DstLbl : RscText { idc = -1; text = "TARGET NUMBER / EXT / SAT:"; x = 0.335; y = 0.375; w = 0.33; h = 0.028; };
        class MsgLbl : RscText { idc = -1; text = "MESSAGE:"; x = 0.335; y = 0.45; w = 0.33; h = 0.028; };
    };
    class controls {
        class SrcEdit : RscEdit { idc = 9772; text = "UNKNOWN"; x = 0.335; y = 0.33; w = 0.33; h = 0.038; };
        class DstEdit : RscEdit { idc = 9773; text = ""; x = 0.335; y = 0.405; w = 0.33; h = 0.038; };
        class MsgEdit : RscEdit { idc = 9774; text = ""; x = 0.335; y = 0.48; w = 0.33; h = 0.09; style = 16; };
        class SendBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SEND SMS"; x = 0.335; y = 0.59; w = 0.16; h = 0.045; action = "['DO_SEND_SMS', ctrlText 9772, ctrlText 9773, ctrlText 9774] call BBUS_PHONES_fnc_zeusModules;"; };
        class CancelBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.505; y = 0.59; w = 0.16; h = 0.045; action = "closeDialog 0;"; };
    };
};

class BBUS_PHONES_ZeusCall_Dialog {
    idd = 9775; movingEnable = 1; enableSimulation = 1;
    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.32; y = 0.24; w = 0.36; h = 0.40; colorBackground[] = {0.06,0.07,0.09,0.97}; };
        class Title : RscText { idc = 9776; text = "ZEUS — PLACE A CALL"; x = 0.335; y = 0.255; w = 0.33; h = 0.036; colorText[] = {0.5,0.95,0.6,1}; };
        class CatLbl : RscText { idc = -1; text = "TARGET TYPE:"; x = 0.335; y = 0.30; w = 0.33; h = 0.028; };
        class SrcLbl : RscText { idc = -1; text = "CALLER ID (BLANK = ANON):"; x = 0.335; y = 0.38; w = 0.33; h = 0.028; };
        class DstLbl : RscText { idc = -1; text = "TARGET NUMBER / EXT / MAC / SAT:"; x = 0.335; y = 0.455; w = 0.33; h = 0.028; };
    };
    class controls {
        class CatCombo : RscCombo { idc = 9777; x = 0.335; y = 0.33; w = 0.33; h = 0.04; colorBackground[] = {0.14,0.15,0.17,1}; colorText[] = {0.95,0.95,0.95,1}; };
        class SrcEdit : RscEdit { idc = 9778; text = "ANON"; x = 0.335; y = 0.41; w = 0.33; h = 0.038; };
        class DstEdit : RscEdit { idc = 9779; text = ""; x = 0.335; y = 0.485; w = 0.33; h = 0.038; };
        class CallBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "PLACE CALL"; x = 0.335; y = 0.55; w = 0.16; h = 0.045; action = "['DO_PLACE_CALL', lbCurSel 9777, ctrlText 9778, ctrlText 9779] call BBUS_PHONES_fnc_zeusModules;"; };
        class CancelBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.505; y = 0.55; w = 0.16; h = 0.045; action = "closeDialog 0;"; };
    };
};

class BBUS_PHONES_ZeusTurnPhone_Dialog {
    idd = 9780; movingEnable = 1; enableSimulation = 1;
    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.31; y = 0.18; w = 0.38; h = 0.58; colorBackground[] = {0.06,0.07,0.09,0.97}; };
        class Title : RscText { idc = -1; text = "ZEUS — TURN OBJECT INTO PHONE"; x = 0.325; y = 0.195; w = 0.35; h = 0.036; colorText[] = {0.9,0.85,0.45,1}; };
        class CatLbl : RscText { idc = -1; text = "CATEGORY (cell / sat / pbx):"; x = 0.325; y = 0.24; w = 0.35; h = 0.026; };
        class NumLbl : RscText { idc = -1; text = "NUMBER / ID / EXT (EMPTY = RANDOM):"; x = 0.325; y = 0.315; w = 0.35; h = 0.026; };
        class TierLbl : RscText { idc = -1; text = "TIER (1-4):"; x = 0.325; y = 0.385; w = 0.16; h = 0.026; };
        class MacLbl : RscText { idc = -1; text = "MAC ID (PBX):"; x = 0.325; y = 0.455; w = 0.17; h = 0.026; };
        class PbxLbl : RscText { idc = -1; text = "PBX ID (PBX):"; x = 0.505; y = 0.455; w = 0.17; h = 0.026; };
        class NetLbl : RscText { idc = -1; text = "NETWORK ID (CELL):"; x = 0.325; y = 0.525; w = 0.17; h = 0.026; };
        class NetObjLbl : RscText { idc = -1; text = "NET OBJ VAR (PBX/MODEM):"; x = 0.505; y = 0.525; w = 0.17; h = 0.026; };
    };
    class controls {
        class CatCombo : RscCombo { idc = 9781; x = 0.325; y = 0.268; w = 0.35; h = 0.038; colorBackground[] = {0.14,0.15,0.17,1}; colorText[] = {0.95,0.95,0.95,1}; };
        class NumEdit : RscEdit { idc = 9782; text = ""; x = 0.325; y = 0.343; w = 0.35; h = 0.036; };
        class TierEdit : RscEdit { idc = 9783; text = "2"; x = 0.325; y = 0.413; w = 0.16; h = 0.036; };
        class ScreenChk : RscCheckBox { idc = 9784; x = 0.505; y = 0.413; w = 0.032; h = 0.036; };
        class ScreenLbl : RscText { idc = -1; text = "HAS SCREEN"; x = 0.542; y = 0.413; w = 0.133; h = 0.036; };
        class MacEdit : RscEdit { idc = 9785; text = ""; x = 0.325; y = 0.483; w = 0.17; h = 0.036; };
        class PbxEdit : RscEdit { idc = 9786; text = "PBX-MAIN"; x = 0.505; y = 0.483; w = 0.17; h = 0.036; };
        class NetEdit : RscEdit { idc = 9787; text = "5G-Netpek"; x = 0.325; y = 0.553; w = 0.17; h = 0.036; };
        class NetObjEdit : RscEdit { idc = 9767; text = ""; x = 0.505; y = 0.553; w = 0.17; h = 0.036; };
        class ApplyBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "APPLY"; x = 0.325; y = 0.61; w = 0.17; h = 0.045; action = "['DO_TURN_PHONE', lbCurSel 9781, ctrlText 9782, ctrlText 9783, cbChecked (findDisplay 9780 displayCtrl 9784), ctrlText 9785, ctrlText 9786, ctrlText 9787, ctrlText 9767] call BBUS_PHONES_fnc_zeusModules;"; };
        class CancelBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.505; y = 0.61; w = 0.17; h = 0.045; action = "closeDialog 0;"; };
    };
};

class BBUS_PHONES_ZeusShowItems_Dialog {
    idd = 9788; movingEnable = 1; enableSimulation = 1;
    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.22; y = 0.18; w = 0.56; h = 0.58; colorBackground[] = {0.06,0.07,0.09,0.97}; };
        class Title : RscText { idc = 9789; text = "ZEUS — ITEM PHONES IN INVENTORY"; x = 0.235; y = 0.195; w = 0.53; h = 0.036; colorText[] = {0.5,0.9,1,1}; };
    };
    class controls {
        class List : RscListBox { idc = 9790; x = 0.235; y = 0.24; w = 0.53; h = 0.42; };
        class EditBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "EDIT SELECTED"; x = 0.235; y = 0.68; w = 0.255; h = 0.045; action = "['OPEN_EDIT_ITEM', lbCurSel 9790] call BBUS_PHONES_fnc_zeusModules;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.51; y = 0.68; w = 0.255; h = 0.045; action = "closeDialog 0;"; };
    };
};

class BBUS_PHONES_ZeusEditItem_Dialog {
    idd = 9791; movingEnable = 1; enableSimulation = 1;
    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.32; y = 0.20; w = 0.36; h = 0.52; colorBackground[] = {0.06,0.07,0.09,0.97}; };
        class Title : RscText { idc = 9792; text = "EDIT ITEM PHONE"; x = 0.335; y = 0.215; w = 0.33; h = 0.036; colorText[] = {0.9,0.85,0.45,1}; };
        class NumLbl : RscText { idc = -1; text = "NUMBER / SAT ID:"; x = 0.335; y = 0.265; w = 0.33; h = 0.026; };
        class NetLbl : RscText { idc = -1; text = "NET ID:"; x = 0.335; y = 0.335; w = 0.33; h = 0.026; };
        class RingLbl : RscText { idc = -1; text = "RINGTONE (OPTIONAL / CUSTOM CLASS):"; x = 0.335; y = 0.405; w = 0.33; h = 0.026; };
        class MsgLbl : RscText { idc = -1; text = "ADD SMS (OPTIONAL):"; x = 0.335; y = 0.475; w = 0.33; h = 0.026; };
    };
    class controls {
        class NumEdit : RscEdit { idc = 9793; text = ""; x = 0.335; y = 0.293; w = 0.33; h = 0.036; };
        class NetEdit : RscEdit { idc = 9794; text = "5G-Netpek"; x = 0.335; y = 0.363; w = 0.33; h = 0.036; };
        class RingCombo : RscCombo { idc = 9766; x = 0.335; y = 0.433; w = 0.16; h = 0.036; colorBackground[] = {0.14,0.15,0.17,1}; colorText[] = {0.95,0.95,0.95,1}; };
        class RingEdit : RscEdit { idc = 9795; text = ""; x = 0.505; y = 0.433; w = 0.16; h = 0.036; };
        class MsgEdit : RscEdit { idc = 9796; text = ""; x = 0.335; y = 0.503; w = 0.33; h = 0.07; style = 16; };
        class SaveBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "SAVE"; x = 0.335; y = 0.60; w = 0.16; h = 0.045; action = "['DO_EDIT_ITEM', ctrlText 9793, ctrlText 9794, ctrlText 9795, ctrlText 9796, lbCurSel 9766] call BBUS_PHONES_fnc_zeusModules;"; };
        class CancelBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.505; y = 0.60; w = 0.16; h = 0.045; action = "closeDialog 0;"; };
    };
};

class BBUS_PHONES_ZeusInjectListener_Dialog {
    idd = 9797; movingEnable = 1; enableSimulation = 1;
    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.32; y = 0.22; w = 0.36; h = 0.50; colorBackground[] = {0.06,0.07,0.09,0.97}; };
        class Title : RscText { idc = 9771; text = "ZEUS — INJECT LISTENER RECORD"; x = 0.335; y = 0.235; w = 0.33; h = 0.036; colorText[] = {0.5,0.9,1,1}; };
        class KindLbl : RscText { idc = -1; text = "RECORD TYPE (SMS / CALL):"; x = 0.335; y = 0.28; w = 0.33; h = 0.026; };
        class FromLbl : RscText { idc = -1; text = "FROM / TO (e.g. 101|102):"; x = 0.335; y = 0.355; w = 0.33; h = 0.026; };
        class BrgLbl : RscText { idc = -1; text = "BEARING (0-359, BLANK = RANDOM):"; x = 0.335; y = 0.43; w = 0.33; h = 0.026; };
        class BodyLbl : RscText { idc = -1; text = "SMS TEXT OR DURATION (sec):"; x = 0.335; y = 0.505; w = 0.33; h = 0.026; };
    };
    class controls {
        class KindCombo : RscCombo { idc = 9798; x = 0.335; y = 0.308; w = 0.33; h = 0.038; colorBackground[] = {0.14,0.15,0.17,1}; colorText[] = {0.95,0.95,0.95,1}; };
        class FromEdit : RscEdit { idc = 9799; text = "UNKNOWN|TARGET"; x = 0.335; y = 0.383; w = 0.33; h = 0.038; };
        class BrgEdit : RscEdit { idc = 9768; text = ""; x = 0.335; y = 0.458; w = 0.33; h = 0.038; };
        class BodyEdit : RscEdit { idc = 9769; text = "Package delivered"; x = 0.335; y = 0.533; w = 0.33; h = 0.07; style = 16; };
        class InjectBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "INJECT"; x = 0.335; y = 0.625; w = 0.16; h = 0.045; action = "['DO_INJECT_LISTENER', lbCurSel 9798, ctrlText 9799, ctrlText 9769, ctrlText 9768] call BBUS_PHONES_fnc_zeusModules;"; };
        class CancelBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.505; y = 0.625; w = 0.16; h = 0.045; action = "closeDialog 0;"; };
    };
};
