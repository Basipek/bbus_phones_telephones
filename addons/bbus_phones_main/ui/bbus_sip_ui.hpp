// Unified SIP / Analogue Desk Phone UI (idd 9600) — Fanvil-inspired matte charcoal desk console
class BBUS_PHONES_SipPhone_Dialog {
    idd = 9600;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "['STOP'] call BBUS_PHONES_fnc_previewRingtone;";

    class controlsBackground {
        // Outer matte charcoal chassis (#282a2d)
        class Bg : RscText {
            idc = -1;
            x = 0.24; y = 0.08; w = 0.52; h = 0.82;
            colorBackground[] = {0.157, 0.165, 0.176, 0.98};
        };
        // Bottom bevel lip (#18191b)
        class BgLip : RscText {
            idc = -1;
            x = 0.24; y = 0.892; w = 0.52; h = 0.012;
            colorBackground[] = {0.094, 0.098, 0.106, 1};
        };
        // Brand / model header
        class Title : RscText {
            idc = 9601;
            text = "BBUS-SIP | T2";
            x = 0.258; y = 0.094; w = 0.27; h = 0.034;
            colorText[] = {0.82, 0.84, 0.86, 1};
            sizeEx = 0.034;
        };
        // Hardware status LED bar (green=reg, yellow=hold, red=in-call, grey=unreg)
        class LedBar : RscText {
            idc = 9648;
            x = 0.595; y = 0.103; w = 0.045; h = 0.016;
            colorBackground[] = {0.26, 0.26, 0.26, 1};
        };
        class ClockText : RscText {
            idc = 9647;
            style = 1; // right aligned
            text = "00:00";
            x = 0.648; y = 0.094; w = 0.094; h = 0.034;
            colorText[] = {0.65, 0.98, 0.78, 1};
            sizeEx = 0.034;
        };
        // LCD Bezel (#151719) — only visible on DIAL tab (toggled via ctrlShow)
        class LcdBezel : RscText {
            idc = 9670;
            x = 0.258; y = 0.184; w = 0.484; h = 0.156;
            colorBackground[] = {0.082, 0.090, 0.098, 1};
        };
        // Light grey-blue LCD screen (#e1e7ec)
        class LcdScreen : RscText {
            idc = 9671;
            x = 0.266; y = 0.192; w = 0.468; h = 0.140;
            colorBackground[] = {0.882, 0.906, 0.925, 1};
        };
    };

    class controls {
        // Tab selector buttons
        class TabNet : BBUS_PHONES_ButtonLight {
            idc = 9602; text = "NETWORK";
            x = 0.258; y = 0.136; w = 0.154; h = 0.036;
            colorBackground[] = {0.220, 0.235, 0.251, 0.98};
            action = "['TAB', 'NETWORK'] call BBUS_PHONES_fnc_sipUI;";
        };
        class TabSip : BBUS_PHONES_ButtonLight {
            idc = 9603; text = "SIP";
            x = 0.422; y = 0.136; w = 0.156; h = 0.036;
            colorBackground[] = {0.220, 0.235, 0.251, 0.98};
            action = "['TAB', 'SIP'] call BBUS_PHONES_fnc_sipUI;";
        };
        class TabDial : BBUS_PHONES_ButtonLight {
            idc = 9604; text = "PHONE";
            x = 0.588; y = 0.136; w = 0.154; h = 0.036;
            colorBackground[] = {0.220, 0.235, 0.251, 0.98};
            action = "['TAB', 'DIAL'] call BBUS_PHONES_fnc_sipUI;";
        };

