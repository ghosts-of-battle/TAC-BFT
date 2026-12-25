// CBA Settings [ADDON: tacbft_radio_tfar]
// The part's switch, the server's for everyone (docs/new/SETTINGS_CONFIG.md).
// Read once the settings are in (XEH_postInit), so a change waits for a restart.

[
    QGVAR(on), "CHECKBOX",
    ["Read TFAR radios", "TAC-BMS reads TFAR: the RADIO app and the radio chips. Off: TAC-BMS leaves TFAR alone."],
    [CAT_PARTS, "Devices and radios"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;
