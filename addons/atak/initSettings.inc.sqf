// THE ATAK'S SETTINGS, the player's own (user, 2026-12-24: "All ATAK settings
// should be in an ATAK screen"): changed on the ATAK's SETTINGS panel
// (FUNC(settingsDraw)), here too in Addon Options. The colours are the battle
// management system's own (its SETTINGS > COLOUR, opened from the ATAK's).

[
    PICK_SETTING,
    "LIST",
    ["Device up", "With an ATAK and a battle management device both carried, which one comes up."],
    [CAT_ATAK, "Device"],
    [[PICK_BMS, PICK_ATAK], ["Battle management", "ATAK"], 0],
    0
] call CBA_fnc_addSetting;

[
    SIZE_SETTING,
    "SLIDER",
    ["Walking size", "The walking ATAK's height, as a share of the screen's."],
    [CAT_ATAK, "Walking view"],
    [SIZE_MIN, SIZE_MAX, SIZE_DEFAULT, 2],
    0
] call CBA_fnc_addSetting;

[
    POSITION_SETTING,
    "LIST",
    ["Walking position", "Where the walking ATAK sits along the bottom of the screen."],
    [CAT_ATAK, "Walking view"],
    [["left", "centre", "right"], ["Left", "Centre", "Right"], 1],
    0
] call CBA_fnc_addSetting;

[
    ZOOM_SETTING,
    "SLIDER",
    ["Walking zoom", "The walking ATAK's map zoom: lower is closer."],
    [CAT_ATAK, "Walking view"],
    [ZOOM_MIN, ZOOM_MAX, ZOOM_DEFAULT, 3],
    0
] call CBA_fnc_addSetting;

[
    HEADING_SETTING,
    "CHECKBOX",
    ["Heading line", "A line from you along your facing on the ATAK's map."],
    [CAT_ATAK, "Map"],
    false,
    0
] call CBA_fnc_addSetting;

// ZOOM BUTTONS ON THE SCREEN (user, 2026-12-24: "make it a setting that people
// can turn it on, but turn it off by default"): the wheel zooms either way.
[
    ZOOM_BUTTONS_SETTING,
    "CHECKBOX",
    ["Zoom buttons", "+ and - over the map of the ATAK and the BMS handheld full screen. Off: the mouse wheel zooms."],
    [CAT_ATAK, "Map"],
    false,
    0
] call CBA_fnc_addSetting;

[
    MARKS_SETTING,
    "CHECKBOX",
    ["MIL-STD-2525 mark colours", "Marks on the ATAK in the 2525 fills (friend, hostile, neutral, unknown); off, in the battle management colours."],
    [CAT_ATAK, "Map"],
    true,
    0
] call CBA_fnc_addSetting;
