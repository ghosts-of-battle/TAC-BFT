// CBA Settings [ADDON: tacbft_app_threat]
// The server's for everyone (docs/new/SETTINGS_CONFIG.md).

// The app's switch. Read once the settings are in (XEH_postInit), so a change
// waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["THREAT app", "What can hurt the aircraft, and missile warnings. Off: no THREAT app or tile."],
    [CAT_APPS, "Flight"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// Read when the rings are drawn (FUNC(contacts)).
[
    QGVAR(aaRange), "SLIDER",
    ["Air defence ring (m)", "The ring THREAT draws round enemy air defence, and warns inside. A ring drawn with its own size keeps it."],
    [CAT_SRV_TOOLS, "THREAT"],
    [AA_RANGE_MIN, AA_RANGE_MAX, AA_RANGE_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;
