// CBA Settings [ADDON: tacbft_app_task]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["TASK app", "The aircraft's tasking to fly by. Off: no TASK app or tile."],
    [CAT_APPS, "Flight"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
