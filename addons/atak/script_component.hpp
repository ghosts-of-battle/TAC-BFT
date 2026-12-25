#define COMPONENT atak
#define COMPONENT_BEAUTIFIED ATAK
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_ATAK
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_ATAK
    #define DEBUG_SETTINGS DEBUG_SETTINGS_ATAK
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

// The shell's geometry, host macros, text roles and pane kinds. The shell's own
// script_component.hpp is not included: it defines COMPONENT.
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// DIK_ESCAPE for the full screen's ESC.
#include "\a3\ui_f\hpp\definedikcodes.inc"
// A text box keeps the keys (FUNC(keyDown)).
#ifndef CT_EDIT
    #define CT_EDIT 2
#endif

// THE ATAK (user, 2026-12-24: "an ATAK that at least ties into the messaging
// system"): a second device beside the battle management system, map first,
// round buttons on the left, a tool row top right, panels from the right.

// THE ITEMS (CfgWeapons.hpp), "tacbft_atak_<id>", and the frame each wears in
// CfgTacbftDevices (tools/gen_devices.py writes the frames into the devices
// addon). With two carried the first wins.
#define ATAK_ITEMS [["s20", "atakS20"], ["jugg", "atakJugg"]]
// The phones' openings have round corners the case covers (owner, 2026-12-24:
// the apps button and the info box were clipped): what is drawn over the map
// keeps this far in from the opening's sides and from its top and bottom
// (design px; the mock-up's 32 and 8 px at half the texture's scale).
#define ATAK_CORNERS [["atakS20", [46, 12]], ["atakJugg", [46, 12]]]
// The squad names on the held phone, a share of the one text size (FUNC(walkTick);
// user, 2026-12-24, S20: "still a little too big"; S23 at 0.45: "too small now").

// THE ATAK SETTINGS (user, 2026-12-24: "All ATAK settings should be in an ATAK
// screen"): the player's own CBA settings (initSettings.inc.sqf; owner,
// 2026-12-24: every single value is a CBA setting), changed on the ATAK's
// SETTINGS panel (FUNC(setting)) and nowhere in the battle management system.
#define CAT_ATAK "TAC-BMS Player: ATAK"

// WHICH DEVICE IS UP for a player carrying both (user, 2026-12-24: "the option
// to bring up their ATAK device or their battle management device"). BMS by
// default: carrying both changes nothing until he switches.
#define PICK_SETTING QGVAR(pick)
#define PICK_ATAK "atak"
#define PICK_BMS "bms"
#define PICK_NOW (missionNamespace getVariable [PICK_SETTING, PICK_BMS])
#define SWITCH_NOTE_ATAK "ATAK up."
#define SWITCH_NOTE_BMS "Battle management up."
#define SWITCH_NOTE_NEED "Carry an ATAK and a battle management device to switch."
#define NOTE_TITLE "ATAK"

