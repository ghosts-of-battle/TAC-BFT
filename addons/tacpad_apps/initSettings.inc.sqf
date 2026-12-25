// CBA Settings [ADDON: tacbft_tacpad_apps]
// The player's choices only. The mission's two themes are data, in its
// tac\bft\themes.hpp (CfgTacbftThemes.hpp).

// One switch per element, which is the point: a player who wants the squad rail
// and nothing else gets exactly that. All per-client - what is on somebody's
// own map screen is theirs.
//
// The names are read by the shell as tacbft_tacpad_apps_show_<panel id>, so a
// new panel needs a setting with a matching name and nothing else.

[
    QGVAR(show_tiles), "CHECKBOX",
    ["Show live tiles", "The band across the top of the tablet: weather, timer, radio and the other apps that have a tile. Clicking a tile opens that app. Which tiles, and in what order: SETTINGS > LIVE TILES."],
    [CAT_PAD, "Panels and tiles"],
    true,
    false,
    // The tablet gives the map the room back, or takes it (user, 2026-12-24).
    {if (!isNil QEFUNC(devices,tabletReopen)) then {[true] call EFUNC(devices,tabletReopen)}}
] call CBA_fnc_addSetting;

// TOP OR SIDE (user, 2026-12-24: "I like the top and the side, so let's add a
// setting for them to be top or side"): the tablet's tiles in the row across the
// top, or in a column down the map's left edge (devices fnc_tabletRows).
[
    QGVAR(tilePlace), "LIST",
    ["Live tiles at", "Where the tablet shows its live tiles: across the top, or down the left of the map."],
    [CAT_PAD, "Panels and tiles"],
    [["top", "side"], ["Top", "Side"], 0],
    false,
    {if (!isNil QEFUNC(devices,tabletReopen)) then {[true] call EFUNC(devices,tabletReopen)}}
] call CBA_fnc_addSetting;

// ONE ROW OR TWO. One is the design's band and the default; two stacks the same
// tiles half as wide, for a screen where the squad rail and the reader have
// taken the width the band wanted.
[
    QGVAR(tileRows), "LIST",
    ["Live tile rows", "How many rows the tile band stands in. One is the design's band across the top; two stacks the same tiles in half the width."],
    [CAT_PAD, "Panels and tiles"],
    [["1", "2"], ["One row", "Two rows"], 0],
    false,
    {{["tiles"] call EFUNC(tacpad,rebuild)} call CBA_fnc_execNextFrame}
] call CBA_fnc_addSetting;

[
    QGVAR(show_squad), "CHECKBOX",
    ["Show squad list", "The left rail: one row per man with a health swatch."],
    [CAT_PAD, "Panels and tiles"],
    true,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(show_reader), "CHECKBOX",
    ["Show message reader", "The docked message reader. Needs the messaging addon - without it the panel says so."],
    [CAT_PAD, "Panels and tiles"],
    true,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(show_tic), "CHECKBOX",
    ["Show troops in contact button", "The big one under the rail. One press marks the map, alerts the side and files a contact report on the command net. A mission that would rather a contact report was filled in properly can take it off the screen."],
    [CAT_PAD, "Panels and tiles"],
    true,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(show_tools), "CHECKBOX",
    ["Show map tools", "The tool strip along the bottom: centre, ruler, protractor, route, grid, viewshed and clear."],
    [CAT_PAD, "Panels and tiles"],
    true,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(show_settings), "CHECKBOX",
    ["Show settings gear", "The gear under the message reader that opens the settings screen. Off leaves Addon Options as the only way to change the suite."],
    [CAT_PAD, "Panels and tiles"],
    true,
    false
] call CBA_fnc_addSetting;

// WHICH TILES, IN WHICH SLOTS - the player's own (user, 2026-10-24: "players
// need to be able to turn on and off live tiles in settings and assign a
// slot"). Edited from SETTINGS > LIVE TILES - a dropdown of tiles per position,
// an ON / OFF row per tile; the text form is only how it is kept:
// "medic:1,arty:off,bft:2". A tile not named fills the positions nobody placed,
// in the default order (FUNC(tileData)).
[
    QGVAR(tileLayout), "EDITBOX",
    ["Live tile layout", "Tile id to slot number or off, comma separated - medic:1,arty:off. Set it from the tablet: SETTINGS > LIVE TILES. Tiles not named show in the default order."],
    [CAT_PAD, "Panels and tiles"],
    "",
    false
] call CBA_fnc_addSetting;