        // ---- NETWORK PANEL (9610..9615) ----
        class NetUidEdit : RscEdit {
            idc = 9615; style = 128;
            text = "MAC: ---";
            x = 0.258; y = 0.192; w = 0.484; h = 0.034;
            colorText[] = {0.55, 0.95, 0.75, 1};
            colorBackground[] = {0.10, 0.11, 0.12, 0.95};
        };
        class NetConnLbl : RscText {
            idc = 9610;
            text = "CONNECTED MODEM: NONE";
            x = 0.258; y = 0.232; w = 0.484; h = 0.032;
        };
        class NetHintLbl : RscText {
            idc = 9611;
            text = "NEARBY MODEMS / PBXs / ROUTERS (10m WIRED / 20m WI-FI):";
            x = 0.258; y = 0.264; w = 0.484; h = 0.030;
        };
        class NetModemList : RscListBox {
            idc = 9612;
            x = 0.258; y = 0.298; w = 0.484; h = 0.43;
        };
        class NetConfirmBtn : BBUS_PHONES_ButtonLight {
            idc = 9613; text = "CONNECT";
            x = 0.258; y = 0.742; w = 0.120; h = 0.048;
            action = "['CONNECT_MODEM', lbCurSel 9612] call BBUS_PHONES_fnc_sipUI;";
        };
        class NetDisconnectBtn : RscButton {
            idc = 9675; text = "DISCONNECT";
            tooltip = "Disconnect from current modem, router, or PBX";
            x = 0.386; y = 0.742; w = 0.130; h = 0.048;
            colorBackground[] = {0.48, 0.14, 0.14, 0.98};
            action = "['DISCONNECT_MODEM'] call BBUS_PHONES_fnc_sipUI;";
        };
        class NetRefreshBtn : BBUS_PHONES_ButtonLight {
            idc = 9614; text = "REFRESH";
            x = 0.524; y = 0.742; w = 0.105; h = 0.048;
            action = "['REFRESH_MODEMS'] call BBUS_PHONES_fnc_sipUI;";
        };
        class NetRebootBtn : RscButton {
            idc = 9674; text = "REBOOT";
            tooltip = "Restart phone, clear stuck calls/audio & re-register";
            x = 0.637; y = 0.742; w = 0.105; h = 0.048;
            colorBackground[] = {0.55, 0.24, 0.08, 0.98};
            action = "['REBOOT'] call BBUS_PHONES_fnc_sipUI;";
        };

        // ---- SIP PANEL (9620..9626) ----
        class SipStatusLbl : RscText {
            idc = 9620;
            text = "STATUS: NONE";
            x = 0.258; y = 0.205; w = 0.484; h = 0.042;
            colorText[] = {0.95, 0.85, 0.45, 1};
        };
        class SipPbxLbl : RscText {
            idc = 9621; text = "PBX ID (max 10 chars, alphanumeric):";
            x = 0.258; y = 0.268; w = 0.484; h = 0.030;
        };
        class SipPbxEdit : RscEdit {
            idc = 9622; text = "PBX-MAIN";
            x = 0.258; y = 0.304; w = 0.484; h = 0.048;
            colorBackground[] = {0.10, 0.11, 0.12, 0.95};
        };
        class SipExtLbl : RscText {
            idc = 9623; text = "SELF EXTENSION (max 10 chars, alphanumeric):";
            x = 0.258; y = 0.372; w = 0.484; h = 0.030;
        };
        class SipExtEdit : RscEdit {
            idc = 9624; text = "";
            x = 0.258; y = 0.408; w = 0.484; h = 0.048;
            colorBackground[] = {0.10, 0.11, 0.12, 0.95};
        };
        class SipApplyBtn : BBUS_PHONES_ButtonLight {
            idc = 9625; text = "REGISTER SIP";
            x = 0.258; y = 0.482; w = 0.484; h = 0.052;
            action = "['REGISTER_SIP', ctrlText 9622, ctrlText 9624] call BBUS_PHONES_fnc_sipUI;";
        };
        class SipInfoLbl : RscText {
            idc = 9626; style = 16;
            text = "Status values: NONE, REGISTERED, FAILED, NO INTERNET ACCESS.\nConnect a modem (or PBX within 10m wired) in NETWORK first.";
            x = 0.258; y = 0.556; w = 0.484; h = 0.17;
            colorBackground[] = {0.10, 0.11, 0.12, 0.90};
        };

