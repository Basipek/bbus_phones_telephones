// Unified SIGINT Listener Active Calls UI (idd 9750)
class BBUS_PHONES_Listener_Dialog {
    idd = 9750;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP_LISTEN'] call BBUS_PHONES_fnc_listenerUI;";

    class controlsBackground {
        class Bg : RscText {
            idc = -1;
            x = 0.26; y = 0.16; w = 0.48; h = 0.66;
            colorBackground[] = {0.04, 0.06, 0.07, 0.96};
        };
        class Title : RscText {
            idc = 9751;
            text = "LISTENER — ACTIVE SIGNALS";
            x = 0.275; y = 0.175; w = 0.45; h = 0.04;
            colorText[] = {0.45, 0.90, 1.0, 1};
        };
        class StatusLbl : RscText {
            idc = 9753;
            text = "NOT LISTENING";
            x = 0.275; y = 0.22; w = 0.45; h = 0.032;
            colorText[] = {0.95, 0.85, 0.45, 1};
        };
    };

    class controls {
        class CallsList : RscListBox {
            idc = 9752;
            x = 0.275; y = 0.26; w = 0.45; h = 0.42;
        };
        class ListenBtn : RscButton {
            idc = 9754;
            text = "LISTEN";
            x = 0.275; y = 0.695; w = 0.15; h = 0.048;
            colorBackground[] = {0.10, 0.42, 0.16, 0.95};
            action = "['LISTEN', lbCurSel 9752] call BBUS_PHONES_fnc_listenerUI;";
        };
        class StopBtn : RscButton {
            idc = 9755;
            text = "STOP";
            x = 0.435; y = 0.695; w = 0.10; h = 0.048;
            colorBackground[] = {0.50, 0.12, 0.12, 0.95};
            action = "['STOP_LISTEN'] call BBUS_PHONES_fnc_listenerUI;";
        };
        class RefreshBtn : BBUS_PHONES_ButtonLight {
            idc = 9756;
            text = "REFRESH";
            x = 0.545; y = 0.695; w = 0.09; h = 0.048;
            action = "['REFRESH'] call BBUS_PHONES_fnc_listenerUI;";
        };
        class CloseBtn : BBUS_PHONES_ButtonLight {
            idc = -1;
            text = "CLOSE";
            x = 0.645; y = 0.695; w = 0.08; h = 0.048;
            action = "closeDialog 0;";
        };
    };
};
