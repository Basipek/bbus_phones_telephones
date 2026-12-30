// Street Payphone Simple Dial UI (idd 9800) & Cell Centre View Devices Dialog (idd 9850)
class BBUS_PHONES_Payphone_Dialog {
    idd = 9800;
    movingEnable = 1;
    enableSimulation = 1;

    class controlsBackground {
        class Bg : RscText {
            idc = -1;
            x = 0.37; y = 0.28; w = 0.26; h = 0.34;
            colorBackground[] = {0.06, 0.07, 0.06, 0.96};
        };
        class Title : RscText {
            idc = 9801;
            text = "PAYPHONE (FREE)";
            x = 0.385; y = 0.295; w = 0.23; h = 0.04;
            colorText[] = {0.95, 0.88, 0.55, 1};
        };
    };

    class controls {
        class StatusLbl : RscText {
            idc = 9802;
            text = "ENDED";
            x = 0.385; y = 0.34; w = 0.23; h = 0.038;
            colorText[] = {0.78, 0.96, 0.80, 1};
        };
        class TargetEdit : RscEdit {
            idc = 9803;
            text = "";
            tooltip = "Number to call";
            x = 0.385; y = 0.39; w = 0.23; h = 0.046;
        };
        class CallBtn : RscButton {
            idc = -1; text = "CALL";
            x = 0.385; y = 0.452; w = 0.11; h = 0.046;
            colorBackground[] = {0.10, 0.42, 0.16, 0.95};
            action = "['DIAL', ctrlText 9803] call BBUS_PHONES_fnc_payphoneUI;";
        };
        class EndBtn : RscButton {
            idc = -1; text = "END";
            x = 0.505; y = 0.452; w = 0.11; h = 0.046;
            colorBackground[] = {0.50, 0.12, 0.12, 0.95};
            action = "['HANGUP'] call BBUS_PHONES_fnc_payphoneUI;";
        };
        class AnswerBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "ANSWER";
            x = 0.385; y = 0.51; w = 0.11; h = 0.044;
            action = "['ANSWER'] call BBUS_PHONES_fnc_payphoneUI;";
        };
        class CloseBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "CLOSE";
            x = 0.505; y = 0.51; w = 0.11; h = 0.044;
            action = "closeDialog 0;";
        };
    };
};

class BBUS_PHONES_Devices_Dialog {
    idd = 9850;
    movingEnable = 1;
    enableSimulation = 1;

    class controlsBackground {
        class Bg : RscText {
            idc = -1;
            x = 0.22; y = 0.12; w = 0.56; h = 0.76;
            colorBackground[] = {0.05, 0.06, 0.07, 0.96};
        };
        class Title : RscText {
            idc = 9851;
            text = "CONNECTED CELL DEVICES";
            x = 0.24; y = 0.14; w = 0.52; h = 0.04;
            colorText[] = {0.72, 0.92, 0.98, 1};
        };
    };

    class controls {
        class DevList : RscListBox {
            idc = 9852;
            x = 0.24; y = 0.19; w = 0.52; h = 0.60;
        };
        class CloseBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "CLOSE";
            x = 0.24; y = 0.805; w = 0.52; h = 0.048;
            action = "closeDialog 0;";
        };
    };
};