// The walking size: the body's height as a share of the screen's; by default
// the phone's own size (tacbft_devices_phoneFill's default).
#define SIZE_SETTING QGVAR(size)
#define SIZE_MIN 0.15
#define SIZE_MAX 0.6
#define SIZE_STEP 0.05
// 20% up on 0.255 (user, 2026-12-24: "both the S20 and 23 could be a bit
// bigger. I would say about 20% larger").
#define SIZE_DEFAULT 0.305
#define SIZE_NOW ((missionNamespace getVariable [SIZE_SETTING, SIZE_DEFAULT]) max SIZE_MIN min SIZE_MAX)
// Where it sits along the bottom.
#define POSITION_SETTING QGVAR(position)
#define POSITIONS [["left", "LEFT"], ["centre", "CENTRE"], ["right", "RIGHT"]]
#define POSITION_NOW (missionNamespace getVariable [POSITION_SETTING, "centre"])
// The walking map's zoom (ctrlMapScale), a press's step and its range.
#define ZOOM_SETTING QGVAR(zoom)
#define ZOOM_DEFAULT 0.05
#define ZOOM_MIN 0.005
#define ZOOM_MAX 0.5
#define ZOOM_STEP 0.7
#define ZOOM_NOW ((missionNamespace getVariable [ZOOM_SETTING, ZOOM_DEFAULT]) max ZOOM_MIN min ZOOM_MAX)
// The heading line from you along your facing (the COMPASS button), and its length (m).
#define HEADING_SETTING QGVAR(heading)
#define HEADING_NOW (missionNamespace getVariable [HEADING_SETTING, false])
#define ZOOM_BUTTONS_SETTING QGVAR(zoomButtons)
#define ZOOM_BUTTONS_NOW (missionNamespace getVariable [ZOOM_BUTTONS_SETTING, false])
#define HEADING_LINE_M 2000
// The marks' fills on the ATAK's maps: MIL-STD-2525 (friend, hostile,
// neutral, unknown) by default, or the battle management system's own colours
// (SETTINGS > BFT). Handed to tacbft_bft_fnc_drawTracks on the map.
#define MARKS_SETTING QGVAR(marks2525)
#define MARKS_NOW (missionNamespace getVariable [MARKS_SETTING, true])
#define MARK_FILLS_NOW ([createHashMap, createHashMapFromArray MARKS_2525] select MARKS_NOW)
#define MARKS_2525 [["squad", [0.502, 0.878, 1]], ["friendly", [0.502, 0.878, 1]], ["friendlyAir", [0.502, 0.878, 1]], ["hostile", [1, 0.502, 0.502]], ["neutral", [0.667, 1, 0.667]], ["unknown", [1, 1, 0.502]]]

// THE FULL SCREEN (user, 2026-12-24: "a full screen view ... if that's all
// somebody has"): the body this share of the safe zone's height, centred.
#define FULL_FILL 0.96
// The walking view's body off the bottom of the safe zone (px) and off its side
// (share of the safe zone's width).
#define WALK_BOTTOM_PX 4
#define WALK_MARGIN 0.01
// The world behind the full screen, dimmed like the tablet's.
#define BACKDROP_ALPHA 0.6

