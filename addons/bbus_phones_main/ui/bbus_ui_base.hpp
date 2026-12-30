class RscControlsGroup;
// Shared UI base classes
class RscText;
class RscEdit;
class RscButton;
class RscListBox;
class RscCheckBox;

// Dark gray button style used for all non-CALL / non-END buttons
class BBUS_PHONES_ButtonLight : RscButton {
    colorText[] = {0.93, 0.93, 0.93, 1};
    colorBackground[] = {0.18, 0.19, 0.21, 0.96};
    colorBackgroundActive[] = {0.28, 0.30, 0.33, 1};
    colorFocused[] = {0.24, 0.26, 0.29, 1};
    colorDisabled[] = {0.45, 0.45, 0.45, 0.6};
    colorBackgroundDisabled[] = {0.12, 0.12, 0.13, 0.5};
};
