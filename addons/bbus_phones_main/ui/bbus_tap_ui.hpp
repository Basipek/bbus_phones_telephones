// Tap Receiver UI (idd 9700) — View tapped devices within 50m & listen to active calls
class BBUS_PHONES_TapReceiver_Dialog {
    idd = 9700;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP_LISTEN'] call BBUS_PHONES_fnc_tapUI;";

    class controlsBackground {
        class Bg : RscText {
            idc = -1;
            x = 0.28; y = 0.14; w = 0.44; h = 0.72;
            colorBackground[] = {0.05, 0.06, 0.07, 0.96};
        };
        class Title : RscText {
            idc = -1;
            text = "TAP RECEIVER (50m RANGE)";
            x = 0.295; y = 0.155; w = 0.41; h = 0.04;
            colorText[] = {0.95, 0.78, 0.42, 1};
        };
    };

    class controls {
        class DevLbl : RscText {
            idc = -1;
            text = "TAPPED DEVICES [TYPE - RANGE(m)]:";
            x = 0.295; y = 0.205; w = 0.41; h = 0.03;
        };
        class DevList : RscListBox {
            idc = 9701;
            x = 0.295; y = 0.238; w = 0.41; h = 0.19;
        };
        class CallLbl : RscText {
            idc = -1;
            text = "ACTIVE TAPPED CALLS [NUM<->NUM]:";
            x = 0.295; y = 0.44; w = 0.41; h = 0.03;
        };
        class CallList : RscListBox {
            idc = 9702;
            x = 0.295; y = 0.473; w = 0.41; h = 0.19;
        };
        class StatusLbl : RscText {
            idc = 9703;
            text = "NOT LISTENING";
            x = 0.295; y = 0.672; w = 0.41; h = 0.032;
            colorText[] = {0.72, 0.95, 0.75, 1};
        };
        class ListenBtn : RscButton {
            idc = -1; text = "LISTEN";
            x = 0.295; y = 0.715; w = 0.20; h = 0.044;
            colorBackground[] = {0.10, 0.42, 0.16, 0.95};
            action = "['LISTEN', lbCurSel 9702] call BBUS_PHONES_fnc_tapUI;";
        };
        class StopBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "STOP LISTEN";
            x = 0.505; y = 0.715; w = 0.20; h = 0.044;
            action = "['STOP_LISTEN'] call BBUS_PHONES_fnc_tapUI;";
        };
        class RefreshBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "REFRESH";
            x = 0.295; y = 0.77; w = 0.20; h = 0.044;
            action = "['REFRESH'] call BBUS_PHONES_fnc_tapUI;";
        };
        class CloseBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "CLOSE";
            x = 0.505; y = 0.77; w = 0.20; h = 0.044;
            action = "closeDialog 0;";
        };
    };
};
