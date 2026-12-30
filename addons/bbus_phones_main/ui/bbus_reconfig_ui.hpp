// Reconfigure dialog for Cell Centres, Cell Towers, Satellite Relays, PBX, Modems, VDSL Providers, Jammers & Object Phones.
// IDC: 9201 = Title, 9202 = Address/ID/Range, 9203 = Secondary Label, 9204 = Secondary Edit, 9205 = Power ON chk, 9206 = Power ON lbl, 9207 = Wiretapped chk, 9208 = Wiretapped lbl, 9209 = Ringtone lbl, 9210 = Ringtone combo, 9211 = Custom Ringtone edit
class RscCombo;
class BBUS_PHONES_Reconfig_Dialog {
    idd = 9200;
    movingEnable = 1;
    enableSimulation = 1;

    class controlsBackground {
        class Bg : RscText {
            idc = -1;
            x = 0.38; y = 0.22; w = 0.24; h = 0.58;
            colorBackground[] = {0.08, 0.09, 0.10, 0.94};
        };
        class Title : RscText {
            idc = 9201;
            text = "RECONFIGURE DEVICE";
            x = 0.39; y = 0.255; w = 0.22; h = 0.04;
            colorText[] = {0.85, 0.92, 0.98, 1};
        };
    };

    class controls {
        class AddrEdit : RscEdit {
            idc = 9202;
            text = "5G-Netpek";
            tooltip = "Network ID / Relay ID / PBX ID / Jammer Range";
            x = 0.39; y = 0.305; w = 0.22; h = 0.045;
        };
        class RangeLabel : RscText {
            idc = 9203;
            text = "MAX RANGE M (0 = UNLIMITED):";
            x = 0.39; y = 0.360; w = 0.22; h = 0.03;
        };
        class RangeEdit : RscEdit {
            idc = 9204;
            text = "0";
            tooltip = "Range in meters (Sat Relay 0 = unlimited; Jammer T1 max 500m, T2 max 1500m)";
            x = 0.39; y = 0.395; w = 0.22; h = 0.045;
        };
        class PowerChk : RscCheckBox {
            idc = 9205;
            x = 0.39; y = 0.450; w = 0.03; h = 0.035;
        };
        class PowerLbl : RscText {
            idc = 9206;
            text = "POWER ON";
            x = 0.425; y = 0.450; w = 0.18; h = 0.035;
        };
        class TapChk : RscCheckBox {
            idc = 9207;
            x = 0.39; y = 0.495; w = 0.03; h = 0.035;
        };
        class TapLbl : RscText {
            idc = 9208;
            text = "WIRETAPPED?";
            x = 0.425; y = 0.495; w = 0.18; h = 0.035;
        };
        class RingLbl : RscText {
            idc = 9209;
            text = "RINGTONE (CUSTOM CLASS BELOW):";
            x = 0.39; y = 0.540; w = 0.22; h = 0.028;
        };
        class RingCombo : RscCombo {
            idc = 9210;
            x = 0.39; y = 0.572; w = 0.22; h = 0.040;
            colorBackground[] = {0.14, 0.15, 0.17, 1};
            colorText[] = {0.92, 0.94, 0.96, 1};
        };
        class RingCustomEdit : RscEdit {
            idc = 9211;
            text = "";
            tooltip = "Custom CfgSounds classname (used when Ringtone is set to CUSTOM)";
            x = 0.39; y = 0.620; w = 0.22; h = 0.042;
        };
        class LockChk : RscCheckBox {
            idc = 9212;
            x = 0.39; y = 0.670; w = 0.03; h = 0.035;
        };
        class LockLbl : RscText {
            idc = 9213;
            text = "LOCKED (READ-ONLY)";
            x = 0.425; y = 0.670; w = 0.18; h = 0.035;
        };
        class ApplyBtn : BBUS_PHONES_ButtonLight {
            idc = -1;
            text = "APPLY";
            x = 0.39; y = 0.720; w = 0.105; h = 0.045;
            action = "['APPLY', ctrlText 9202, ctrlText 9204, cbChecked (findDisplay 9200 displayCtrl 9205), cbChecked (findDisplay 9200 displayCtrl 9207), lbCurSel 9210, ctrlText 9211, cbChecked (findDisplay 9200 displayCtrl 9212)] call BBUS_PHONES_fnc_reconfigUI;";
        };
        class CancelBtn : BBUS_PHONES_ButtonLight {
            idc = -1;
            text = "CANCEL";
            x = 0.505; y = 0.720; w = 0.105; h = 0.045;
            action = "closeDialog 0;";
        };
    };
};