// THE SCREEN'S DESIGN (the owner's mock-up, 2026-12-24, "I like it all":
// https://claude.ai/artifact/GhdyXQbCrrNArAd5jBRjns, page ATAK): a 16:7 screen
// 1344 px across; every size below is in its px, scaled to the screen's width
// (the tablet's 16:10 screen is as wide, and taller). The theme is the battle
// management system's own (SETTINGS > COLOUR), so both devices look alike.
#define DESIGN_W 1344
#define EDGE_U 16
// A chrome part's group reaches this far past what it draws (FUNC(chrome)): room
// for the unread dot, nothing more - every press outside a part is the map's.
#define PART_PAD_U 4
// The compass top left and CENTRE ON ME beside it in the top bar; the zoom
// pill (+ over -) under the bar down the left, when turned on.
#define BTN_U 56
#define BTN_GAP_U 12
#define BTN_ICON_K 0.55
#define ZOOM_BELOW_U 56
// A button over the map stands on the theme's ground at this opacity.
#define BTN_ALPHA 0.35
// The disc texture's disc fills this share of its square (art/bft/member_disc_ca.png, measured).
#define DISC_FILL 0.42
#define DISC_TEX QPATHTOEF(bft,data\member_disc_ca.paa)
// The app icons across the top, bare; the apps button far right on a dark square.
#define TOOL_TOP_U 6
#define TOOL_U 58
#define TOOL_GAP_U 6
#define TOOL_ICON_K 0.6
#define MENU_BOX_U 64
// The MENU's tiles (FUNC(menuDraw)): the icon this many text lines tall; at
// least this many tiles across.
#define MENU_TILE_ICON_K 2
#define MENU_TILE_MIN_COLS 2
// The unread dot on CHAT.
#define BADGE_U 22
// THE BATTERY, left of the icons: the power addon's level (tacbft_power_fnc_level,
// 0..1, -1 batteries off); hidden without it. Amber when low, red only when flat.
#define BATT_ICON QPATHTOEF(devices,data\status_batt_ca.paa)
// The heading in the top bar, left of the battery (FUNC(chrome), FUNC(chromeTick)).
// Their boxes are as wide as the widest text, measured at the one text size,
// over this share (tacbft_tacpad_fnc_retext fits a line to 0.95 of its box).
#define HDG_WIDEST "000"
#define TOP_TEXT_FIT_K 0.9
// The ATAK's one text size, in the screen's design px (FUNC(chrome)): half a
// 64 px button, so every phone's screen has the same share (24: "too small",
// S20 and S23, user 2026-12-24).
#define ATAK_TEXT_U 32
// The readout and the squad list (32: "too huge", user 2026-12-24).
#define ATAK_LIST_U 24
// Both follow the player's Text size (tacbft_tacpad_textScale), 1 at its default.
#define ATAK_TEXT_K (EGVAR(tacpad,textScale) / TEXT_SCALE_DEFAULT)
// A phone's screen height, a share of the room a case is laid in: the S20's
// (its screen 0.405273 of its body 0.690430, devices frames.hpp), both phones.
#define ATAK_SCREEN_SHARE (0.405273 / 0.690430)
// THE BMS HANDHELD'S STATUS BAR on its full screen (FUNC(chrome),
// FUNC(chromeTick)): the walking view's cells (tacbft_devices_fnc_overlayStatus),
// this many lines of text tall; at most this many cells; the icon this share of
// a line, the air after it a share of the icon. An alert's value is red, a
// warning's amber, an empty cell dim.
#define BMS_STATUS_K 1.6
// The gap between the BMS handheld's status bar and the compass row under it.
#define BMS_ROW_GAP_U 2
#define BMS_STATUS_CELLS 7
#define BMS_STATUS_ICON_K 0.9
#define BMS_STATUS_GAP_K 0.3
#define BMS_STATUS_DIM_ALPHA 0.5
// The top bar's ink on a night scheme: this share of the way to white.
#define BAR_NIGHT_LIFT 0.5
#define TOP_HDG "HDG %1°"
#define BATT_LOW 0.2
#define BATT_FLAT 0
#define BATT_AMBER [0.95, 0.70, 0.20, 1]
#define BATT_RED [0.85, 0.20, 0.20, 1]
#define BATT_FORMAT "%1%2"
#define PERCENT 100
// The readout box bottom right (grid; MSL; speed); left
// out when it would take more than this share of the screen's height. The
// mock-up's GPS accuracy is not drawn: the game's GPS has no error to show.
#define READOUT_PAD_U 10
#define READOUT_MAX_K 0.45
#define READOUT_LINES 3
#define READOUT_ALPHA 0.72
#define READOUT_GRID "%1"
#define READOUT_ALT "%1 M MSL"
#define READOUT_SPD "%1 KM/H"
// The box's width is its words' (FUNC(chrome)): the longest each line gets,
// the share of the box the words fill.
#define READOUT_ALT_WIDEST "-9999"
#define READOUT_SPD_WIDEST "9999"
#define READOUT_FIT_K 0.94
#define HEADING_DIGITS 3
#define DEGREES 360
// The radio chips' row, bottom centre, and the SELECT NET keys it answers.
#define NETS_ROW_U 48
// The radio chips' width, and how many stack (FUNC(chrome); one a radio,
// tacbft_devices TABLET_NET_STACK).
#define NET_CHIP_U 240
#define NET_CHIP_ROWS 2
// F1 / F2 step the first radio, F3 / F4 the second (FUNC(radioStep)): the app
// keys below this are radio keys on the ATAK.
#define FKEY_RADIO_KEYS 4
#define NET_KEYS 8
// One pane at a time over the right of the screen, under the icons, to the
// bottom: this share of the width, near-black (the theme's ground at this
// opacity), ruled rows.
#define PANE_K 0.6
// The panels laid out as a phone's list (user, 2026-12-24, DROP HERE's MARKS:
// "that's way too wide"; DRAW, LAYERS: "not space conscious"; "The contact
// app is not scaled right"; on the S20 screenshot: "way to wide poor use of
// space"): each one's pane is as many text heights across as its rows need
// (tacbft_tacpad_fnc_fontH, so it follows the text size; a capital is about
// 0.36 of one) - LAYERS RUNWAYS AND HELIPADS and its tick, CONTACTS a
// callsign and name and MSG; MARKS, DRAW and MAP TOOLS in two columns for the
// 16:7 screen (user, 2026-12-24: "redesign the window to fit the new format of
// the screen"; tacbft_draw LIST_COLUMN_EM): MARKS the eight marks beside the
// label, layer and FROM ME; DRAW the tabs and icons beside the colours and
// sizes; MAP TOOLS the tools beside GO TO GRID - at most PANE_K; and only as
// tall as what is in it (FUNC(panelFit)).
#define PANE_NARROW [["marks", 30], ["draw", 42], ["tools", 30], ["layers", 15], ["contacts", 16]]
// TAC//MSG (CHAT; user, 2026-12-24: "channel, a message preview and a message
// column like it does on every device") asks for its pane as PANE_MSG and, while
// a message is written, PANE_COMPOSE (tacbft_tacpad_fnc_readerGround): the
// opening's whole width right of the left buttons, its three columns side by
// side (FUNC(paneRect)).
#define PANE_TOP_U 76
#define PANE_ALPHA 0.9
#define PANE_MENU "menu"
#define PANEL_HEAD_U 48
#define PANEL_PAD_U 12
// The radio chips are at least this many text lines high. The panes' rows are
// the shell's list rows (layout A, LIST: tacbft_tacpad HOST_LIST, LIST_ROW_ONE,
// LIST_ROW_TWO), set while the full screen is up.
#define ROW_MIN_LINES 1.6
// The slide in: the panel starts this share of its width to the right, faded,
// and arrives in this many seconds.
#define SLIDE_SHIFT_K 0.25
#define SLIDE_TIME 0.15
// A drag of the map past this many px lets go of FOLLOW.
// FOLLOW re-centres once you moved this far (FUNC(follow)).
#define FOLLOW_MOVE_M 0.5
// Seconds between the live parts' redraws (badge, readout, NAV).
#define TICK 0.5
// THE DEVICE KEYS (FUNC(fkey), FUNC(keyDown)): the BMS's binds by name
// (tacbft_devices_button_<name>) and what each is on the ATAK - app keys 1-8
// by slot, the arrows by word; a map tool key and the MSG app as the devices
// addon spells them; a scroll step; how long a walking key waits for the full
// screen to come up.
#define FKEY_BINDS [["F1", 0], ["F2", 1], ["F3", 2], ["F4", 3], ["F5", 4], ["F6", 5], ["F7", 6], ["F8", 7], ["up", "up"], ["down", "down"], ["left", "left"], ["right", "right"]]
#define FKEY_TOOL_PREFIX "tool:"
#define FKEY_MSG_APP "msg"
#define FKEY_OPEN_WAIT 2

