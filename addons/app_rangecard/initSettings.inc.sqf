// CBA Settings [ADDON: tacbft_app_rangecard]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["RANGE CARD app", "A range card for the weapon in hand. Needs ACE's range card. Off: no RANGE CARD app."],
    [CAT_APPS, "Ground"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
