// CBA Settings [ADDON: tacbft_hatchet]
// The server's values first (global: the server's value goes to every player;
// docs/new/SETTINGS_CONFIG.md), then the player's own.

// --- Server -----------------------------------------------------------------

// THE PART'S SWITCH. Read once the settings are in (XEH_postInit), so a change
// waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["Hatchet H-60 cockpit", "The pilot and copilot of a Hatchet H-60 get their TAC//MSG taskings on the JVMF page and the BFT on the map page. Does nothing without Hatchet."],
    [CAT_PARTS, "Aircraft"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

[
    QGVAR(crosses), "LIST",
    ["To the Hatchet JVMF page", "Which messages go to the Hatchet cockpit's JVMF page."],
    [CAT_SRV_MSG, "Hatchet cockpit"],
    [[CROSS_TASKS, CROSS_ALL], ["The aircraft's taskings", "Every message"], 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(enemies), "CHECKBOX",
    ["Enemies to the Hatchet JVMF page", "Each reported enemy goes to the JVMF page as a position (room for ten)."],
    [CAT_SRV_MSG, "Hatchet cockpit"],
    false,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(feedEvery), "SLIDER",
    ["Hatchet map feed (s)", "Seconds between the friendly tracks sent to the Hatchet cockpit's map page."],
    [CAT_SRV_TUNE, "Other"],
    [FEED_MIN, FEED_MAX, FEED_MIN, 0],
    true
] call CBA_fnc_addSetting;

// --- Player -----------------------------------------------------------------

[
    QGVAR(alsoDevice), "CHECKBOX",
    ["Pop up on your device as well", "A message that went to the cockpit also pops up on your own screen. It is in TAC//MSG either way."],
    [CAT_FLIGHT, "Hatchet H-60"],
    false,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(showDevices), "CHECKBOX",
    ["Show your device in the cockpit", "The phone or the flight panels stay up in a Hatchet cockpit, which has its own screens."],
    [CAT_FLIGHT, "Hatchet H-60"],
    false,
    false
] call CBA_fnc_addSetting;
