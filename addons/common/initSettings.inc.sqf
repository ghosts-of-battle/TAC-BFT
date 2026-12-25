// CBA Settings [ADDON: tacbft_common]
// The admins and the debug switch (docs/new/SETTINGS_CONFIG.md). The radio
// set-up is the mission's tac\bft\radio.hpp (CfgTacbftRadio.hpp).

// THE TICK TIMINGS, for load tests. Read once a minute (FUNC(perfReport)).
[
    QGVAR(perfLog), "CHECKBOX",
    ["Timings in the RPT", "Once a minute, how long the costly ticks took, written to the RPT. For load tests."],
    [CAT_SRV_TUNE, "Debug"],
    true,
    true
] call CBA_fnc_addSetting;

// WHO IS AN ADMIN (user, 2026-12-13), by Steam id. Read once by the server when
// the settings load (FUNC(adminsLoad)), so a change waits for a restart.
[
    QGVAR(admins), "EDITBOX",
    ["Admins", "Steam IDs, a comma between. An admin may do everything. The server's host, anyone logged in with #login and anyone with a Zeus are admins too."],
    [CAT_SERVER, "Admins"],
    "",
    true,
    {},
    true
] call CBA_fnc_addSetting;
