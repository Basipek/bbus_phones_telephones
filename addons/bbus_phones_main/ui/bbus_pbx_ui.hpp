// Custom Unified PBX Configuration UI (idd 9940) — NETWORK, PBX, CALLS tabs + Analogue Ext Modal
class BBUS_PHONES_PbxConfig_Dialog {
    idd = 9940;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP_TAP'] call BBUS_PHONES_fnc_pbxUI;";

    class controlsBackground {
        class Bg : RscText {
            idc = -1;
            x = 0.24; y = 0.10; w = 0.52; h = 0.78;
            colorBackground[] = {0.05, 0.06, 0.08, 0.96};
        };
        class Title : RscText {
            idc = 9941;
            text = "UNIFIED PBX CONFIGURATION";
            x = 0.255; y = 0.115; w = 0.49; h = 0.038;
            colorText[] = {0.82, 0.92, 0.98, 1};
        };
    };

    class controls {
        // Tabs
        class TabNet : BBUS_PHONES_ButtonLight {
            idc = 9942; text = "NETWORK";
            x = 0.255; y = 0.16; w = 0.15; h = 0.038;
            action = "['TAB', 'NETWORK'] call BBUS_PHONES_fnc_pbxUI;";
        };
        class TabPbx : BBUS_PHONES_ButtonLight {
            idc = 9943; text = "PBX";
            x = 0.415; y = 0.16; w = 0.15; h = 0.038;
            action = "['TAB', 'PBX'] call BBUS_PHONES_fnc_pbxUI;";
        };
        class TabCalls : BBUS_PHONES_ButtonLight {
            idc = 9944; text = "CALLS";
            x = 0.575; y = 0.16; w = 0.15; h = 0.038;
            action = "['TAB', 'CALLS'] call BBUS_PHONES_fnc_pbxUI;";
        };

        // ---- NETWORK TAB (9950..9957) ----
        class NetUidLbl : RscText {
            idc = 9950; text = "PBX UID: ---";
            x = 0.255; y = 0.21; w = 0.49; h = 0.032;
            colorText[] = {0.55, 0.95, 0.75, 1};
        };
        class NetConnLbl : RscText {
            idc = 9951; text = "CONNECTED: NONE";
            x = 0.255; y = 0.244; w = 0.49; h = 0.032;
        };
        class NetHintLbl : RscText {
            idc = 9952; text = "MODEMS (20m Wi-Fi / Eden Sync / Router Chain):";
            x = 0.255; y = 0.28; w = 0.49; h = 0.028;
        };
        class NetModemList : RscListBox {
            idc = 9953;
            x = 0.255; y = 0.312; w = 0.49; h = 0.30;
        };
        class NetAllowCellChk : RscCheckBox {
            idc = 9954;
            x = 0.255; y = 0.625; w = 0.032; h = 0.036;
            onCheckedChanged = "['TOGGLE_CELL', (_this # 1) == 1] call BBUS_PHONES_fnc_pbxUI;";
        };
        class NetAllowCellLbl : RscText {
            idc = 9955;
            text = "Allow Cell calls to UID (5G Modem only — rings ext 's')";
            x = 0.292; y = 0.625; w = 0.453; h = 0.036;
        };
        class NetConnectBtn : BBUS_PHONES_ButtonLight {
            idc = 9956; text = "CONNECT MODEM";
            x = 0.255; y = 0.675; w = 0.200; h = 0.045;
            action = "['CONNECT_MODEM', lbCurSel 9953] call BBUS_PHONES_fnc_pbxUI;";
        };
        class NetDisconnectBtn : RscButton {
            idc = 9958; text = "DISCONNECT";
            tooltip = "Disconnect PBX from current modem";
            x = 0.465; y = 0.675; w = 0.145; h = 0.045;
            colorBackground[] = {0.48, 0.14, 0.14, 0.98};
            action = "['DISCONNECT_MODEM'] call BBUS_PHONES_fnc_pbxUI;";
        };
        class NetRefreshBtn : BBUS_PHONES_ButtonLight {
            idc = 9957; text = "REFRESH";
            x = 0.620; y = 0.675; w = 0.125; h = 0.045;
            action = "['REFRESH_NET'] call BBUS_PHONES_fnc_pbxUI;";
        };

