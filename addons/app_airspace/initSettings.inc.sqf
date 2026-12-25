// CBA Settings [ADDON: tacbft_app_airspace]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["AIRSPACE app", "The air measures against the aircraft's height. Off: no AIRSPACE app or tile."],
    [CAT_APPS, "Flight"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
