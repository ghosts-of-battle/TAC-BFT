// CBA Settings [ADDON: tacbft_app_arty]
//
// THE NAMES ARE tacbft_tacpad_apps_*, as they were when ARTY lived in
// tacbft_tacpad_apps (DESIGN_OS.md 7.4 step 11): a player's saved values
// carry over. Read as EGVAR(tacpad_apps,...).
//
// THE APP'S SWITCH, tacbft_app_arty_on, the server's for everyone
// (docs/new/SETTINGS_CONFIG.md). Read once the settings are in
// (XEH_postInit), so a change waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["ARTY app", "The artillery team's calculator and range tables. Off: no ARTY app or tile."],
    [CAT_APPS, "Ground"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// THE ARTY CALCULATOR, the player's own (user, 2026-10-25: "features can be
// toggled in real time through mod settings").
[
    QEGVAR(tacpad_apps,artyMrsi), "CHECKBOX",
    ["ARTY: MRSI solutions", "The calculator lists up to three solutions from one gun, with the delay to fire each, so the rounds land together."],
    [CAT_DRAW, "ARTY calculator"],
    true,
    false
] call CBA_fnc_addSetting;

[
    QEGVAR(tacpad_apps,artyMrsiGap), "SLIDER",
    ["ARTY: MRSI reload gap (s)", "Two MRSI solutions are offered only when their times of flight differ by at least this - the time your crew needs to reload and re-lay."],
    [CAT_DRAW, "ARTY calculator"],
    [2, 30, 6, 0],
    false
] call CBA_fnc_addSetting;

[
    QEGVAR(tacpad_apps,artyGunRange), "SLIDER",
    ["ARTY: gun search range (m)", "Not in a gun, the calculator solves for the nearest artillery piece within this distance."],
    [CAT_DRAW, "ARTY calculator"],
    [10, 500, 100, 0],
    false
] call CBA_fnc_addSetting;
