// CBA Settings [ADDON: tacbft_app_jump]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["JUMP app", "JUMP on the app keys for aircraft crew and the group leaders in back: RED / GREEN, sent to everyone aboard as a popup. Off: no JUMP app."],
    [CAT_APPS, "Flight"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
