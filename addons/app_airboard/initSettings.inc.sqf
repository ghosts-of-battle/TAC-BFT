// CBA Settings [ADDON: tacbft_app_airboard]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["AIR BOARD app", "Every aircraft of your side on one board. Off: no AIR BOARD app."],
    [CAT_APPS, "Flight"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
