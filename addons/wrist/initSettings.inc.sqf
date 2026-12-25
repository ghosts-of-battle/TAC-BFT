// TAC//WRIST - client settings (docs/DESIGN_WATCH.md section 9).
#define WRIST_CATEGORY [CAT_WATCH, "TAC//WRIST"]

// THE PART'S SWITCH, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["TAC//WRIST watch", "The wrist watch device. Off: no watch for anyone."],
    [CAT_PARTS, "Devices and radios"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// The rest are the player's own choices.

{
    _x params ["_screen", "_title"];
    [
        format ["%1_%2", QGVAR(screen), _screen],
        "CHECKBOX",
        [format ["Screen: %1", _title], format ["The %1 screen is in the watch's cycle.", _title]],
        WRIST_CATEGORY,
        true,
        0
    ] call CBA_fnc_addSetting;
} forEach [
    [SCREEN_TIME, "Time"],
    [SCREEN_SQUAD, "Squad"],
    [SCREEN_NAV, "Nav"],
    [SCREEN_HALO, "HALO"],
    [SCREEN_DIVE, "Dive"],
    [SCREEN_NET, "Net"]
];

{
    _x params ["_screen", "_title", "_when"];
    [
        format ["%1_%2", QGVAR(auto), _screen],
        "CHECKBOX",
        [format ["Auto: %1", _title], format ["The %1 screen comes up by itself %2, and goes back when that ends. F2 pins a screen and stops this.", _title, _when]],
        WRIST_CATEGORY,
        true,
        0
    ] call CBA_fnc_addSetting;
} forEach [
    [SCREEN_NAV, "Nav", "when you set a waypoint"],
    [SCREEN_HALO, "HALO", "in freefall or under a canopy"],
    [SCREEN_DIVE, "Dive", "underwater"]
];

[
    QGVAR(openScreen),
    "LIST",
    ["Opening screen", "The screen the watch shows when raised."],
    WRIST_CATEGORY,
    [[OPEN_TIME, OPEN_LAST], ["Time", "Last used"], 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(haloAltitude),
    "LIST",
    ["Altitude on HALO", "What the HALO screen measures from. F1 on the screen flips it."],
    WRIST_CATEGORY,
    [[ALT_AGL, ALT_ASL], ["Above ground", "Above sea level"], 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(units),
    "LIST",
    ["Height units", "Altitude and depth. F1 on the Dive screen flips it there."],
    WRIST_CATEGORY,
    [[UNITS_METRES, UNITS_FEET], ["Metres", "Feet"], 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(openHeight),
    "SLIDER",
    ["Opening height", "Metres above ground you mean to open at. The HALO screen counts down to it."],
    WRIST_CATEGORY,
    [100, 4000, 1000, 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(squadRange),
    "LIST",
    ["Squad range", "The Squad screen's outer ring, in metres. F1 on the screen steps it."],
    WRIST_CATEGORY,
    [SQUAD_RANGES, ["50 m", "100 m", "250 m"], 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(backlight),
    "LIST",
    ["Backlight", "Auto: lit at night, F4 turns it off. Manual: off until F4."],
    WRIST_CATEGORY,
    [[BACKLIGHT_AUTO, BACKLIGHT_MANUAL], ["Auto", "Manual"], 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(ringWaypoints),
    "CHECKBOX",
    ["Ring: waypoints", "A blue dot on the ring at each waypoint's bearing, up to four: your map waypoint, then your group's."],
    WRIST_CATEGORY,
    true,
    0
] call CBA_fnc_addSetting;

[
    QGVAR(localOffset),
    "SLIDER",
    ["Local time offset", "Hours added to mission time for the Time screen's local clock. Mission time is Zulu, as TAC//MSG writes it. F1 on the Time screen flips local and Zulu."],
    WRIST_CATEGORY,
    [-12, 14, 0, 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(posX),
    "SLIDER",
    ["Position across", "Left edge of the watch, in percent of the screen width."],
    WRIST_CATEGORY,
    [0, 95, 8, 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(posY),
    "SLIDER",
    ["Position down", "Top edge of the watch, in percent of the screen height."],
    WRIST_CATEGORY,
    [0, 95, 62, 0],
    0
] call CBA_fnc_addSetting;

[
    QGVAR(size),
    "SLIDER",
    ["Size", "Watch size, in percent."],
    WRIST_CATEGORY,
    [50, 200, 100, 0],
    0
] call CBA_fnc_addSetting;
