// CBA Settings [ADDON: tacbft_app_squad]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["SQUAD app", "Your squad's men and their state, and the MY STATUS button. Off: neither."],
    [CAT_APPS, "Ground"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
