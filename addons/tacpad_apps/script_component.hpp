#define COMPONENT tacpad_apps
#define COMPONENT_BEAUTIFIED Tacpad Apps
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\z\tacbft\addons\main\script_macros.hpp"

// Geometry and idcs only. The shell's own script_component.hpp is deliberately
// NOT included: it defines COMPONENT, which would redirect every PREP in this
// addon at the shell's function folder.
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
// What this addon shares with the app addons (tacbft_app_*): the tile state
// colours, the key/value list, the DRONES / HACK board numbers.
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"

// The tile module from the design: 176x98 at 1600x900, carried over as
// fractions of the safe zone so it holds its proportions at any resolution.
// 0.086, not the design's 0.092. Six tiles, five gaps and two margins have to
// fit between the squad rail and the reader column - 0.562 of the safe zone -
// and at 0.092 they came to 0.585, which put the sixth tile through the reader's
// edge and made the band drop it entirely. The arithmetic is done with the
// panel's own borders counted, because the sixth tile is the one that pays for
// any rounding: 6 x 0.086 + 5 x 0.005 + margins leaves a thousandth spare.
// Trimmed from 0.086 when SUPPORT joined the band - compressed a little,
// with the band itself grown leftward for the rest of the room.
#define TILE_W 0.082
#define TILE_H 0.078
#define TILE_GAP 0.005
// The tablet's side column (Live tiles at = Side, user 2026-12-24): a tile
// is this much of the column's width tall: as tall as before the column was
// made narrower (0.34 of 300 design units, now of 200).
#define TILE_COL_RATIO 0.51
// THE MSG TILE'S QUALIFIER (notes, 2026-10-30): the highest unread
// precedence, these being the raised ones under FLASH.
#define MSG_RAISED_PRIORITIES ["PRIORITY", "MEDIUM"]

// The squad rail's state glyphs, carried over from the archived cTab
// device suite. See data\medical\NOTICE.md - they are MIRA Vehicle Medical's,
// under Apache 2.0.
#define ICON_OK QPATHTOF(data\medical\ok_green.paa)
#define ICON_WIA QPATHTOF(data\medical\bleeding_red.paa)
#define ICON_UNCON QPATHTOF(data\medical\unconscious_white.paa)
#define ICON_KIA QPATHTOF(data\medical\dead.paa)

// The three app glyphs. Base-game files rather than shipped ones - they are
// single-colour marks the suite tints like any other, so there is nothing to be
// gained by carrying a copy of them.
//
// EVERY ONE OF THESE IS A REAL FILE, checked against the unpacked base game.
// The UAV glyph was `b_uav_ca.paa`, which does not exist anywhere in A3 - the
// DRONES tile drew nothing and logged "Picture ... not found" once per mission.
// `uavconncetion_ca.paa` is spelled that way by Bohemia and is correct.
#define ICON_UAV "\A3\ui_f\data\gui\cfg\hints\uavbasic_ca.paa"
#define ICON_JAM "\A3\ui_f\data\gui\cfg\hints\uavconncetion_ca.paa"
#define ICON_RADIO "\A3\ui_f\data\igui\cfg\simpleTasks\types\radio_ca.paa"

// How many roster rows and traffic rows a docked panel draws before it stops.
// Both have an OPEN FULL behind them, so this is about what fits in a rail
// without becoming a wall of text.
#define ROSTER_MAX 16
#define TRAFFIC_MAX 12

// FUNC(row)'s value column, as a share of the row's width. ROW_VALUE_RIGHT is
// no column: the value right-aligned at the row's far edge, as every list in
// the suite has always drawn it. A caller that sets a column gets the value
// left-aligned from there, a short reach past the label instead of a screen
// away from it.
#define ROW_VALUE_RIGHT 0
// The share of its room a row's words may fill (FUNC(row)); the rest is the
// control's own margins.
#define ROW_TEXT_FIT_K 0.94