        // ---- PHONE / DIAL PANEL (LCD + Softkeys + Hardware Keys + T9 Pad) ----
        class DialOwnExt : RscText {
            idc = 9630;
            text = "EXT: --- | PBX: ---";
            x = 0.274; y = 0.196; w = 0.452; h = 0.026;
            colorText[] = {0.102, 0.145, 0.173, 1};
            sizeEx = 0.028;
        };
        class DialStatus : RscText {
            idc = 9631;
            style = 2; // centered
            text = "IDLE";
            x = 0.274; y = 0.224; w = 0.452; h = 0.036;
            colorText[] = {0.102, 0.145, 0.173, 1};
            sizeEx = 0.038;
        };
        class DialSubtext : RscText {
            idc = 9649;
            style = 2; // centered
            text = "Enter extension and press CALL or SPEAKER";
            x = 0.274; y = 0.260; w = 0.452; h = 0.026;
            colorText[] = {0.22, 0.29, 0.34, 1};
            sizeEx = 0.025;
        };
        class DialTargetEdit : RscEdit {
            idc = 9632; text = "";
            style = 2; // centered inside LCD
            tooltip = "Target extension or Intercell number";
            x = 0.278; y = 0.289; w = 0.444; h = 0.036;
            colorText[] = {0.06, 0.10, 0.13, 1};
            colorBackground[] = {0.95, 0.97, 0.99, 0.92};
            sizeEx = 0.036;
        };

        // 4 Contextual Softkeys directly below the LCD screen
        class SoftBlindXferBtn : BBUS_PHONES_ButtonLight {
            idc = 9639; text = "BLIND XFER";
            tooltip = "Enter blind transfer mode — then dial extension & press SEND";
            x = 0.258; y = 0.350; w = 0.114; h = 0.038;
            colorBackground[] = {0.24, 0.26, 0.29, 0.98};
            action = "['START_XFER', 'BLIND'] call BBUS_PHONES_fnc_sipUI;";
        };
        class SoftAttXferBtn : BBUS_PHONES_ButtonLight {
            idc = 9638; text = "ATT XFER";
            tooltip = "Hold peer & enter attended transfer mode — then dial extension & press SEND";
            x = 0.381; y = 0.350; w = 0.114; h = 0.038;
            colorBackground[] = {0.24, 0.26, 0.29, 0.98};
            action = "['START_XFER', 'ATTENDED'] call BBUS_PHONES_fnc_sipUI;";
        };
        class SoftHoldBtn : BBUS_PHONES_ButtonLight {
            idc = 9637; text = "HOLD";
            tooltip = "Hold / Resume active call";
            x = 0.505; y = 0.350; w = 0.114; h = 0.038;
            colorBackground[] = {0.24, 0.26, 0.29, 0.98};
            action = "['TOGGLE_HOLD'] call BBUS_PHONES_fnc_sipUI;";
        };
        class SoftAnswerBtn : BBUS_PHONES_ButtonLight {
            idc = 9634; text = "ANSWER";
            tooltip = "Answer incoming call or send transfer";
            x = 0.628; y = 0.350; w = 0.114; h = 0.038;
            colorBackground[] = {0.24, 0.26, 0.29, 0.98};
            action = "['SOFT_ACTION'] call BBUS_PHONES_fnc_sipUI;";
        };

