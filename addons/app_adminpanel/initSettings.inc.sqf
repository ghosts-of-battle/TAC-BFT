// CBA Settings [ADDON: tacbft_app_adminpanel]
// The app's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["ADMIN PANEL app", "The admins' panel in the BFT: players, camera, marks, messages. Off: no admin panel for anyone."],
    [CAT_APPS, "Admin"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
