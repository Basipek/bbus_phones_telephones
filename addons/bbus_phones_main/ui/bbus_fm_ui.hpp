// FM/AM Radio Tuning Dialog (idd 9900)
class BBUS_PHONES_FmRadio_Dialog {
    idd = 9900;
    movingEnable = 1;
    enableSimulation = 1;
    onUnload = "playSound 'kestrel4500_exit_button_click';";

    class controlsBackground {
        class Bg : RscText { idc = -1; x = 0.37; y = 0.32; w = 0.26; h = 0.28; colorBackground[] = {0.06,0.07,0.08,0.96}; };
        class Title : RscText { idc = 9901; text = "FM/AM RADIO (80.00 - 120.00)"; x = 0.385; y = 0.335; w = 0.23; h = 0.036; colorText[] = {0.95,0.85,0.45,1}; };
    };
    class controls {
        class StatusLbl : RscText { idc = 9902; text = "OFF"; x = 0.385; y = 0.375; w = 0.23; h = 0.03; };
        class FreqEdit : RscEdit { idc = 9903; text = "98.50"; tooltip = "80.00 - 120.00"; x = 0.385; y = 0.412; w = 0.23; h = 0.044; };
        class TuneBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "TUNE & POWER ON"; x = 0.385; y = 0.468; w = 0.23; h = 0.04; action = "['SET', ctrlText 9903] call BBUS_PHONES_fnc_fmRadio;"; };
        class OffBtn : RscButton { idc = -1; text = "POWER OFF"; x = 0.385; y = 0.516; w = 0.11; h = 0.04; colorBackground[] = {0.50,0.12,0.12,0.95}; action = "['OFF'] call BBUS_PHONES_fnc_fmRadio;"; };
        class CloseBtn : BBUS_PHONES_ButtonLight { idc = -1; text = "CLOSE"; x = 0.505; y = 0.516; w = 0.11; h = 0.04; action = "closeDialog 0;"; };
    };
};
