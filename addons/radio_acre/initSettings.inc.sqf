// CBA Settings [ADDON: tacbft_radio_acre]
// The part's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["Read ACRE radios", "TAC-BMS reads ACRE: the RADIO app and the radio chips. Off: TAC-BMS leaves ACRE alone."],
    [CAT_PARTS, "Devices and radios"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
