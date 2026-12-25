// CBA Settings [ADDON: tacbft_c2]
// The server's values first (global: the server's value goes to every player;
// docs/new/SETTINGS_CONFIG.md), then the player's own.

// --- Server -------------------------------------------------------------------

// THE PART'S SWITCH. Read once the settings are in (XEH_postInit), so a change
// waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["C2 board and measures", "The C2 app, its measures (phase lines, objectives, routes), the C2 board and C2 lines in the world. Off: none of them."],
    [CAT_PARTS, "Map and messages"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// Read on the server when a squad leader reaches a measure (FUNC(srvReport)).
[
    QGVAR(reportMode), "LIST",
    ["Report at a measure", "When a squad leader reaches a measure on the C2 board: the report goes to C2.reports by itself, he is asked to send it, or only the board is marked."],
    [CAT_SRV_MSG, "C2 board"],
    [[REPORT_MODE_AUTO, REPORT_MODE_PROMPT, REPORT_MODE_OFF], ["Send by itself", "Ask him", "Board only"], 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(nearRange), "SLIDER",
    ["Counts as AT (m)", "This close to a point, a marker or a line on the C2 board counts as AT it."],
    [CAT_SRV_MSG, "C2 board"],
    [NEAR_RANGE_MIN, NEAR_RANGE_MAX, NEAR_RANGE_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

// --- Player -------------------------------------------------------------------

// The C2 measures' world drawing for this player (design hud_settings_page).
// LOAs and no-fire areas are locked on (design locked_by_default) and draw
// whatever this says.
[
    QGVAR(hud), "CHECKBOX",
    ["HUD: C2 measures", "Draw phase lines, boundaries, routes, objectives and points in the world (AiTR goggles). LOAs and no-fire areas always draw."],
    [CAT_BFT, "C2"], true, 0
] call CBA_fnc_addSetting;

// The board: rows in contact first.
[
    QGVAR(ticTop), "CHECKBOX",
    ["C2 board: TIC rows first", "Squads in contact sort to the top of the C2 board."],
    [CAT_BFT, "C2"], true, 0
] call CBA_fnc_addSetting;

// The board: how often a cell with no status refreshes its distance.
[
    QGVAR(distanceTick), "SLIDER",
    ["C2 board: distance refresh (s)", "How often a board cell with no status shows the squad leader's distance to its measure again."],
    [CAT_BFT, "C2"], [1, 30, 5, 0], 0
] call CBA_fnc_addSetting;
