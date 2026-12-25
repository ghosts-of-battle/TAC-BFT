// CBA Settings [ADDON: tacbft_flight]
#define CATEGORY [CAT_FLIGHT, "Flight"]

// THE PART'S SWITCH, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["Flight reports", "Aircraft are watched for the air board: WHEELS UP / DOWN, JOKER, BINGO and the rest. No automatic messages. Off: no aircraft watch."],
    [CAT_PARTS, "Aircraft"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// The rest are the player's own choices.

// The units are the player's (user, 2026-12-13).
[
    QGVAR(units), "LIST",
    ["Flight units", "What the flight apps say heights, speeds and ranges in."],
    CATEGORY,
    [[UNITS_AVIATION, UNITS_METRIC], ["Knots, feet, nautical miles", "km/h, metres, kilometres"], 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(joker), "SLIDER",
    ["Joker fuel", "The fuel you start an aircraft's JOKER at. Change it for one aircraft in STATE."],
    CATEGORY,
    [LIMIT_MIN, LIMIT_MAX, 0.4, 0, true],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(bingo), "SLIDER",
    ["Bingo fuel", "The fuel you start an aircraft's BINGO at. Change it for one aircraft in STATE."],
    CATEGORY,
    [LIMIT_MIN, LIMIT_MAX, 0.25, 0, true],
    false
] call CBA_fnc_addSetting;