// THE BMS HANDHELD BIG (user, 2026-12-24: "what you redesign for the ATAK can
// also be used for the BMS handheld"): with a battle management handheld the
// only device up, the tablet key opens this full screen wearing the
// handheld's own frame (FUNC(bmsOpen), from tacbft_devices_fnc_fullScreen);
// GVAR(bms) is true while it is up. Over its map only CENTRE ON ME and the
// zoom pill; the frame's printed keys are presses (FUNC(bmsKey)).
// The handheld's app keys, F1-F4 (SETTINGS > KEYS, the phone's keys); a
// flight panel's are the flight panels' keys (GVAR(bmsPortrait)).
#define BMS_PHONE_KEY_VARS [QEGVAR(devices,keyF1), QEGVAR(devices,keyF2), QEGVAR(devices,keyF3), QEGVAR(devices,keyF4)]
#define BMS_SIDE_KEY_VARS [QEGVAR(devices,sideF1), QEGVAR(devices,sideF2), QEGVAR(devices,sideF3), QEGVAR(devices,sideF4)]
#define BMS_KEY_VARS ([BMS_PHONE_KEY_VARS, BMS_SIDE_KEY_VARS] select GVAR(bmsPortrait))
// THE PANELS BIG (user, 2026-12-24: "finish"): a BMS Flight Panel or two
// flight panels open the same full screen, wearing the panel's frame stood up
// (two panels: the one with the F keys, on the item's side). A 3:5 screen
// is the 16:7 design stood on its end: a design px is its width over the
// design's height (FUNC(unit)), so the buttons and text are the handheld's
// size. The pane is layout A, LIST across the opening's whole width, its
// lower part (FUNC(paneRect)); the map stays live above it, the buttons in
// its top left (FUNC(chrome)).
// A frame's deviceClass for a panel (tacbft_devices DEVICE_CLASS_PORTRAIT).
#define BMS_PORTRAIT_CLASS "portrait"
#define DESIGN_PORTRAIT_W 588
#define PANE_PORTRAIT_K 0.6
// Its printed keys by the name on the frame (CfgTacbftDevices keys[]): an app
// key by slot, an arrow by word.
#define BMS_PRINTED [["F1", 0], ["F2", 1], ["F3", 2], ["F4", 3], ["UP", "up"], ["DOWN", "down"], ["LEFT", "left"], ["RIGHT", "right"]]
#define BMS_ARROW_HELP [["up", "UP: ZOOM IN"], ["down", "DOWN: ZOOM OUT"], ["left", "LEFT: APP BEFORE"], ["right", "RIGHT: APP AFTER"]]
#define BMS_KEY_HELP "%1: %2"
// LEFT / RIGHT step from the map through these (ATAK ids, FUNC(press)).
#define BMS_CYCLE ["chat", "marks", "draw", "routes", "layers", "tools", "c2", "timer", "reports"]
// A key's app that is an ATAK pane or app here: TAC//MSG is the shared CHAT,
// C2 the squad view, TIMER the ATAK's, REPORTS the card picker (FUNC(appRun)).
#define BMS_KEY_PANES [["msg", "chat"], ["c2", "c2"], ["timer", "timer"], ["reports", "reports"]]
// The map tool key for contacts (tacbft_devices TOOL_KEY_IDS) is the ATAK's CONTACTS.
#define BMS_TOOL_CONTACTS "contacts"
// The marks in the battle management system's own colours on its map.
#define MARK_FILLS_SCREEN ([MARK_FILLS_NOW, createHashMap] select GVAR(bms))