// THE SETTINGS APP'S ROWS (FUNC(appSettings)): how much of the pane a stepper's
// value takes - wide enough for a list's choice by name, not only a number -
// and the word a row the server or mission forces carries instead of controls.
#define SETTINGS_STEP_VALUE_W 0.3
#define SETTINGS_LOCKED "LOCKED"
// The settings rows read larger than the rest of the suite (user, 2026-10-24:
// "in settings larger fonts"): text and row height both scaled.
#define SETTINGS_ROW_K 1.25
#define SETTINGS_TEXT TEXT_BODY
// THE SETTINGS WORKSPACE (docs/new/DESIGN_OS.md section 8, build step 5; O13,
// O44: a setting was hard to find, a value hard to change, the screen ugly or
// crowded). Laid out with the grid helper (tacbft_tacpad_fnc_grid), in design
// units of a 1600-wide body: the section rail, a 2-unit rule, the section's
// head (its name and what it holds) and the rows, which scroll (Up / Down).
#define SETTINGS_DESIGN_W 1600
#define SETTINGS_RAIL_U 300
#define SETTINGS_RULE_U 2
#define SETTINGS_HEAD_U 70
// The sections in rail order, each [id, title, what it holds]; an id of
// SETTINGS_DIVIDER is a heading over the pages after it. A section shows
// when this addon draws it or another addon registered it
// (GVAR(settingsSections): SETUP to PHONE come from tacbft_devices). One short
// line each (user, 2026-12-13: no walls of text).
#define SETTINGS_SECTIONS [ \
    ["setup", "SETUP", "PICK A UNIT AND ROLE: KEYS AND LAYERS ARE SET FOR YOU"], \
    ["keys", "KEYS", "WHAT EACH KEY OPENS"], \
    ["bft", "BFT", "WHO THE MAP SHOWS, AND HOW"], \
    ["marks", "MARKS", "YOUR 8 DROP MARK BUTTONS, AND THE NAV LINE'S COLOURS"], \
    ["phone", "PHONE", "THE PHONE AND SIDE DEVICES"], \
    ["screen", "SCREEN", "TEXT AND SIZE"], \
    ["colour", "THEME", "PICK A THEME, OR MAKE YOUR OWN"], \
    ["alerts", "ALERTS", "POP-UPS, AND WHICH NETS ALERT YOU"], \
    ["vehicle", "VEHICLE", "WHERE YOUR VEHICLE'S FUEL TURNS AMBER, THEN RED"], \
    ["flight", "FLIGHT", "UNITS, FUEL LIMITS, WHAT YOUR AIRCRAFT SENDS"], \
    ["map", "MAP PANELS", "WHAT SHOWS OVER THE GAME'S MAP"], \
    ["tiles", "LIVE TILES", "WHICH TILES SHOW, AND WHERE"], \
    [SETTINGS_DIVIDER, "ADMIN", ""], \
    ["admins", "ADMINS", "WHO IS AN ADMIN"] \
]
// A heading in the rail, not a page (user, 2026-12-20: "add a divider called
// admin"): drawn only when a page under it is listed.
#define SETTINGS_DIVIDER "-"
// The pages this addon draws, and those only for the panels on the game's own
// map (Display mode Native): not listed on the tablet, where they do nothing.
#define SETTINGS_OWN ["screen", "colour", "alerts", "map", "tiles"]
// What a colour set holds, as the PAC gives it and as CfgTacbftThemes writes it
// (FUNC(missionSchemes)).
#define SCHEME_KEYS ["name", "ground", "ink", "accent", "button", "buttonText"]
// The mission's two themes (CfgTacbftThemes.hpp; the mission's tac\bft\themes.hpp):
// the classes read, in order.
#define CFG_TACBFT_THEMES "CfgTacbftThemes"
#define THEME_CLASSES ["Theme1", "Theme2"]
// The sections that open in the widest pane (user, 2026-12-13: "wider").
#define SETTINGS_STRETCHED ["admins"]
// LIVE TILES shows on the tablet too, which has the tiles now (user, 2026-12-24:
// "there's nothing here to set up the smart tiles").
#define SETTINGS_NATIVE ["map"]
// The steppers' ranges and steps (the CBA sliders' own ranges).
#define UI_SCALE_MIN 0.5
#define UI_SCALE_MAX 2
#define UI_SCALE_STEP 0.05
#define TEXT_SCALE_MIN_APP 0.6
#define TEXT_SCALE_MAX_APP 2.5
#define TEXT_SCALE_STEP_APP 0.1
#define PANEL_OPACITY_MIN 0.3
#define PANEL_OPACITY_MAX 1
#define PANEL_OPACITY_STEP 0.05
// Notification time on screen (tacbft_notify_duration), stepped from SETTINGS >
// NETS & ALERTS within the notify addon's own slider range.
#define NOTIFY_DURATION_MIN 2
#define NOTIFY_DURATION_MAX 30
// SETTINGS > SCREEN and ALERTS: the existing settings' own choices, in their own order -
// tacbft_tacpad_displayMode's and tacbft_notify_corner's.
#define DISPLAY_MODE_IDS ["native", "tablet"]
#define DISPLAY_MODE_NAMES ["GAME MAP", "TABLET"]
#define NOTIFY_CORNER_IDS [0, 1, 2, 3]
#define NOTIFY_CORNER_NAMES ["TOP LEFT", "TOP RIGHT", "BOTTOM LEFT", "BOTTOM RIGHT"]
// LIVE TILES, per player (user, 2026-10-24: "turn on and off live tiles in
// settings and assign a slot"): every tile the band can carry, in its default
// order, and the setting that holds "id:slot" / "id:off" pairs. A tile with no
// entry is AUTO - shown, in default order after the placed ones.
// No SUPPORT tile (user, 2026-11-01: "thought we were removing this").
#define TILE_CHOICES [["vehicle", "VEHICLE"], ["weather", "WEATHER"], ["timer", "TIMER"], ["radio", "RADIO"], ["msg", "MSG"], ["arty", "ARTY"], ["medic", "MEDIC"], ["pac", "PAC"], [LOG_APP, "LOG"]]
// THE TILES THE TABLET DOES NOT CARRY (user, 2026-11-01): PAC is a button on
// the device bar between MENU and ESC CLOSES (tacbft_devices_fnc_tabletBar).
// The map's band (Display mode Native) keeps the tile - it has no bar.
#define TILES_NATIVE_ONLY ["pac"]