        // ---- Left side: Call controls, history & multi-call switcher ----
        class DialCallBtn : RscButton {
            idc = 9633; text = "CALL";
            x = 0.258; y = 0.402; w = 0.110; h = 0.044;
            colorBackground[] = {0.10, 0.45, 0.18, 0.98};
            action = "['CALL_OR_SEND', ctrlText 9632] call BBUS_PHONES_fnc_sipUI;";
        };
        class DialEndBtn : RscButton {
            idc = 9635; text = "END";
            x = 0.376; y = 0.402; w = 0.110; h = 0.044;
            colorBackground[] = {0.55, 0.14, 0.14, 0.98};
            action = "['HANGUP'] call BBUS_PHONES_fnc_sipUI;";
        };
        class DialSpeakerBtn : BBUS_PHONES_ButtonLight {
            idc = 9636; text = "SPEAKER";
            tooltip = "Start call / Answer incoming / Toggle speakerphone";
            x = 0.258; y = 0.454; w = 0.110; h = 0.040;
            colorBackground[] = {0.220, 0.235, 0.251, 0.98};
            action = "['SPEAKER_BTN'] call BBUS_PHONES_fnc_sipUI;";
        };
        class DialClrBtn : BBUS_PHONES_ButtonLight {
            idc = 9662; text = "CLR";
            x = 0.376; y = 0.454; w = 0.110; h = 0.040;
            colorBackground[] = {0.220, 0.235, 0.251, 0.98};
            action = "['CLR'] call BBUS_PHONES_fnc_sipUI;";
        };
        class DialConfBtn : BBUS_PHONES_ButtonLight {
            idc = 9640; text = "CONF";
            tooltip = "Add target extension into conference call";
            x = 0.258; y = 0.502; w = 0.110; h = 0.040;
            colorBackground[] = {0.220, 0.235, 0.251, 0.98};
            action = "['CONFERENCE', ctrlText 9632] call BBUS_PHONES_fnc_sipUI;";
        };
        class DialRedialBtn : BBUS_PHONES_ButtonLight {
            idc = 9663; text = "REDIAL";
            x = 0.376; y = 0.502; w = 0.110; h = 0.040;
            colorBackground[] = {0.220, 0.235, 0.251, 0.98};
            action = "['REDIAL'] call BBUS_PHONES_fnc_sipUI;";
        };

        class DialHistLbl : RscText {
            idc = 9641; text = "RECENT CALLS:";
            x = 0.258; y = 0.550; w = 0.228; h = 0.024;
            sizeEx = 0.026;
        };
        class DialHistBox : RscText {
            idc = 9642; style = 16; text = "(none)";
            x = 0.258; y = 0.576; w = 0.228; h = 0.105;
            colorBackground[] = {0.10, 0.11, 0.12, 0.92};
            sizeEx = 0.026;
        };
        class DialActiveCallsList : RscListBox {
            idc = 9644;
            tooltip = "Active / ringing calls on this extension";
            x = 0.258; y = 0.690; w = 0.228; h = 0.072;
        };
        class DialSwitchCallBtn : BBUS_PHONES_ButtonLight {
            idc = 9645; text = "SWITCH";
            x = 0.258; y = 0.768; w = 0.110; h = 0.034;
            action = "['SWITCH_CALL', lbCurSel 9644] call BBUS_PHONES_fnc_sipUI;";
        };
        class DialDropCallBtn : RscButton {
            idc = 9646; text = "DROP";
            x = 0.376; y = 0.768; w = 0.110; h = 0.034;
            colorBackground[] = {0.50, 0.12, 0.12, 0.95};
            action = "['DROP_CALL_ID', lbCurSel 9644] call BBUS_PHONES_fnc_sipUI;";
        };

        // ---- Right side: 3x4 T9 Dialpad (Fanvil layout, # dials/sends) ----
        class Pad1 : BBUS_PHONES_ButtonLight { idc = 9650; text = "1"; x = 0.506; y = 0.402; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '1'] call BBUS_PHONES_fnc_sipUI;"; };
        class Pad2 : BBUS_PHONES_ButtonLight { idc = 9651; text = "2"; x = 0.587; y = 0.402; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '2'] call BBUS_PHONES_fnc_sipUI;"; };
        class Pad3 : BBUS_PHONES_ButtonLight { idc = 9652; text = "3"; x = 0.668; y = 0.402; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '3'] call BBUS_PHONES_fnc_sipUI;"; };

