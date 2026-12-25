// CBA Settings [ADDON: tacbft_app_medic]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["MEDIC app", "A patient's state from ACE, KAT or ACM medical. Off: no MEDIC app or tile."],
    [CAT_APPS, "Ground"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
