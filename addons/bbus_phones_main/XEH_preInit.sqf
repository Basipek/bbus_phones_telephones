// CBA Settings registered in PreInit
[
    "BBUS_PHONES_enablePacketLoss",
    "CHECKBOX",
    ["Enable Packet Loss", "Degrade voice/drop calls based on tower/relay damage and distance."],
    "BBUS Phones & Telephones",
    true, 1
] call CBA_fnc_addSetting;

[
    "BBUS_PHONES_cellTowerRange",
    "SLIDER",
    ["Cell Tower Coverage Range (m)", "Phone-to-tower and tower-to-tower link range."],
    "BBUS Phones & Telephones",
    [500, 10000, 3500, 0], 1
] call CBA_fnc_addSetting;

[
    "BBUS_PHONES_phoneFreqMin",
    "SLIDER",
    ["Call Frequency Pool Min (MHz)", "Lower bound for random per-call TFAR frequencies."],
    "BBUS Phones & Telephones",
    [30, 999, 900, 1], 1
] call CBA_fnc_addSetting;

[
    "BBUS_PHONES_phoneFreqMax",
    "SLIDER",
    ["Call Frequency Pool Max (MHz)", "Upper bound for random per-call TFAR frequencies."],
    "BBUS Phones & Telephones",
    [31, 999, 999, 1], 1
] call CBA_fnc_addSetting;

[
    "BBUS_PHONES_pollInterval",
    "SLIDER",
    ["Active Call Poll Interval (s)", "How often active calls re-check coverage & health."],
    "BBUS Phones & Telephones",
    [1, 10, 2, 1], 1
] call CBA_fnc_addSetting;