        // ---- PBX TAB (9960..9965) ----
        class PbxIdLbl : RscText {
            idc = 9960; text = "PBX ID:";
            x = 0.255; y = 0.215; w = 0.09; h = 0.04;
        };
        class PbxIdEdit : RscEdit {
            idc = 9961; text = "PBX-MAIN";
            x = 0.345; y = 0.215; w = 0.25; h = 0.04;
        };
        class PbxIdSaveBtn : BBUS_PHONES_ButtonLight {
            idc = 9962; text = "SAVE ID";
            x = 0.605; y = 0.215; w = 0.14; h = 0.04;
            action = "['SAVE_PBX_ID', ctrlText 9961] call BBUS_PHONES_fnc_pbxUI;";
        };
        class PbxDevLbl : RscText {
            idc = 9963; text = "CONNECTED DEVICES [Ext - Type - Tier - Link]:";
            x = 0.255; y = 0.27; w = 0.49; h = 0.03;
        };
        class PbxDevList : RscListBox {
            idc = 9964;
            x = 0.255; y = 0.305; w = 0.49; h = 0.36;
            onLBDblClick = "['OPEN_EXT_MODAL', lbCurSel 9964] call BBUS_PHONES_fnc_pbxUI;";
        };
        class PbxEditExtBtn : BBUS_PHONES_ButtonLight {
            idc = 9965; text = "SET ANALOGUE EXT";
            x = 0.255; y = 0.68; w = 0.26; h = 0.042;
            action = "['OPEN_EXT_MODAL', lbCurSel 9964] call BBUS_PHONES_fnc_pbxUI;";
        };

        // ---- CALLS TAB (9970..9976) ----
        class CallsLbl : RscText {
            idc = 9970; text = "ACTIVE CALLS ON THIS PBX:";
            x = 0.255; y = 0.215; w = 0.49; h = 0.03;
        };
        class CallsList : RscListBox {
            idc = 9971;
            x = 0.255; y = 0.25; w = 0.49; h = 0.32;
        };
        class CallsStatusLbl : RscText {
            idc = 9972; text = "";
            x = 0.255; y = 0.58; w = 0.49; h = 0.032;
            colorText[] = {0.95, 0.85, 0.45, 1};
        };
        class CallsTapBtn : RscButton {
            idc = 9973; text = "TAP IN";
            x = 0.255; y = 0.62; w = 0.155; h = 0.042;
            colorBackground[] = {0.10, 0.42, 0.16, 0.95};
            action = "['TAP_CALL', lbCurSel 9971] call BBUS_PHONES_fnc_pbxUI;";
        };
        class CallsStopBtn : RscButton {
            idc = 9974; text = "STOP CALL";
            x = 0.42; y = 0.62; w = 0.155; h = 0.042;
            colorBackground[] = {0.55, 0.14, 0.14, 0.95};
            action = "['STOP_CALL', lbCurSel 9971] call BBUS_PHONES_fnc_pbxUI;";
        };
        class CallsXferEdit : RscEdit {
            idc = 9975; text = "";
            tooltip = "Target Extension or External Number to ring for caller";
            x = 0.255; y = 0.675; w = 0.32; h = 0.042;
        };
        class CallsXferBtn : BBUS_PHONES_ButtonLight {
            idc = 9976; text = "XFER CALLER ->";
            x = 0.585; y = 0.675; w = 0.16; h = 0.042;
            action = "['XFER_CALL', lbCurSel 9971, ctrlText 9975] call BBUS_PHONES_fnc_pbxUI;";
        };

        // ---- ANALOGUE EXT MODAL OVERLAY (9990..9994) ----
        class ModalBg : RscText {
            idc = 9990;
            x = 0.34; y = 0.36; w = 0.32; h = 0.20;
            colorBackground[] = {0.02, 0.03, 0.04, 0.98};
        };
        class ModalLbl : RscText {
            idc = 9991; text = "SET ANALOGUE EXTENSION:";
            x = 0.355; y = 0.38; w = 0.29; h = 0.035;
        };
        class ModalEdit : RscEdit {
            idc = 9992; text = "";
            x = 0.355; y = 0.422; w = 0.29; h = 0.042;
        };
        class ModalSave : RscButton {
            idc = 9993; text = "SAVE";
            x = 0.355; y = 0.482; w = 0.135; h = 0.042;
            colorBackground[] = {0.10, 0.42, 0.16, 0.95};
            action = "['SAVE_ANALOGUE_EXT', ctrlText 9992] call BBUS_PHONES_fnc_pbxUI;";
        };
        class ModalCancel : BBUS_PHONES_ButtonLight {
            idc = 9994; text = "CANCEL";
            x = 0.51; y = 0.482; w = 0.135; h = 0.042;
            action = "['CLOSE_EXT_MODAL'] call BBUS_PHONES_fnc_pbxUI;";
        };

        class CloseBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "CLOSE";
            x = 0.255; y = 0.805; w = 0.49; h = 0.045;
            action = "closeDialog 0;";
        };
    };
};