        class Pad4 : BBUS_PHONES_ButtonLight { idc = 9653; text = "4"; x = 0.506; y = 0.478; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '4'] call BBUS_PHONES_fnc_sipUI;"; };
        class Pad5 : BBUS_PHONES_ButtonLight { idc = 9654; text = "5"; x = 0.587; y = 0.478; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '5'] call BBUS_PHONES_fnc_sipUI;"; };
        class Pad6 : BBUS_PHONES_ButtonLight { idc = 9655; text = "6"; x = 0.668; y = 0.478; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '6'] call BBUS_PHONES_fnc_sipUI;"; };

        class Pad7 : BBUS_PHONES_ButtonLight { idc = 9656; text = "7"; x = 0.506; y = 0.554; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '7'] call BBUS_PHONES_fnc_sipUI;"; };
        class Pad8 : BBUS_PHONES_ButtonLight { idc = 9657; text = "8"; x = 0.587; y = 0.554; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '8'] call BBUS_PHONES_fnc_sipUI;"; };
        class Pad9 : BBUS_PHONES_ButtonLight { idc = 9658; text = "9"; x = 0.668; y = 0.554; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '9'] call BBUS_PHONES_fnc_sipUI;"; };

        class PadStar : BBUS_PHONES_ButtonLight { idc = 9659; text = "*"; x = 0.506; y = 0.630; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '*'] call BBUS_PHONES_fnc_sipUI;"; };
        class Pad0    : BBUS_PHONES_ButtonLight { idc = 9660; text = "0"; x = 0.587; y = 0.630; w = 0.074; h = 0.068; colorBackground[] = {0.220, 0.235, 0.251, 0.98}; action = "['KEY', '0'] call BBUS_PHONES_fnc_sipUI;"; };
        class PadHash : BBUS_PHONES_ButtonLight { idc = 9661; text = "# / SEND"; tooltip = "Dial / Send transfer"; x = 0.668; y = 0.630; w = 0.074; h = 0.068; colorBackground[] = {0.16, 0.34, 0.22, 0.98}; action = "['CALL_OR_SEND', ctrlText 9632] call BBUS_PHONES_fnc_sipUI;"; };

        // Bottom bar
        class SipSmsBtn : BBUS_PHONES_ButtonLight {
            idc = 9643; text = "SMS / MSG";
            x = 0.506; y = 0.716; w = 0.236; h = 0.040;
            action = "['SMS'] call BBUS_PHONES_fnc_sipUI;";
        };
        class SipRingBtn : BBUS_PHONES_ButtonLight {
            idc = 9672; text = "RING: PBX";
            tooltip = "Cycle ringtone & preview sound";
            x = 0.506; y = 0.764; w = 0.114; h = 0.038;
            action = "['CYCLE_RINGTONE'] call BBUS_PHONES_fnc_sipUI;";
        };
        class SipAutoAnsBtn : BBUS_PHONES_ButtonLight {
            idc = 9676; text = "AUTO: OFF";
            tooltip = "Auto-answer incoming calls in 3s on speaker";
            x = 0.628; y = 0.764; w = 0.114; h = 0.038;
            action = "['TOGGLE_AUTO_ANSWER'] call BBUS_PHONES_fnc_sipUI;";
        };
        class RefreshClkBtn : BBUS_PHONES_ButtonLight {
            idc = 9673; text = "REFRESH CLOCK";
            tooltip = "Refresh clock on UI and 3D phone screen";
            x = 0.258; y = 0.822; w = 0.172; h = 0.048;
            action = "['REFRESH_CLOCK'] call BBUS_PHONES_fnc_sipUI;";
        };
        class CloseBtn : BBUS_PHONES_ButtonLight {
            idc = -1; text = "CLOSE";
            x = 0.440; y = 0.822; w = 0.302; h = 0.048;
            action = "closeDialog 0;";
        };
    };
};
