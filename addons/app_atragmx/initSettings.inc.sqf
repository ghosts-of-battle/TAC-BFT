// CBA Settings [ADDON: tacbft_app_atragmx]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["ATRAGMX app", "The sniper's ballistic solver. Needs ACE's ATragMX. Off: no ATRAGMX app."],
    [CAT_APPS, "Ground"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