// THE PRESSES. Round buttons; the tool row; the menu's apps. A "panel" app is a
// panel of this addon (drawn here or by a reused tool panel); an "app" runs the
// mod's existing app (FUNC(appRun)).
#define ICON_KEYS(NAME) QPATHTOEF(devices,data\keys\NAME)
#define BTN_COMPASS ["compass", "HEADING LINE", QPATHTOEF(devices,data\nav_arrow_ca.paa)]
#define BTN_CENTRE ["centre", "CENTRE ON ME", QPATHTOEF(devices,data\status_centre_ca.paa)]
// ACE: your own ACE report, MY STATUS (tacbft_app_squad), by CENTRE ON ME.
#define ACE_ID "ace"
#define ACE_APP "mystatus"
#define ACE_HELP "MY ACE REPORT"
#define BTN_ACE [ACE_ID, "ACE"]
#define BTN_ZOOM [["zoomIn", "ZOOM IN", ICON_KEYS(zoom_in_ca.paa)], ["zoomOut", "ZOOM OUT", ICON_KEYS(zoom_out_ca.paa)]]
// Left to right; MENU is drawn last, far right, on its square.
#define TOOL_ROW ["chat", "contacts", "routes", "marks", "draw", "layers", "tools"]
#define MENU_ITEM ["menu", "MENU", ICON_KEYS(menu_ca.paa), "panel"]
#define APPS [ \
    ["chat", "CHAT", ICON_KEYS(msg_ca.paa), "app"], \
    ["contacts", "CONTACTS", ICON_KEYS(contacts_ca.paa), "panel"], \
    ["marks", "MARKS", ICON_KEYS(drop_ca.paa), "panel"], \
    ["draw", "DRAW", ICON_KEYS(draw_ca.paa), "panel"], \
    ["routes", "ROUTES", ICON_KEYS(nav_ca.paa), "panel"], \
    ["layers", "LAYERS", ICON_KEYS(layers_ca.paa), "panel"], \
    ["nav", "NAV", QPATHTOEF(devices,data\nav_arrow_ca.paa), "panel"], \
    ["c2", "C2", ICON_KEYS(c2_ca.paa), "app"], \
    ["reports", "REPORTS", ICON_KEYS(log_ca.paa), "app"], \
    ["tools", "MAP TOOLS", ICON_KEYS(tools_ca.paa), "panel"], \
    ["timer", "TIMER", ICON_KEYS(timer_ca.paa), "app"], \
    ["settings", "SETTINGS", ICON_KEYS(settings_ca.paa), "panel"] \
]
// The panels that are the tablet's MAP FIRST tool panels (tacbft_devices
// mfTools: draw quickPanel, bar, navPanel, rbPanel, toolsPanel; bft layersPanel),
// drawn into this addon's panel: ATAK id -> [mfTools ids].
#define TOOL_PANELS [["marks", ["drop"]], ["draw", ["draw"]], ["routes", ["nav"]], ["layers", ["layers"]], ["tools", ["tools", "rb"]]]
// What the mod's apps are called (tacbft_tacpad registry, messaging cards).
#define APP_C2 "c2"
#define APP_TIMER "timer"
#define APP_READER "reader"
// TAC//C2 on the ATAK is the squad view only (user, 2026-12-24); tacbft_c2_fnc_viewNow honours it.
#define C2_VIEW_SQUAD "squad"