// TILES PER PAGE OF THE BAND (user, 2026-10-24: "tile pos 1-10"; 2026-10-30:
// "add a 11th through 16th slot that you get to using the left right arrows
// ... increase the slot count with every new app"): every tile has a slot,
// the band shows this many a row, and arrows at its ends turn the page.
#define TILE_SLOTS 10
// The tablet's row (one row filling the device's body): eight to a page (user,
// 2026-12-24), the arrows turn to the rest.
#define TILE_SLOTS_DEVICE 8
// The tablet's side column: six to a page at most (user, 2026-12-24).
#define TILE_SLOTS_SIDE 6
// A tile's lines: kicker, value, detail.
#define TILE_LINES 3
// The page arrows: a column this wide at each end of the band, their glyphs.
#define TILE_ARROW_PX 14
#define TILE_ARROW_LEFT "<"
#define TILE_ARROW_RIGHT ">"
// The qualifier's badge (user, 2026-10-30: "scrunched up text"): its word is
// the tile's text, sized at the monospace's own advance
// (wider than the chips' tracked estimate, so it never wraps), and never more
// than this share of the tile - the kicker takes what is left.
// (0.66 still wrapped a two-letter badge - "R / F", "U / P" - in the first
// run, 2026-10-31: the structured text keeps a margin each side)
#define TILE_BADGE_GLYPH 0.8
// The MAP TOOLS header's CANCEL cell, as a share of the panel's width.
#define TOOLS_CANCEL_W_K 0.22
#define TILE_BADGE_MAX_K 0.5
// THE KICKER'S FLOOR (review 2026-11-01, item 2.7: "DRON"): the badge never
// takes the kicker below this many glyphs - DRONES whole. A tracked kicker
// glyph and the space after it are about this much of the font height.
#define TILE_KICKER_MIN_GLYPHS 6
#define TILE_KICKER_GLYPH 0.8
// THE MENU APP (user, 2026-10-30: "add a menu icon to get to each app and
// settings"; the tablet bar's MENU): every app the tiles know and SETTINGS,
// one row each. Its frame, in safe-zone fractions.
// The app with no tile on the tablet (user, 2026-11-01) keeps its MENU row:
// TAC//PAC, which the bar's PAC button also opens. TAC//SUPPORT is gone
// (2026-11-01: support is called by message, DESIGN_SUPPORT_MESSAGING).
#define MENU_APPS_NO_TILE [["pac", "PAC"]]
// Not in a device's MENU: the tablet bar's own buttons (user, 2026-12-22: SQUAD
// "needs to be a button up top and not an app").
#define MENU_DEVICE_SKIP ["squad"]
#define MENU_APP "menu"
#define MENU_APP_W 0.3
#define MENU_APP_H_MAX 0.8
// The drop-down on a device, as a fraction of the host width.
#define MENU_DROP_W 0.15
// A reader net chip is never narrower than this many tab heights.
#define READER_CHIP_MIN 2.6
#define MENU_SETTINGS_APP "settings"
#define MENU_SETTINGS_NAME "SETTINGS"
// The settings dropdown: its share of the row, and its type against the row height.
#define SETTINGS_COMBO_W 0.32
#define TILE_SLOT_AUTO -1
#define TILE_SLOT_OFF 0
#define TILE_SLOT_DEFAULT_BASE 100
// Unread traffic of these priorities makes the MSG tile an alert.
#define MSG_URGENT_PRIORITIES ["FLASH", "IMMEDIATE", "HIGH"]
// The MSG tile's F·I·P·R value (TAC-BFT docs/DESIGN_BFT_UI.md section 5):
// which priorities count as FLASH and IMMEDIATE, the slots, the separator.
#define MSG_FLASH_PRIORITIES ["FLASH", "HIGH"]
#define MSG_IMMEDIATE_PRIORITIES ["IMMEDIATE"]
#define FIPR_FLASH 0
#define FIPR_IMMEDIATE 1
#define FIPR_PRIORITY 2
#define FIPR_ROUTINE 3
#define FIPR_SEPARATOR "·"
// THE LOG APP (user, 2026-11-09: "add back in the logs app"): its id, and the
// LOG tile - the notices kept (tacbft_notify's history), the newest one's
// title and text on the detail line, the qualifier the count of the last
// LOG_RECENT_S seconds.
#define LOG_APP "log"
// MAP FIRST's LOG pane: the grid column's width as a part of the pane's.
#define LOG_PANE_GRID_K 0.3
#define LOG_RECENT_S 300
#define LOG_DETAIL_FORMAT "%1 - %2"
#define LOG_NONE "NO NOTICES"

// A separator, written as a number so the file stays ASCII.
#define MIDDOT_TEXT (toString [183])
// A scheme card in SETTINGS: its colour bands and its name plate, in rows.
#define SCHEME_BAND_K 1.1
#define SCHEME_PLATE_K 0.9
// The BFT tile's app id (tacbft_bft): a press shows the map (FUNC(tileOpen)).
#define BFT_TILE_APP "bft"