#define KEY_BUTTON_CLASS QEGVAR(devices,keyButton)

// The panels' words.
#define PANEL_CLOSE "X"
#define WORD_NONE "NOT IN THIS MISSION"
#define WORD_NOBODY "NOBODY"
#define WORD_MSG "MSG"
// CHAT is TAC//MSG, the shell's reader in its list-host layout (tacbft_tacpad_fnc_readerPhone), its words there.
#define TAB_GENERAL "GENERAL"
#define TAB_COLOUR "COLOUR"
// The battle management system's own colour page (tacbft_tacpad_apps
// SETTINGS, section "colour"), opened alone in the ATAK's pane.
#define APP_SETTINGS "settings"
#define SETTINGS_COLOUR "colour"

// DISPLAYS AND CONTROLS. The full screen is a dialog and the shell's host; its
// map carries the host map's idc. The walking view is a title layer.
#define IDD_SCREEN 8960
#define IDD_WALK 8961
#define IDC_BACKDROP 8962
#define IDC_FRAME 8963
#define IDC_WALK_MAP 8964
#define IDC_WALK_FRAME 8965
#define WALK_LAYER QGVAR(walk)
// The case over the walking map, a layer of its own above it (FUNC(walkTick)).
#define WALK_TOP_LAYER QGVAR(walkTop)
#define IDD_WALK_TOP 8966
#define IDC_WALK_TOP_FRAME 8967
// The walking map runs this far past the case's opening, under the case on top.
#define WALK_MAP_BLEED_PX 6
// F7 / F8 on a two-answer question: askKey's LEFT and RIGHT (tacbft_tacpad_fnc_askKey).
#define FKEY_ASK_YES 4
#define FKEY_ASK_NO 5
