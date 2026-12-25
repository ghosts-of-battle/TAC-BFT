#define COMPONENT devices
#define COMPONENT_BEAUTIFIED Devices
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_DEVICES
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_DEVICES
    #define DEBUG_SETTINGS DEBUG_SETTINGS_DEVICES
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

// The shell's geometry and host macros - HOST_NATIVE and friends. The shell's
// own script_component.hpp is NOT included: it defines COMPONENT, which would
// redirect every PREP in this addon into the shell's folder.
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// DIK_F1 and friends for the frame's keys. TAC-BFT's macro header does not pull
// these in; without it DIK_F1 compiles as an undefined variable, not a key.
#include "\a3\ui_f\hpp\definedikcodes.inc"

// A text box, and the style bit that makes it multi-line - FUNC(keyDown) leaves
// the arrows and Enter to a box that has focus.
#ifndef CT_EDIT
    #define CT_EDIT 2
#endif
#ifndef ST_MULTI
    #define ST_MULTI 16
#endif

// THE TABLET DIALOG and the two controls it declares.
//
// 51 FOR THE MAP, ON PURPOSE. It is the map control's idc on the vanilla map
// display, and the shell reaches its map with `displayCtrl 51` - so on this
// display the same call finds ours, and the shell never has to know which host
// it is on.
#define IDD_TABLET 8970
#define IDC_TABLET_MAP 51
#define IDC_TABLET_FRAME 8971
#define IDC_TABLET_BACKDROP 8972

// THE KEYS PRINTED ON THE FRAME, as mouse buttons (FUNC(keyButtons)): each
// CfgTacbftDevices keys[] entry names its key, and the name gives the button
// index FUNC(softKey) takes. Large devices print F1-F8 and the four arrows,
// the small ones F1-F4 and the arrows (docs/new/DESIGN_DEVICES.md section 5).
#define SOFT_KEY_COUNT 4
#define KEY_INDEX_LEFT 4
#define KEY_INDEX_RIGHT 5
// Device F5-F8, the large devices' app keys 5-8 (Shift + F1-F4 by default):
// button indices KEY_INDEX_F5 .. KEY_INDEX_F5 + 3.
#define KEY_INDEX_F5 8
#define KEY_NAME_INDEX [["F1", 0], ["F2", 1], ["F3", 2], ["F4", 3], ["LEFT", KEY_INDEX_LEFT], ["RIGHT", KEY_INDEX_RIGHT], ["UP", KEY_INDEX_UP], ["DOWN", KEY_INDEX_DOWN], ["F5", KEY_INDEX_F5], ["F6", KEY_INDEX_F5 + 1], ["F7", KEY_INDEX_F5 + 2], ["F8", KEY_INDEX_F5 + 3]]
// WHAT EACH KEY OPENS, a set per device (user, 2026-12-12: "a place to configure
// the fkeys in the tablet and side and phone devices"): the tablets' F1-F8, the
// phone's F1-F4, the side devices' F1-F4 (FUNC(keyValues)). A value is an app id,
// or on the tablets TOOL_KEY_PREFIX and a map tool's id (FUNC(mfRegisterTool)).
#define KEYS_TABLET [GVAR(tabF1), GVAR(tabF2), GVAR(tabF3), GVAR(tabF4), GVAR(tabF5), GVAR(tabF6), GVAR(tabF7), GVAR(tabF8)]
#define KEYS_PHONE [GVAR(keyF1), GVAR(keyF2), GVAR(keyF3), GVAR(keyF4)]
#define KEYS_SIDE [GVAR(sideF1), GVAR(sideF2), GVAR(sideF3), GVAR(sideF4)]
// THE QUICK LOOKS (user, 2026-12-13): the app each of these arrows shows on a
// walking device while it is held, a set for the phone and one for the side
// devices (FUNC(lookValues), FUNC(lookStart)). UP / DOWN zoom (user,
// 2026-12-20; FUNC(overlayZoom)).
#define LOOK_KEYS [KEY_INDEX_LEFT, KEY_INDEX_RIGHT]
#define LOOK_KEY_NAMES ["LEFT", "RIGHT"]
#define LOOKS_PHONE [GVAR(lookLeft), GVAR(lookRight)]
#define LOOKS_SIDE [GVAR(sideLookLeft), GVAR(sideLookRight)]
// The pages a quick look may show that no app key opens.
#define LOOK_PAGE_IDS [NAV_PAGE, "c2"]
#define LOOK_PAGE_NAMES ["Navigation", "TAC//C2"]
// FLIGHT (user, 2026-12-24, two flight panels: "Next one should be like flight
// status info"): tacbft_flight's page, made for the 3:5 panel, while the
// player crews an aircraft. A walking page only, so the walking keys offer it
// (FUNC(appKeyChoices)) and the tablets' do not. The id is tacbft_flight's
// FLIGHT_STATUS_APP.
#define FLIGHT_PAGE "airstatus"
#define WALK_KEY_IDS [FLIGHT_PAGE]
#define WALK_KEY_NAMES ["Flight (in an aircraft)"]
#define TOOL_KEY_PREFIX "tool:"
// The arrows scroll an open screen (FUNC(scrollScreen)): a controls group,
// and the share of its visible height one press moves.
#ifndef CT_CONTROLS_GROUP
    #define CT_CONTROLS_GROUP 15
#endif
#define SCROLL_PAGE 0.75
#define IDC_TABLET_KEY(n) (8973 + (n))

// How far in the map opens: a device in the hand shows the street, not the
// province. ctrlMapScale units; the vanilla map opens at about 0.5.
#define MAP_SCALE_OPEN 0.08

// THE TABLET'S SCREEN (docs/DESIGN_TABLET.md, "Layout"), in design px of its
// 1600 x 1000 screen (16:10 exact, owner 2026-12-06: "there are 3 ratios and
// only 3 ratios"; 1364 x 1000 until then): the device bar, the notification
// line, the live tiles and the rule under them, the map area (the rest) and
// the net row. Every row is its design height over the design screen's, so
// the tablet, vehicle and flight screens - one size - keep the proportions.
#define TABLET_DESIGN_W 1600
#define TABLET_DESIGN_H 1000
#define TABLET_ROW_BAR 34
#define TABLET_ROW_NOTIFY 30
// THE LIVE TILES (user, 2026-12-24: "the live tiles across the top that can be
// configured. Clicking on the live tile takes you to the corresponding
// application"): a row under the notification line, while Show live tiles is on
// (tacbft_tacpad_apps_show_tiles; tacbft_tacpad_apps_fnc_panelTiles draws it).
#define TABLET_ROW_TILES 96
// Or a column down the map's left edge, this wide, with Live tiles at = Side
// (tacbft_tacpad_apps_tilePlace; user, 2026-12-24). A third narrower than it was
// (user, 2026-12-24: "that bar with the icons on the left does not need to be
// that wide").
#define TABLET_COL_TILES 200
// The ATAK's radio chips, stacked (FUNC(tabletNets) 3rd arg): one a radio, at most this many.
#define TABLET_NET_STACK 2
// The ATAK chip's name fills at most this share of its room (FUNC(tabletNets)).
#define NET_CHIP_FIT_K 0.9
// PICTURES (FUNC(picture)): the items with a camera, the wait for the walking
// views to go down (past one OVERLAY_TICK), the file name and the notices.
#define PICTURE_ITEMS ["phone", "flightPhone"]
#define PICTURE_HIDE_WAIT 0.8
#define PICTURE_NAME "tacbft_%1_%2.png"
#define PICTURE_TITLE "PICTURE"
#define PICTURE_SAVED "Saved: %1"
#define PICTURE_OFF "Save pictures is off"
#define PICTURE_NONE "No phone or ATAK"
#define TABLET_TILES_PERIOD 1
// 40 (user, 2026-12-03: "needs to be less tall using up to much screen"; was
// 56, notes 2026-10-30). 32 (user, 2026-12-04: "still too tall"): the row is
// its cells and TABLET_NET_GAP_Y of air each side.
#define TABLET_ROW_NETS 32
#define TABLET_NET_GAP_Y 4
// THE CURSOR STRIP (TAC-BFT docs/layout-cursor-strip/LAYOUT_CURSOR_STRIP.md,
// 2026-12-04): one line over the map's foot - the grid under the cursor, the
// ground's elevation there, and bearing and range to it from own position. It
// replaced the info box over the map: own grid, heading, the date-time group
// and the link pill is the device bar's (FUNC(tabletBar)).
// Design units high: 2.6% of the screen (user, 2026-12-05: "the curser elev
// bas does not need to be thaty tall"; it was 37, 3.7% per the layout doc).
#define TABLET_ROW_CURSOR 26
// The air between a cell's label and its value, in screen pixels.
#define CURSOR_LABEL_AIR_PX 6
// A cell's label and the rules between cells against the text colour.
#define CURSOR_MUTE_ALPHA 0.62
#define CURSOR_NONE "----"
#define MILS_PER_CIRCLE 6400
#define DEGREES_PER_CIRCLE 360
#define BEARING_DIGITS 3
#define MILS_DIGITS 4
#define DEGREE_SIGN (toString [176])
// The device bar's LINK pill: its share of the bar.
#define TABLET_BAR_PILL_W 0.04
#define TABLET_BAR_HDG_W 0.055
// A pill's height against the bar's.
#define TABLET_BAR_PILL_H 0.7
#define PILL_INK [0.05, 0.06, 0.07, 1]
#define MONTHS ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
#define DTG_DIGITS 2
#define CENTURY 100
// Air inside a row, and the widest a net cell is allowed to grow.
#define TABLET_GAP 8
#define TABLET_NET_CELL_MAX_W 180
// The device bar's columns and the notification line's two edge columns, as
// fractions of the row's width: brand | facts | clock | facts | device | MENU
// | PAC | ESC CLOSES, and count | newest | time.
#define TABLET_BAR_BRAND_W 0.09
#define TABLET_BAR_ESC_W 0.09
// The bar's right block - the device's name, with room for the battery - sits
// just left of MENU and ESC CLOSES; the left block takes the rest.
// (0.22 left the right-hand facts a tenth of the bar and they wrapped under
// the clock - user, 2026-10-31: "wrapping?")
#define TABLET_BAR_DEVICE_W 0.12
// MENU (user, 2026-10-30: "add a menu icon to get to each app and settings"):
// the word, a hotspot, opens the menu app (tacbft_tacpad_apps_fnc_appMenu).
#define TABLET_BAR_MENU_W 0.05
#define TABLET_BAR_MENU "MENU"
#define TABLET_MENU_APP "menu"
// PAC (user, 2026-11-01: "make pac a button between menu and esc closes, move
// uav and menu left"): the word, a hotspot, between MENU and ESC CLOSES; it
// opens the PAC app, and the tablet's tile row no longer carries the PAC tile.
// MY STATUS (user, 2026-12-13: "add a button for personal status"): a hotspot left
// of the device's name; it opens tacbft_app_squad's own ACE report.
#define TABLET_BAR_STATUS_W 0.06
#define TABLET_BAR_STATUS "MY STATUS"
#define TABLET_STATUS_APP "mystatus"
// ADMIN, beside MY STATUS, for admins only: the admin panel is a button, not
// an app (user, 2026-12-20: "a button on the top bar and not an app").
#define TABLET_BAR_ADMIN_W 0.04
#define TABLET_BAR_ADMIN "ADMIN"
#define TABLET_ADMIN_APP "adminpanel"
// SQUAD, beside MY STATUS: on the tablet a button, not an app (user, 2026-12-22:
// "it needs to be a button up top and not an app"). Not in MENU, MORE or the
// tablet's keys; the phone and side devices keep its page.
#define TABLET_BAR_SQUAD_W 0.045
#define TABLET_BAR_SQUAD "SQUAD"
#define TABLET_SQUAD_APP "squad"
#define TABLET_BAR_PAC_W 0.035
#define TABLET_BAR_PAC "PAC"
#define TABLET_PAC_APP "pac"
// The clock stands in the middle of the bar (user, 2026-10-30: "move time to
// center"); the facts split either side of it.
#define TABLET_BAR_CLOCK_W 0.13
// The unseen count's cell: 42 design px, the accent block in the design.
#define TABLET_NOTIFY_COUNT_W 0.031
#define TABLET_NOTIFY_TIME_W 0.07
// Between the line's title and its text, and after a text cut to fit.
#define NOTIFY_AIR "   "
#define NOTIFY_CUT ".."
// Seconds between redraws of the rows, and of the tiles in their row - the
// tiles' own period on the vanilla map (tacpad_apps registers them at 2).
#define TABLET_TICK 0.5
// Seconds after the tablet reopens that the app it had open comes back.
#define REOPEN_APP_DELAY 0.3

// MAP FIRST (docs/new/PLAN_ATAK_STYLE.md; owner 2026-12-12): THE tablet design,
// the only one (user, 2026-12-12: "the old design is not part of the new
// design"). On every 16:10 tablet (TABLET_DEVICES: large, UAV, vehicle with its
// flight frame, RDC). The map fills the screen and everything else floats over
// it. The phone and the side devices keep their layout.
// The hint strip on the key edge (the plan's screen zones): 56 design units
// across, what each key does in it, always shown, over at most this many lines.
// As wide as the owner's line on his screenshot (2026-12-13: "2 ch less wide ...
// no wider than this"; was 168; 2026-12-20: "a little less wide 2 ch maybe";
// was 126; 2026-12-24: "sidebar with the icons is too big", was 111), at any
// text size. The frame prints the key's name, so the label does not.
#define MAP_FIRST_STRIP_U 84
// With the key labels icons only (KEY_STYLE_ICON): an icon and its margins.
#define MAP_FIRST_STRIP_ICON_U 52
#define MAP_FIRST_STRIP_BOTTOM_U 64
#define MAP_FIRST_HINT_LINES 3
#define MAP_FIRST_HINT_PAD_U 6
#define MAP_FIRST_HINT_FONT FONT_LABEL
// The words under a key's label (MORE's page); the share of a cell's height its
// words keep over it; how much of a label's box its letters may fill.
#define MAP_FIRST_UNDER_FONT "RobotoCondensedLight"
#define HINT_WORD_SHARE 0.5
#define HINT_FIT_K 0.94
// A key icon's hover help (FUNC(hintDraw)): the key, then what it does.
#define HINT_HELP_FORMAT "%1: %2"
// What floats over MAP FIRST's map (FUNC(mfFloat)), in design units: this far
// in from the map's edges, this much air between pieces.
#define MF_EDGE_U 16
#define MF_GAP_U 8
// The crosshair, top left: lit while the map keeps you in the middle. A press puts
// you back there; moving the map yourself lets go. Kept in the profile. The symbol's
// share of the button (tools/gen_status_icons.py draws it).
#define MF_CENTRE_U 56
#define MF_CENTRE_K 0.7
#define MF_CENTRE_TEX QPATHTOF(data\status_centre_ca.paa)
#define MF_FOLLOW_PROFILE "tacbft_devices_mapFollow"
// A following map whose middle is this many screen pixels off you was moved by
// the player.
// FOLLOW re-centres once you moved this far (FUNC(mfFollow)).
#define MF_FOLLOW_MOVE_M 0.5
#define MF_TEXT TEXT_BODY
// THE MAP TOOLS (FUNC(mfRegisterTool)) open from the tablet's F keys; MORE turns
// the keys to the apps and tools not on one (FUNC(keyPage)). There is no column
// of buttons on the map (user, 2026-12-12). One pane at a time.
#define MF_TOOL_MORE "more"
// DRAW lays its bar out to the height it gets; every other pane scrolls.
#define MF_TOOL_DRAW "draw"
// The flyout: its width in design units unless the tool sets one, a row of a
// list flyout.
#define MF_FLY_W_U 340
#define MF_FLY_ROW_U 34
// App panes (FUNC(mfPaneRect)): SIDE about a third of the map, WIDE with a strip
// of live map left of it.
#define MF_PANE_SIDE_U 520
// WIDE leaves the details drawer's width of map (user, 2026-12-13: "make wider";
// was 1000).
#define MF_PANE_WIDE_U 1110
// MSG, read or written, runs to the map's left edge: the whole screen
// (FUNC(mfPaneRect); user, 2026-12-24).
// UP / DOWN zoom the map by MF_ZOOM_K with no pane open (FUNC(mfKey)).
#define MF_HINT_MORE "MORE"
// "1/3": one of how many, short enough for a key (user, 2026-12-24: "it
// should be like one of how many").
#define MF_HINT_PAGE "%1/%2"
#define MF_HINT_ZOOM ["ZOOM IN", "ZOOM OUT"]
#define MF_ZOOM_K 0.7
// An open pane app's layer (FUNC(mfPaneDraw), step 15): the pick's ring in
// pixels and its inner ring's part, the label's gap below it, marks' dot.
#define MF_PANE_PICK_PX 22
#define MF_PANE_PICK_INNER 0.55
#define MF_PANE_LABEL_PX 14
#define MF_PANE_DOT_PX 12
#define MF_PANE_TEXT 0.045
#define MF_PANE_FONT "RobotoCondensedBold"
#define MF_PANE_DOT "\a3\ui_f\data\map\markers\military\dot_ca.paa"
#define MF_PANE_BLANK "#(argb,8,8,3)color(0,0,0,0)"
// The RADIO app's id (TFAR, ACRE and TAC-VOIP all register "radio") and its
// talker's label.
#define RADIO_PANE_APP "radio"
#define MF_PANE_TALKING "TX"
// MORE's pages (FUNC(mfTiles)): the apps left out (the MENU drop-down and the
// reader, which is the MSG tile), and TAC-BFT's own, which come first.
#define MF_MORE_SKIP ["menu", "reader", TABLET_STATUS_APP, TABLET_ADMIN_APP, TABLET_SQUAD_APP]
#define MF_FLIGHT_APPS ["airtask", "airspace", "airthreat"]
#define MF_OWN_APPS (["c2", "vehicle", "weather", "timer", "radio", "msg", "arty", "medic", "log", "squad", "atragmx", "rangecard", "settings", "airboard"] + MF_FLIGHT_APPS)
// The contacts drawer's range and bearing column (FUNC(mfContacts)).
#define MF_CONTACT_RB_W_U 160
// DRAW, MAP TOOLS, DROP MARK, RANGE LINE and NAV: wide enough for two buttons of
// whole words at the one text size. DRAW's rows stay as tall as the map's
// height takes (tacbft_draw_fnc_bar).
#define MF_WIDE_FLY_W_U 420

// THE DETAILS DRAWER (step 9): on the map's left under the top left, for the
// one thing selected - a tap on a track or drawing, or DETAILS on the radial.
// Its lines, then its actions (the radial's). The selection is ringed in the
// accent, this many pixels out.
#define MF_DRAWER_W_U 340
#define MF_DRAWER_ROW_U 30
#define MF_SELECT_PX 18
#define MF_DRAWER_CLOSE "X"
// The radial's words the drawer reads (tacbft_tacpad RADIAL_DETAILS, RADIAL_KIND_POINT).
#define MF_RADIAL_DETAILS "DETAILS"
#define MF_KIND_POINT "point"

// THE ACCENT (the plan's rules): own mark, nav and range lines and the
// selection. White, the ink, by default - never an APP-6 colour, so "you" is
// never read as a mark; amber is the setting's other choice.
#define MF_ACCENTS [[1, 1, 1, 1], [0.878, 0.663, 0.231, 1]]
#define MF_ACCENT_NAMES ["White", "Amber"]

// THE READOUT over the map's foot, in two groups: you on the left, the cursor on
// the right, this share of the row between them. A cell: key, label, its width
// against the others (the longest value it shows).
#define MF_CURSOR_CELLS [["ownGrid", "YOU", 1], ["alt", "ALT", 0.75], ["hdg", "HDG", 0.65], ["spd", "SPD", 0.9], ["grid", "CURSOR", 1.2], ["elev", "ELEV", 0.85], ["brg", "BRG", 1.15], ["rng", "RNG", 0.85]]
#define MF_CURSOR_GROUP 4
#define MF_CURSOR_GAP_K 0.04
// THE WEATHER at the notification row's right (user, 2026-12-12), its share of
// the row.
#define TABLET_NOTIFY_WX_W 0.3
#define WEATHER_APP "weather"
#define WEATHER_LINE "%1   %2   %3 C"

// THE FRAMES THE TABLET DIALOG WEARS. Each gets the tablet screen's rows; the
// phone and the side devices are the walking view only (FUNC(open) refuses
// them), and their settings live in the tablet's SETTINGS > PHONE.
#define TABLET_DEVICES ["large", "uav", "vehicle", "rdc"]
#define VEHICLE_DEVICE "vehicle"
// THE FLIGHT FRAME (docs/new/DESIGN_DEVICES.md view 5): the vehicle tablet
// opened in an aircraft wears it (FUNC(frameClass)); same screen, keys along
// the bottom. The vehicle frame's old 30% stretch (2026-10-24) went with the
// 2026-12-06 frames: a stretched screen is not one of the three ratios.
#define FLIGHT_FRAME "flight"
// THE BOAT FRAME: the vehicle tablet in a boat or a sub wears the user's grey
// maritime frame (user, 2026-12-24, art/boat_tablet: "device for boats and
// subs"). Which boats have one: CfgTacbftVehicles.
#define BOAT_FRAME "boat"
#define BOAT_KIND "Ship"
// What is not a vehicle to the vehicle tablet, though the engine files it under
// LandVehicle or Air: a mortar, an HMG or AT tripod, and a parachute canopy.
#define VEHICLE_TABLET_EXCLUDED ["StaticWeapon", "ParachuteBase"]
// A firing-from-vehicle seat that is still crew - the front seat - when its turret
// config sets one of these (FUNC(crewSeat)).
#define CREW_FRONT_SEAT_FLAGS ["primaryObserver", "isCopilot"]
// THE VEHICLES WITH A SYSTEM and their seats: CfgTacbftVehicles, the mod's
// (CfgTacbftVehicles.hpp, cTab's list) and the mission's tac\bft\vehicles.hpp
// (FUNC(vehicleSystemSeats), FUNC(crewSeat)).
#define CFG_TACBFT_VEHICLES "CfgTacbftVehicles"
// THE FRONT SEAT among the passenger seats (seat word front): with one cargo
// compartment and fewer passenger seats than this, all of them (cTab's rule).
#define CREW_CARGO_SMALL 5
// A passenger whose eyes are within this many metres, front to back, of the
// driver's sits in the driver's row: the front seat (FUNC(crewSeat)).
#define CREW_FRONT_ROW_M 0.6
// What the device bar calls each one. The vehicle's reads "VEHICLE . <name>".
#define DEVICE_NAMES [["large", "TABLET"], ["uav", "UAV TABLET"], ["vehicle", "VEHICLE"]]
// The separator the bar and the rail use; one code point, written as a number
// so the file stays ASCII.
#define MIDDOT (toString [183])

// ON BOARD: a seat's role from fullCrew, as the rail prints it. A turret that
// is a person turret (firing from vehicle) is a passenger, not a gunner.
#define SEAT_ROLES [["driver", "DRV"], ["commander", "CMDR"], ["gunner", "GNR"], ["turret", "GNR"], ["cargo", "PAX"]]
#define SEAT_PAX "PAX"
#define SEAT_ORDER ["CMDR", "DRV", "GNR", SEAT_PAX]
// ON BOARD's columns, as fractions of the rail's width: the name ends at the
// first, the seat at the second, the talk flag takes the rest. Text at the tile
// band's size, as the squad rail sets it; the status icon is this much of a row.
#define ONBOARD_NAME_END 0.58
#define ONBOARD_SEAT_END 0.78
#define ONBOARD_TEXT 0.7
#define ONBOARD_ICON_ROW 0.62
// The scrolling body's bar, in pixels, which the flag column stops short of.
#define ONBOARD_SCROLL_PX 14
// Health under which a man reads wounded, in percent - the squad rail's line.
#define ONBOARD_WIA_PCT 75
// The squad rail's medical icons, so the two rails read the same.
#define ICON_OK QPATHTOEF(tacpad_apps,data\medical\ok_green.paa)
#define ICON_WIA QPATHTOEF(tacpad_apps,data\medical\bleeding_red.paa)
#define ICON_UNCON QPATHTOEF(tacpad_apps,data\medical\unconscious_white.paa)
#define ICON_KIA QPATHTOEF(tacpad_apps,data\medical\dead.paa)

// A man's state on board, as FUNC(vehicleSeats) reads it and both the ON BOARD
// rail (as an icon) and VEHICLE STATUS (as a word) draw it.
#define CREW_OK "OK"
#define CREW_WIA "WIA"
#define CREW_UNCON "UNCON"
#define CREW_KIA "KIA"
#define CREW_ICONS [[CREW_OK, ICON_OK], [CREW_WIA, ICON_WIA], [CREW_UNCON, ICON_UNCON], [CREW_KIA, ICON_KIA]]
// Worst first, for VEHICLE STATUS's hurt passengers.
#define CREW_SEVERITY [CREW_KIA, CREW_UNCON, CREW_WIA, CREW_OK]

// VEHICLE STATUS (FUNC(appVehicle)): the vehicle tablet's own app. Registered
// with the shell only while the vehicle tablet is the host (FUNC(onLoad) /
// FUNC(onUnload)), so the large and UAV tablets, the phone and the native map
// never have it - not as a tile, not on an F-key, not in the arrows' ring.
#define VEHICLE_APP "vehicle"
#define VEHICLE_APP_TITLE "VEHICLE STATUS"
// The page's width, as a fraction of the map area; its height is measured off
// its rows, at most the whole map area. Rows kept back for the header strip
// and the air under the last row.
#define VEHICLE_APP_W 0.96
#define VEHICLE_APP_SPARE_ROWS 3.5
// THE COLUMNS ARE AS WIDE AS THEIR WORDS (user, 2026-12-24, flight tablet:
// "the vehicle status screen is still too squished up"): DAMAGE + FUEL,
// AMMUNITION + COUNTERMEASURES, APS + VOICE NETS + CREW each measured
// (FUNC(vehicleMeasure)), side by side while they fit, the next one under
// them when it does not - the side pane is one column - and the page scrolls.
// Bands of columns stand this many rows apart.
#define VEHICLE_BAND_GAP_ROWS 0.5
// Seconds between redraws while it is open; it stops when it closes.
#define VEHICLE_APP_TICK 2
// A section head is a row, its 2 px rule and a little air; a gap half a row.
#define VEHICLE_HEAD_ROWS 1.3
#define VEHICLE_GAP_ROWS 0.5
// Type sizes, as multiples of the shell's body size.
#define VEHICLE_TEXT_ROW TEXT_BODY
#define VEHICLE_TEXT_STRIP TEXT_TITLE
// A ROW IS ITS TEXT LINE PLUS AIR (tacbft_tacpad_fnc_textH), never less than
// the shell's list row. The list row alone is a share of the host's height,
// and the flight frame's screen is short: its rows were shorter than their
// words.
#define VEHICLE_ROW_AIR_PX 8
#define VEHICLE_ROW_H ((([VEHICLE_TEXT_ROW] call EFUNC(tacpad,textH)) + VEHICLE_ROW_AIR_PX * pixelH) max (ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H))
// A bar row: its label as wide as the column's widest bar label, its value as
// wide as the widest bar value, the bar between, never under this in px; the
// bar is this much of the row tall.
#define VEHICLE_BAR_MIN_PX 40
#define VEHICLE_BAR_ROW 0.42
// A row's value has what its label leaves; in a column narrower than its
// words, at most this much of the line and the label the rest. A line cut to
// fit ends in the mark (FUNC(vehicleColumn), 2026-12-24).
#define VEHICLE_VALUE_MAX 0.6
#define VEHICLE_CUT_MARK "."
// A magazine row is indented this many pads more.
#define VEHICLE_INDENT_PADS 3

// A LINE'S TONE. Green and amber are the theme's fixed swatches; red is the
// accent, which is only red on some schemes (tan on the default TAC-BFT NIGHT,
// lime on OLIVE) - so red is never a hue alone. TONE_ALERT is not a theme
// token: FUNC(vehicleColumn) draws it as an inverted block, the accent filled
// behind the value and the value in the ground colour, the way the tile band
// draws "alert", and the value carries a word as well. Swatch tones are fills
// only - a small square beside an ink value, a filled bar - never text.
#define TONE_OK "swatchGreen"
#define TONE_WARN "swatchYellow"
#define TONE_ALERT "alert"
// The swatch square beside a value, and the alert block behind one, as
// fractions of a row's height.
#define VEHICLE_SWATCH_ROW 0.42
#define VEHICLE_BLOCK_ROW 0.82
// The words a red value carries.
#define WORD_DAMAGE_ALERT "CRIT"
#define WORD_FUEL_ALERT "LOW"
#define WORD_EMPTY "EMPTY"

// DAMAGE BY PART: getAllHitPointsDamage's names, lower case, sorted into
// groups by the first group whose fragment a name contains - so the commander's
// sight (hitcomgun) is OPTICS before GUN could claim it. The last group's ""
// takes whatever is left. Lights (and the engine's own # names) are not parts.
#define DAMAGE_GROUPS [ \
    ["HULL", ["hithull", "hitbody"]], \
    ["ENGINE", ["engine"]], \
    ["FUEL", ["fuel"]], \
    ["OPTICS", ["hitcom", "optic", "sight", "periscope"]], \
    ["TURRET", ["turret"]], \
    ["GUN", ["gun"]], \
    ["TRACKS", ["track"]], \
    ["WHEELS", ["wheel"]], \
    ["ROTORS", ["rotor"]], \
    ["AVIONICS", ["avionics", "missiles"]], \
    ["CONTROLS", ["hydraulic", "aileron", "rudder", "elevator", "transmission", "starter", "winch"]], \
    ["ARMOUR", ["era", "slat"]], \
    ["GLASS", ["glass"]], \
    ["OTHER", [""]] \
]
#define DAMAGE_SKIP ["light", "#"]
// Damage at which a part reads amber, and red.
#define DAMAGE_WARN 0.25
#define DAMAGE_ALERT 0.75

// FUEL. Below these it reads amber, then red.
// The fuel limits are the player's (tacbft_devices_vehicleFuelLow, _Critical;
// SETTINGS > VEHICLE), stepped by VEHICLE_FUEL_STEP between these.
#define VEHICLE_FUEL_MIN 0.05
#define VEHICLE_FUEL_MAX 0.95
// FUEL LOW and FUEL CRITICAL by default: green over 60%, yellow to 30%, red at
// 30% and under (user, 2026-12-24).
#define VEHICLE_FUEL_LOW_DEFAULT 0.6
#define VEHICLE_FUEL_CRITICAL_DEFAULT 0.3
// The fuel's colours on the VEHICLE tile: the tiles' fixed green and amber, and red.
#define FUEL_RGBA_OK [0.25, 0.75, 0.45, 1]
#define FUEL_RGBA_LOW [0.85, 0.65, 0.15, 1]
#define FUEL_RGBA_CRITICAL [0.85, 0.2, 0.1, 1]
#define VEHICLE_FUEL_STEP 0.05
// THE RANGE IS MEASURED, NOT CONFIGURED: fuel burnt over ground covered since
// the last fill (FUNC(vehicleFuel)). It is given once this much fuel is gone
// over this many metres; a fuel rise of more than the epsilon is a refill.
#define FUEL_SAMPLE_MIN 0.01
#define RANGE_SAMPLE_MIN_M 500
#define FUEL_REFILL_EPS 0.005
#define METRES_PER_KM 1000

// COUNTERMEASURES: a magazine's ammunition simulation says what it is.
#define SIM_FLARE ["shotcm"]
#define SIM_SMOKE ["shotsmoke", "shotsmokex"]
// A vehicle smoke launcher's ammunition is shotCM like a flare's, so the
// launcher that takes the magazine (or the ammo's own muzzle effect) is what
// tells them apart.
#define SMOKE_LAUNCHER_WEAPON "SmokeLauncher"
#define SMOKE_LAUNCHER_EFFECT "smokelauncher"
// The driver's seat is turret [-1] to magazinesAllTurrets; on an aircraft it
// is the pilot's, with the guns, pylons and flares that come with it.
#define TURRET_DRIVER [-1]
#define TURRET_LABEL_DRIVER "DRIVER"
#define TURRET_LABEL_PILOT "PILOT"
#define VEHICLE_KIND_AIR "Air"

// APS, read off the vehicle (tacbft_aps): its "no fit" value.
#define APS_FIT_NONE "NONE"


// Devices drawn with the same screen size, frames however different
// (FUNC(layout)): each takes the smallest screen any of them fits at, so the
// flight frame, the tallest, sets it (docs/new/DESIGN_DEVICES.md section 1).
#define SCREEN_MATCH ["large", "uav", "vehicle", FLIGHT_FRAME, BOAT_FRAME]
// The engine trait that makes a player the UAV operator, and the tablet he gets.
#define UAV_TRAIT "UAVHacker"
#define UAV_DEVICE "uav"
#define LARGE_DEVICE "large"
// THE RDC (user, 2026-10-30: "make an rdc"): Persistent Systems' Rugged
// Display Controller, the MPU5's chest screen - a GPS-slot item like the phone
// (its walking view sits where the phone's does) that is also the tablet the
// carrier opens: a 16:9 screen, A B X Y for F1-F4, the two sticks for the
// arrows. Its frame is the MPU5 asset's own paint (tools/gen_rdc_src.py).
#define RDC_DEVICE "rdc"
// Which frame the tablet wears (tacbft_devices_tabletFrame; user, 2026-10-21:
// "a way to toggle between the large and uav tablet"): the carried RDC, else
// the UAV skill's choice, or any frame outright.
#define TABLET_FRAME_AUTO "auto"
#define TABLET_FRAME_IDS [TABLET_FRAME_AUTO, LARGE_DEVICE, UAV_DEVICE, RDC_DEVICE]
#define TABLET_FRAME_NAMES ["Auto (carried RDC, else UAV skill decides)", "Large tablet", "UAV tablet (grips)", "RDC (MPU5 chest screen)"]
// THE NIGHT FRAME (FUNC(frameTexture); user, 2026-12-20: "night version of
// each device and tablet and make sure the f keys are back lit"): every frame
// has a dark copy with its keys lit (CfgTacbftDevices frameNight). Auto wears
// it while the sun is down, as the watch's backlight goes on (wrist NIGHT_SUN).
#define FRAME_LIGHT_AUTO "auto"
#define FRAME_LIGHT_DAY "day"
#define FRAME_LIGHT_NIGHT "night"
#define FRAME_LIGHT_IDS [FRAME_LIGHT_AUTO, FRAME_LIGHT_DAY, FRAME_LIGHT_NIGHT]
#define FRAME_LIGHT_NAMES ["Auto (night frame after dark)", "Day frame", "Night frame"]
#define FRAME_NIGHT_SUN 0.5

// The walking view's map zoom is the player's: tacbft_devices_phoneZoom.
// The player's own marker on that map is tacbft_bft's, like everyone else's:
// the extra tan man icon this addon drew over it is gone (user, 2026-10-22:
// "you added a second icon over the bft icon, remove the tan one").

// THE WALKING VIEW: the phone and the side devices, as a title layer rather
// than a dialog - read-only, over the world, up while the item is assigned.
// A title layer takes no clicks and sits over everything, so it is taken DOWN
// whenever a dialog or the map is up (see FUNC(overlayTick)), and down at
// mission end, because a named layer outlives the mission on its own.
#define IDD_OVERLAY 8980
#define IDC_OVERLAY_GROUND 8981
#define IDC_OVERLAY_MAP 8982
// The walking view's maps: one, the paper map in every scheme (user,
// 2026-12-04: a dark one for the night schemes hid the terrain - removed).
#define OVERLAY_MAP_IDCS [IDC_OVERLAY_MAP]
#define IDC_OVERLAY_FRAME 8983
// The call strip (rings, a live call, quick add) and the grid readout, both
// over the map: there is no status row or notification line any more (user,
// 2026-10-21).
#define IDC_OVERLAY_CALL 8985
// THE QUICK-ANSWER STRIP (user, 2026-11-06: "the choice should be displayed on
// the phone till answered"): what a support asset asks, and its answers on the
// device keys, over the map above the call strip, while a question waits
// (tacbft_tacpad_fnc_askView). Two lines: the question, then what was sent;
// the answers are beside their keys (the key hints).
#define IDC_OVERLAY_ASK 8984
#define ASK_STRIP_LINES 2
// tacbft_tacpad's ASK_MODE_CREW: a crew's list of questions to ask, headed by
// the requester it goes to.
#define ASK_VIEW_CREW "crew"
#define ASK_CREW_HEAD "ASK %1"
// THE STATUS ROW (back 2026-10-21: "more like your old top bar ... minus" the
// notification line): NET (the custom channels still available, %; user: "no
// net number", "reverse the % to available"), MESH, GPS (the grid), MSG. FIRES
// and BATT went: placeholders that only ever said --. JAM and DRONES went
// with EW (user, 2026-12-07); the row keeps room for seven, so another mod
// can add its own cells (GVAR(overlayProviders), GVAR(overlayOrder)).
// SEVEN WITH BATT (user, 2026-10-30: "the battery % on the tablet and phone
// display needs to work"): the battery of the device in use, from the power
// addon (tacbft_power_fnc_level; user, 2026-12-24), amber at this share and
// red at this one; -- with batteries off or no power addon.
#define OVERLAY_STATUS_CELLS 7
#define BATT_ICON "BATT"
// The battery pictures by charge, highest first (FUNC(battIcon)): the nearest
// at or under the level; the last one below everything.
#define BATT_LEVELS [[0.875, QPATHTOF(data\status_batt_100_ca.paa)], [0.625, QPATHTOF(data\status_batt_75_ca.paa)], [0.375, QPATHTOF(data\status_batt_50_ca.paa)], [0.1, QPATHTOF(data\status_batt_25_ca.paa)], [0, QPATHTOF(data\status_batt_0_ca.paa)]]
#define BATT_WARN_K 0.2
#define BATT_ALERT_K 0.05
// A FLAT DEVICE (tacbft_power_fnc_flat): its screen does not come up. False
// without the power addon, so it never keeps a screen down on its own.
#define POWER_NONE -1
#define POWER_FLAT(id,note) (!isNil QEFUNC(power,flat) && {[QUOTE(ADDON) + "_" + (id), note] call OPTFUNC(power,flat)})
#define IDC_OVERLAY_CELL(n) (9030 + (n))
#define IDC_OVERLAY_SQUAD 8986
#define IDC_OVERLAY_SQUAD2 8987
#define IDC_OVERLAY_TALK 8988
// One cell per net button on the page shown (NET_PAGE_SIZE, below). Each net
// cell is the outline under, the label inset over it, the small ear tag
// (L / B / R), the receive-only R and the mute strike. The page marker
// ("2/3") is one more control.
#define OVERLAY_NET_CELLS NET_PAGE_SIZE
#define IDC_OVERLAY_NETPAGE 8989
// The radio rows' names (FUNC(overlayRadioRows)); the rows use net cells 0-11
// (RADIO_OVERLAY_ROWS x RADIO_OVERLAY_CHIPS). Each net cell family is a block
// of 20 from 9500, clear of tacpad's panels (9200-9440) and the cells below.
#define IDC_OVERLAY_RADIONAME(n) (9100 + (n))
#define OVERLAY_RADIO_CELLS 12
#define IDC_OVERLAY_NET(n) (9500 + (n))
#define IDC_OVERLAY_NETEDGE(n) (9520 + (n))
#define IDC_OVERLAY_NETRX(n) (9540 + (n))
#define IDC_OVERLAY_NETMUTE(n) (9560 + (n))
// The receive-only R at the cell's left end (the ear tag has its right end).
#define IDC_OVERLAY_NETRO(n) (9580 + (n))
// The chip's number and its name, coloured apart (FUNC(overlayDraw)).
#define IDC_OVERLAY_NETNUM(n) (9600 + (n))
#define IDC_OVERLAY_NETNAME(n) (9620 + (n))

// The phone's size is the player's (tacbft_devices_phoneFill); the side devices' too.
// Air between the body and the edge of the safe zone it sits against.
#define OVERLAY_MARGIN 0.01
// Seconds between redraws. The rows are a glance, not a clock.
#define OVERLAY_TICK 0.5

// TWO WALKING DEVICES (user, 2026-12-06: "an option to have both left and
// right devices up in a flying view, the side devices, also want a dual
// device option"): slot 0 is the first device, slot 1 the second, each its
// own title layer (overlay.hpp) - the second the same screen under its own
// idd. Two only with a BMS Flight Panels item, one panel on each lower corner,
// the panel with the F keys in slot 0 (FUNC(overlayDevices)).
#define IDD_OVERLAY2 8979
#define OVERLAY_SLOTS 2
#define OVERLAY_LAYERS [QGVAR(overlay), QGVAR(overlay2)]
#define OVERLAY_DISPLAY_VARS [QGVAR(overlayDisplay), QGVAR(overlayDisplay2)]
// THE DEVICE ITEMS (CfgWeapons.hpp), "tacbft_devices_<id>", in the order one
// wins over another (FUNC(overlayItem)), and the walking device each is
// (FUNC(overlayDevice)). The flight items (user, 2026-12-22): the flight
// phone, one flight panel, and two flight panels with the F keys on the left
// or on the right one (user, 2026-12-24; FUNC(overlayDevices)). The infantry
// panels BMS Panel, BMS Panel 2 and BMS Panels (2) are gone (user,
// 2026-12-24: "The flight panels should be the only ones").
#define DEVICE_ITEM_FLY_PHONE "flightPhone"
#define DEVICE_ITEM_FLY_SIDE "flightSide"
#define DEVICE_ITEM_FLY_DUAL_LEFT "flightDualLeft"
#define DEVICE_ITEM_FLY_DUAL_RIGHT "flightDualRight"
// Two flight panels: the edge whose panel has the F keys, by item
// (FUNC(overlayKeysEdge)).
#define FLY_DUAL_KEYS_EDGE [[DEVICE_ITEM_FLY_DUAL_LEFT, "left"], [DEVICE_ITEM_FLY_DUAL_RIGHT, "right"]]
// The flight panels' walking device: its edge is tacbft_devices_sideEdge
// (FUNC(overlayEdge)).
#define PANEL_DEVICE "side"
// The tablet item (FUNC(fullScreen), 2026-12-24) and the note when nothing is carried.
#define TABLET_ITEM "tablet"
// ESC (DIK), which puts an enlarged walking device back (XEH_postInit).
#define DEVICE_KEY_ESC 1
// The BMS Tablet's inventory weight (mass units): the vanilla UAV terminal's
// 20 less 20 % (user, 2026-12-24: "reduce the weight of BMS tablet by 20%").
#define TABLET_ITEM_MASS 16
#define NO_DEVICE_NOTE "No device carried."
// The walking device enlarged, as a share of the screen's height (FUNC(overlayLayout)).
// 0.6, not the whole screen (user, 2026-12-24: "it's too large ... doesn't need
// to be that large").
#define OVERLAY_FULL_FILL 0.6
#define DEVICE_ITEMS ["phone", "rdc", DEVICE_ITEM_FLY_PHONE, DEVICE_ITEM_FLY_SIDE, DEVICE_ITEM_FLY_DUAL_LEFT, DEVICE_ITEM_FLY_DUAL_RIGHT]
#define DEVICE_ITEM_BASE [["phone", "phone"], ["rdc", RDC_DEVICE], [DEVICE_ITEM_FLY_PHONE, "phone"], [DEVICE_ITEM_FLY_SIDE, PANEL_DEVICE], [DEVICE_ITEM_FLY_DUAL_LEFT, PANEL_DEVICE], [DEVICE_ITEM_FLY_DUAL_RIGHT, PANEL_DEVICE]]
// THE FLYING VIEW (same message, "the flight devices need to have a fucused
// view and a flying view"): in an aircraft's crew the walking view is the side
// devices, carried or not (docs/DESIGN_AIR_DISPLAY.md: "by seat, automatically.
// No inventory item"); the tablet key is the focused view, the aircraft's
// vehicle tablet (FUNC(overlayFlying)).
#define FLY_KIND "Air"
// One device flying is the flight phone (DESIGN_OS O34: aircraft crew get it
// instead of the flying side device), bottom centre like the phone. Two are
// the flight panels by the edge they sit on (docs/new/DESIGN_DEVICES.md views
// 7a, 7b; FUNC(overlayDevices)), facing the middle, the F-key panel on the
// edge the item says (FLY_DUAL_KEYS_EDGE).
#define FLIGHT_PHONE_FRAME "flightPhone"
#define FLY_FRAMES_KEYS [["left", "airRight"], ["right", "airLeft"]]
#define FLY_FRAMES_ARROWS [["left", "airArrowsRight"], ["right", "airArrowsLeft"]]
// AN APP ON A WALKING DEVICE (user, 2026-12-06: "a way to display apps while
// walking"; "either device, by key"): each device shows its map or one app's
// page - the app's live tile drawn large (EFUNC(tacpad_apps,tileData)) - and
// a key shows it (FUNC(overlayPageSet), FUNC(overlayPage)). The tiles are read again this
// often while a device shows one.
#define PAGE_MAP "map"
#define PAGE_TILES_PERIOD 1
// What a tile's state colours its value (tacpad_apps' five): rest ink, ok
// green, warn amber, alert red, stale dim.
#define PAGE_STATES ["rest", "ok", "warn", "alert", "stale"]
#define PAGE_MARK "%1 / %2"
// The walking MSG page (FUNC(overlayMsg)): the pick's lines under the list
// (a gap, subject, facts, claim and age, the place mark), and its words.
#define MSG_PAGE_DETAIL_LINES 5
// The pick's newest message on the page, at most this many "LINE - info" lines.
#define MSG_PAGE_BODY_LINES 4
#define MSG_PAGE_MIN_H 0.001
#define MSG_PAGE_EMPTY "NO MESSAGES"
#define MSG_PAGE_MARK "> "
#define MSG_PAGE_GAP "  "
#define MSG_PAGE_REPLIES "%1 REPLIES"
#define MSG_PAGE_SEPARATOR " - "
#define MSG_PAGE_AGO "%1 AGO"
#define MSG_PAGE_CLAIMED "CLAIMED BY %1 - %2 AGO"
// The foot of the MSG page: the quick-reply keys (FUNC(msgReply)).
#define MSG_PAGE_REPLY_HINT "  -  SHIFT + UP / DOWN: PICK, SHIFT + RIGHT: REPLY"

// THE SCREEN IN DESIGN UNITS (docs/DESIGN_PHONE_WALKING.md and
// DESIGN_SIDE_DEVICES.md, "2x units"). Every row is its design height over
// the design screen's height, so the rows keep the drawn proportions at any
// size. Phone: 1008 x 441, landscape, 16:7 exact (1030 x 440 until
// 2026-12-06). Side devices and flight panels: one shared 600 x 1000
// portrait screen, 3:5.
#define PHONE_DESIGN_W 1008
#define PHONE_DESIGN_H 441
// Rows as tall as what is in them (user, 2026-10-21: the status bar and the
// net bar "too tall"): a status cell holds one line of text with its gutters
// (PHONE_ROW_STATUS is one row of cells; the phone has two, see
// STATUS_LAYOUT_LANDSCAPE); a net chip is one text line, its row the chip
// and a gutter.
#define PHONE_ROW_NETS 32
#define PHONE_ROW_STATUS 34
#define PHONE_NET_CELL_H 26
// The squad list's width, top left over the map.
#define PHONE_LIST_W 210
#define SIDE_DESIGN_W 600
#define SIDE_DESIGN_H 1000
#define SIDE_ROW_NETS 120
// One row of status cells (the design's two rows were 47).
#define SIDE_ROW_STATUS 24
#define SIDE_NET_CELL_H 32
// Nets on a portrait screen: two columns (2 x 3 in the design).
#define NET_COLS_PORTRAIT 2
// THE NET BUTTONS (user, 2026-11-07: "additional voip chips ... 4 quick
// access and then 2 pages of 4 additional"; 2026-11-08: "only 8 radio chips
// now"): eight buttons in two pages of four, page 1 the QUICK ACCESS page. The phone and the side devices
// show ONE page of four equal cells (an empty one a dim outline) and, while more than one page has nets, the page marker "<page>/<pages>"
// (FUNC(netButtons), FUNC(overlayNets)); the tablet shows all eight (user,
// 2026-12-13). The chips are numbered 1-8 straight, as their keys are.
// Which net sits on which button is the player's, set on the tablet's RADIO
// app, NETS > BUTTONS (FUNC(netAssign)), kept in his profile as an array of
// NET_BUTTONS net ids, NET_BUTTON_AUTO for a button the nets he is on fill in
// order. The page marker's room is the phone row's right end, in design units; a portrait
// screen gives the marker a row of its own under its 2 x 2 cells.
#define NET_PAGE_SIZE 4
#define NET_PAGES 2
#define NET_BUTTONS (NET_PAGE_SIZE * NET_PAGES)
#define NET_BUTTON_AUTO ""
#define NET_PAGE_MARK "%1/%2"
#define NET_PAGE_MARK_W 70
#define NET_PAGE_MARK_ROWS 1
// The cells this many screen pixels tall on the phone and a portrait screen
// (the tablet's fill its net row); the tablet's legend, in a tooltip over the
// row.
#define NET_CELL_PX_PHONE 38
#define NET_CELL_PX_PORTRAIT 34
#define TABLET_NET_LEGEND "Press a chip: that net or radio channel is yours. With TFAR or ACRE a row per radio: Ctrl + F1-F8 the first row's chips, Ctrl + Shift + F1-F8 the second row's. The chips are the mission's radio layout, picked on the RADIO app"
// The net row with no game voice here (tacbft_voice_system "none": the
// server's voice cannot run on this machine).
#define TEXT_VOICE_UNAVAILABLE "VOICE UNAVAILABLE"
// The tablet's net row on no net (review 2026-11-01, item 2.6): the row as
// usual, its first cell dim and reading this.
#define TEXT_NO_NET "NO NET"
// STATUS CELLS PER ROW, left to right then down, the cells of a row equal
// shares of the content's width. The phone's seven in one row ran into each
// other (user, 2026-10-30: "way too close together"): two rows now, four
// then three; a portrait screen keeps its three rows of three. A cell whose
// text is wider than its inside is set smaller by the measured ratio
// (ctrlTextWidth, FUNC(overlayDraw)) - never guessed.
#define STATUS_LAYOUT_LANDSCAPE [7]
// A flight panel's status: one line, the grid, the heading, the battery (FUNC(overlayRows)).
#define STATUS_LAYOUT_PORTRAIT [3]
// A portrait screen: one row of every cell shown (FUNC(overlayRows)).
// The rule between two status cells of a row (the design's cell separators).
#define OVERLAY_STATUS_SEPS 6
#define IDC_OVERLAY_SEP(n) (9050 + (n))
// THE STATUS CELLS' ICONS (user, 2026-12-04; docs/DESIGN_PHONE_WALKING.md,
// phone_screen.png): a small line icon and the value, not the word. Provider
// key -> texture, white on clear so the picture takes the cell's text colour
// (tools/gen_status_icons.py draws them; GVAR(overlayIcons),
// FUNC(overlayStatus)). A key with no texture here keeps its word.
#define STATUS_ICONS [["NET", QPATHTOF(data\status_net_ca.paa)], ["MESH", QPATHTOF(data\status_mesh_ca.paa)], ["GPS", QPATHTOF(data\status_gps_ca.paa)], ["MSG", QPATHTOF(data\status_msg_ca.paa)], ["BATT", QPATHTOF(data\status_batt_ca.paa)]]
// The icon is a square of pixels this share of the row's type height...
#define STATUS_ICON_K 1
// ...and the air between it and the value this share of the icon's width.
#define STATUS_ICON_GAP_K 0.3
// Under each cell a block the cell's whole size for the alert red (the
// value's own box starts after the icon), and over it the icon's picture.
#define IDC_OVERLAY_CELLBACK(n) (9080 + (n))
#define IDC_OVERLAY_CELLICON(n) (9090 + (n))
// The squad list is a panel in the scheme's own ground at this opacity, the
// names in its ink (user, 2026-12-04: "the ghost night has white in it" - it
// was a light panel whatever the scheme); the phone sits this many pixels off
// the screen's bottom.
#define LIST_GROUND_ALPHA 0.92
#define OVERLAY_BOTTOM_PX 4
// Where the phone sits along the bottom (tacbft_devices_phonePosition).
#define PHONE_POSITIONS ["centre", "left", "right"]
#define PHONE_POSITION_NAMES ["Centre", "Left", "Right"]
// THE DEVICE CLASSES (notes, 2026-10-30: "rows switch on class, not device
// name"): CfgTacbftDevices deviceClass, FUNC(deviceClass). The walking view's
// squad list and talking box sit on a wash of the ground this opaque.
#define DEVICE_CLASS_FULL "full"
#define DEVICE_CLASS_LANDSCAPE "landscape"
#define DEVICE_CLASS_PORTRAIT "portrait"
#define OVERLAY_WASH_ALPHA 0.85
// Squad rows over the map, at most, on every walking-view device.
#define SQUAD_ROWS_LANDSCAPE 10
// Gutter, type and line height, and the who-is-talking chip's width, in
// design units.
#define DESIGN_GAP 6
#define DESIGN_TEXT 20
#define DESIGN_LINE 26
#define DESIGN_TALK_W 300
// Every device's header bar opens with this (FUNC(tabletBar), FUNC(overlayDraw)).
#define DEVICE_BRAND "TAC//APP"
// The ACE self-interaction icon for the tablets: none by default (no branding,
// user 2026-12-05). A host mod defines its own emblem above this line.
#ifndef TABLET_ACTION_ICON
#define TABLET_ACTION_ICON ""
#endif
// The ACE self actions' names (user, 2026-12-24): your own tablet, and the
// system built into the vehicle you sit in - an aircraft's or any other's.
// The item's own name (user, 2026-12-24: "the battlefield management tablet I have").
#define ACTION_TABLET "BMS Tablet"
#define ACTION_VEHICLE_SYSTEM "Vehicle System"
#define ACTION_AIRCRAFT_SYSTEM "Aircraft System"
#define ACTION_BOAT_SYSTEM "Boat System"
#define ACTION_HANDHELD "BMS Handheld"
// Grid digits: an 8 or 10 figure grid (tacbft_devices_gridDigits), cut from
// the ten-figure one; digits per axis are half.
#define GRID_DIGIT_CHOICES [8, 10]
#define GRID_DIGIT_NAMES ["8 figures", "10 figures"]
#define GRID_AXIS_FULL 5
// THE WALKING VIEW'S READABILITY (user, 2026-10-21: the side devices "are
// hard to read"). Text is raised to at least this fraction of the safe
// zone's height, at most this many times the design's own size, and never so
// far that the map keeps less than this share of the screen. A cell's text
// never outgrows this share of its height.
// THE BORDER IS ONE PIXEL on every walking-view device (user, 2026-10-30, the
// phone: "the border should be 1px, give the rest of the space back to the
// screen"; 2026-11-09, the side devices: "there is too much border" - they
// had 0.05 of the hole's shorter side). The rows stand this many screen
// pixels in from the hole on all four sides. The frame's corner guards still lie over the screen's
// corners (tools/gen_devices.py, the rubber kept); the cells' text is
// centred, so it stays clear of the lobes.
#define OVERLAY_BORDER_PX 1

#define OVERLAY_MAP_MIN 0.4
// Absent sources and muted nets: the ink at this alpha. Was 0.42, which read
// as nothing over a bright map.
#define OVERLAY_DIM_ALPHA 0.6
// A page laid out as a table (FUNC(overlayTable)): the margin and a line's
// height against the text height, and the rule under the head.
#define TABLE_PAD_K 0.5
#define TABLE_LINE_K 1.25
#define TABLE_RULE_ALPHA 0.25
// A status cell's text never outgrows this share of its height.
#define OVERLAY_CELL_TEXT_FIT 0.8
// The widest a net cell gets on the phone's one row, in design units, so a
// single net is a chip rather than a bar from bezel to bezel.
#define NET_CELL_MAX_W 260
// A net cell's outline, in pixels - the net's state, so thick enough to read
// (user, 2026-10-21: "put net state as a color around the net chips").
#define NET_EDGE_PX 3
// A net cell reads "<N> <name>", N its numpad select key; the design caps the
// name at ten characters.
#define NET_NAME_MAX 10
// A chip's label is three parts in a line - number, name, receive-only R.
// The air between two parts, as a share of the text height.
#define NET_LABEL_GAP_K 0.3
// Each part's see-through box is this share of the text height wider than
// its text on either side, so the text is never cut by its own box.
#define NET_LABEL_SLACK_K 1
// The outline's colour from the net's quality (tacbft_voice_fnc_netQuality):
// green at or above this, amber between it and 0 (weak or jammed), red at 0.
#define NET_QUALITY_GOOD 0.5
// The tag in front of a net cell while the player talks on it (red cell).
#define NET_TX_TAG "TX"
// RECEIVE ONLY (DESIGN_PHONE_WALKING "Net row": "small grey R"): a grey R at
// the cell's LEFT end - the right end is the ear tag, which can read R too.
// On radio silence (FUNC(radioSilent)) voice closes every radio net of his
// (tacbft_voice_fnc_blockLevel), so every radio net reads R; VEH and DIRECT
// are not radio and never do.
#define NET_RX_TAG "R"
// SELECT NET 1-8 keybinds (user, 2026-12-06): Ctrl + F1-F8 (numpad layout:
// Ctrl + numpad 1-8), each net button 1-8 straight, the chips numbered 1-8 to
// match; Ctrl + Shift + the same key mutes it (KEY_LAYOUT_NETS_F / _PAD).
#define NET_SELECT_KEYS 8

// Status icon states.
#define STATE_OFF 0
// The voice server's room as tacbft_adapter_livekit_fnc_roomState names it,
// and what the NET cell reads for each.
#define NET_ROOM_LIVE "live"
#define NET_ROOM_JOINING "joining"
#define NET_ROOM_ON_TEXT "ON"
#define NET_ROOM_JOIN_TEXT "JOIN"
#define NET_ROOM_OFF_TEXT "OFF"
#define STATE_OK 1
#define STATE_WARN 2
#define STATE_ALERT 3
// Percent of the custom channels still free at or below which NET warns.
#define CHANNEL_WARN_PCT 20
#define PERCENT 100

// RF: the data net every node carries, which the squad list's link flags read.
#define MESH_NET "DATA"

// The squad list's flags and the talking chip.
#define VOICE_DIRECT 1
#define VOICE_RADIO 2
#define TALK_HOLD 4

// GAME VOICE (docs/DESIGN_VOICE.md), read through tacbft_voice's API: the net
// kinds the rows treat apart (tacbft_voice_fnc_nets), and the ear words in
// their L > B > R order. NET_KIND_RING is a cell, not a net: only the mod that
// added calling puts one on the row (the "netRing" call hook - TAC-VOIP's RING
// for a ringing call with no call net yet). Calling is not here (O27).
#define VOICE_KIND_DIRECT "direct"
#define VOICE_KIND_CALL "call"
#define VOICE_KIND_VEH "veh"
#define NET_KIND_RING "ring"
// A channel of a TFAR or ACRE radio (FUNC(netChannels)).
#define NET_KIND_CHANNEL "channel"
#define EARS ["L", "B", "R"]

// THE SMALL DEVICES' RADIO APP (FUNC(radioApp), FUNC(radioDraw)): the tab
// keys' two codes for FUNC(radioKey) - past the six frame keys. Its tabs:
// RADIO_TAB_NETS and RADIO_TABS_ALL (the block at the end of this file).
#define RADIO_TAB_PREV 6
#define RADIO_TAB_NEXT 7
// Glyphs the rows draw, written as numbers so the file stays ASCII: the
// talking box's dot and the arrows of the cursor and the net row.
#define DOT_TEXT (toString [9679])
#define ARROW_UP_TEXT (toString [9650])
#define ARROW_DOWN_TEXT (toString [9660])
// A man past this much damage reads wounded where ACE medical is absent.
#define WOUNDED_DAMAGE 0.1
// The team colours, as tacbft_bft draws them, for the member numbers.
#define TEAM_HTML [["MAIN", "#ffffff"], ["RED", "#e53835"], ["GREEN", "#42a147"], ["BLUE", "#1f87e6"], ["YELLOW", "#fcd936"]]

// Colours (DESIGN_PHONE_WALKING.md, "Colours").
#define COLOUR_BAR [0.125, 0.118, 0.114, 1]
#define COLOUR_BAR_SCRIM [0.125, 0.118, 0.114, 0.8]
#define COLOUR_TEXT [0.953, 0.949, 0.949, 1]
#define COLOUR_DIM [0.663, 0.663, 0.635, 1]
#define COLOUR_ALERT [1, 0.337, 0.235, 1]
#define COLOUR_WARN [0.85, 0.65, 0.15, 1]
#define COLOUR_NET_OK [0.263, 0.627, 0.278, 1]
#define COLOUR_NET_BAD [0.898, 0.224, 0.208, 1]
#define COLOUR_RING [0.125, 0.118, 0.114, 0.55]
// The talk flags as colours rather than markup: TX is the alert red, VOX the
// same magenta as HTML_VOX.
#define COLOUR_TX COLOUR_ALERT
#define COLOUR_VOX [0.851, 0.2, 0.851, 1]
#define HTML_TX "#ff563c"
#define HTML_OK "#43a047"
#define HTML_VOX "#d933d9"
#define HTML_DIM "#a9a9a2"
#define HTML_TEXT "#f3f2f2"
// The buddy star in the squad list, the colour bft draws it on the map.
#define HTML_BUDDY "#fcd936"

// The range rings on the map, in metres, and the blank texture their labels
// ride on. THE PAIR FOLLOWS THE ZOOM (user, 2026-12-05: "the rings are
// missing"): the biggest pair whose outer ring fits RING_FILL of the map's
// half height. The design's zoom (~50 m radius fits the height) gives 25 / 50.
#define RING_SETS [[10, 25], [25, 50], [50, 100], [100, 250], [250, 500], [500, 1000], [1000, 2500]]
#define RING_FILL 0.9
#define RING_PROBE_M 100
#define RING_TEXT_SIZE 0.03
#define BLANK_ICON "#(argb,8,8,3)color(0,0,0,0)"

// TARGET MARKS on the walking view's map (DESIGN_PHONE_WALKING "Map":
// "targets (orange diamond TGT)", small): a hollow diamond for a track holding
// a target number. Our own textures (tools/gen_mark_art.py), white, tinted by
// the draw. FUNC(overlayOpen) hands each to the addon that owns the data, on
// the map control: [texture, RGBA, label RGBA, size px, text size, font,
// label] - tacbft_bft_targetMark.
#define MAP_MARK_PX 10
#define MAP_MARK_TEXT_SIZE RING_TEXT_SIZE
#define MAP_MARK_FONT "RobotoCondensedBold"
#define TGT_MARK_COLOUR [0.851, 0.580, 0.153, 1]
#define TGT_MARK_INK [0.659, 0.392, 0.102, 1]
#define TGT_MARK_LABEL "TGT"
#define TGT_MARK [QPATHTOF(data\mark_tgt_ca.paa), TGT_MARK_COLOUR, TGT_MARK_INK, MAP_MARK_PX, MAP_MARK_TEXT_SIZE, MAP_MARK_FONT, TGT_MARK_LABEL]

// Displays the view hides under: ACE arsenal, the vanilla arsenal and the
// vanilla spectator (the latter two keep themselves in uiNamespace by class).
#define IDD_ACE_ARSENAL 1127001
#define IDD_EG_SPECTATOR 60492
// The camera view of a sight or scope - the walking view gets out of the way.
#define CAMERA_VIEW_SIGHT "GUNNER"

// ST_CENTER for the net cells; the engine's own define lives in a header
// whose IDC_ names would collide with ours.
#ifndef ST_CENTER
    #define ST_CENTER 2
#endif

// TAC//MSG, the messaging app (O19), and the id the reader runs as
// (tacbft_tacpad READER_APP).
#define MSG_APP "msg"
#define READER_APP_ID "reader"

// THE APP KEYS (tacbft_devices_tabF1..8 the tablets', keyF1..4 the phone's,
// sideF1..4 the side devices'): the apps a key
// may open, and the names Addon Options and SETTINGS > KEYS show. The
// built-in apps, written out because registration happens in postInit and
// settings are declared before that; apps from other mods follow them from
// CfgTacbftApps (FUNC(appKeyChoices)). An id that is not
// registered in a given mission opens nothing. VEHICLE STATUS opens only on
// the vehicle tablet (FUNC(onLoad) registers it there alone).
// REPORTS is TAC//MSG's card picker (tacbft_tacpad_fnc_composeOpen), last so
// the indices before it hold; it has no walking page, a press opens the picker.
#define REPORTS_APP "reports"
// The flight panels' keys 1-4 by default (initSettings.inc.sqf,
// FUNC(presetApply)): TAC//MSG, FLIGHT, RADIO, JUMP (user, 2026-12-24:
// "for default, put the weather under F4").
// Key 4 JUMP (user, 2026-12-24: "Change F4 to the jump app").
#define SIDE_KEY_DEFAULTS [MSG_APP, FLIGHT_PAGE, "radio", JUMP_APP]
#define JUMP_APP "jump"
// The tablet map's ACE button: your own ACE report, MY STATUS (FUNC(mfTop)).
#define MF_ACE_WORD "ACE"
// The profile flag for the once-only putting back of those (XEH_postInit).
// Renamed when the defaults change, so every profile gets them once more
// (2026-12-24: JUMP on key 4).
#define SIDE_KEYS_FIXED "tacbft_devices_sideKeysFixed3"
#define SOFT_KEY_IDS ["", MSG_APP, "squad", "radio", "weather", "timer", "settings", VEHICLE_APP, "medic", REPORTS_APP]
#define SOFT_KEY_NAMES ["None", "TAC//MSG", "Squad", "Radio", "Weather", "Timer", "Settings", "Vehicle status (vehicle tablet only)", "Medic (CLS and Medic only)", "Reports (the report cards)"]
// The apps with no walking page: a tablet key's only (FUNC(appKeyChoices)).
#define TABLET_KEY_IDS ["c2", "arty", "log"]
#define TABLET_KEY_NAMES ["TAC//C2", "Arty", "Log"]
// The map tools a tablet key may open, after the built-in apps.
#define TOOL_KEY_IDS ["tool:drop", "tool:draw", "tool:tools", "tool:rb", "tool:nav", "tool:contacts", "tool:layers", "tool:more"]
#define TOOL_KEY_NAMES ["Drop mark", "Draw", "Map tools", "Range line (range and bearing)", "Navigation", "Contacts", "Layers", "More (turns the keys to the next page)"]
// The id the open app reads as while an app key's app is up, where it is not
// the key's own: TAC//MSG (O19, COMMS merged in) is the reader, which runs as
// tacbft_tacpad's READER_APP. Its walking page is the MSG tile's.
#define APP_OPEN_AS [[MSG_APP, READER_APP_ID], [REPORTS_APP, READER_APP_ID]]

// THE FRAME BUTTONS (KEY_NAME_INDEX). The walking view is a title layer and
// takes no mouse, so each button is a CBA keybind, tacbft_devices_button_<key>
// (F1-F8, up, down, left, right; FUNC(overlayButton)); the same keybinds are
// the tablet frame's keys while the tablet is open (FUNC(keyDown)).
#define KEY_INDEX_UP 6
#define KEY_INDEX_DOWN 7
// What the tablet frame's arrow keys do, for their tooltips (FUNC(softKey)).
#define TABLET_ARROW_TIPS [["UP", "Zoom in"], ["DOWN", "Zoom out"], ["LEFT", "The app before"], ["RIGHT", "The app after"]]
// A FRAME PRINTED WITH A POWER KEY (the vehicle tablet's; user, 2026-12-24:
// "Power key closes it"): a press closes the device, as ESC does
// (FUNC(keyButtons)). It is no soft key: no index, no label beside it
// (FUNC(hintPlace)). Any frame whose keys[] names it gets it.
#define KEY_POWER "POWER"
#define KEY_POWER_HELP "POWER: close"
// What the frame's tooltips call each button's key is the key it is bound to, read at open
// (FUNC(keyLabel)); the fixed BUTTON_HINTS digits went with review
// 2026-11-01, item 2.5 - a rebind made them wrong.
// A PROFILE KEEPS THE FIRST DEFAULT IT SAW (user, 2026-10-31, the CONTROLS
// screenshot: Device button F1-F4 still on numpad 1-4, where the nets are,
// Open Tablet with no key). CBA writes a keybind's default into the profile
// (cba_keybinding registry) the first time it registers and never reads a
// changed default again, so a new default reaches new profiles only. Each
// entry: the action, the defaults earlier standards shipped, and today's -
// a stored bind that is one of the old defaults, or empty, becomes today's
// (XEH_postInit); a bind the player chose himself is kept.
#define CBA_KEYBIND_REGISTRY "cba_keybinding_registry_v3"
#define KEYBIND_NO_MODS [false, false, false]
// The keys in KEY_LAYOUT_TABLE carry their own old defaults; this is for the
// rest.
#define KEYBIND_MIGRATIONS [ \
    [QGVAR(tabletKey), [[DIK_NUMPAD5, KEYBIND_NO_MODS], [DIK_NUMPAD8, KEYBIND_NO_MODS], [DIK_HOME, [false, true, false]], [DIK_NUMPADENTER, KEYBIND_NO_MODS]], [KEY_NONE, KEYBIND_NO_MODS]] \
]
// NUMPAD ENTER IS NEVER OURS (user, 2026-11-01: "numpad enter can not be a
// tablet button or any button we use"): the tablet key has no default.
// No default key, each rebindable: the tablet, the RADIO app on the phone, its
// tabs.
#define KEY_NONE -1
// What FUNC(keyLabel) answers for a cleared bind and for no such bind.
#define KEY_LABEL_UNBOUND "UNBOUND"
#define KEY_LABEL_NONE "--"
#define BUTTON_F_COUNT 4
// THE ARROW KEYS ARE THE DEVICE'S (user, 2026-11-08): another addon's
// keybind still on its default and on the key these buttons have is taken
// off (FUNC(keybindFree)) once every addon has registered, this long after
// postInit. CBA's live keybind table.
#define KEYBIND_FREE_BUTTONS ["up", "down", "left", "right"]
#define KEYBIND_FREE_DELAY 1
#define CBA_KEYBIND_ACTIONS "cba_keybinding_actions"
#define TAB_MODS [false, false, false]
// The rest of the numpad block: the tablet unbound (never Enter), the RADIO app on the
// carried device and its previous / next tab unbound. - is TROOPS IN
// CONTACT, which is tacbft_tacpad_apps' own keybind.
#define KEY_TABLET KEY_NONE
#define KEY_RADIO_APP KEY_NONE
#define KEY_TAB_PREV KEY_NONE
#define KEY_TAB_NEXT KEY_NONE
// THE KEYS (user, 2026-12-06; TAC-BFT docs/new/DESIGN_OS.md section 3). The F
// row by default, so laptop and tenkeyless players have every key. No AI to
// command (user: "its all players"), so the engine's F1-F10 squad selection is
// never wanted:
//
//            F1 - F4    F5    F6     F7     F8      F9 / F10        F11
//   -        app keys   up    down   left   right   watch < >       TIC
//   Shift               quick replies up / down / off / on (MSG page)  watch option / light
//   Alt                 the other dual device's arrows
//   Ctrl + F1-F8 select net 1-8      Ctrl + Shift + F1-F8 mute net 1-8
//
// Shift is the same key's second job, Ctrl the radio, Alt the arrows another
// way. Ctrl + F9 / F10 are left free for TAC-VOIP's call keys: the base BFT has
// no calling (O27); answer / decline are TAC-VOIP's keybinds. F12 is Steam's screenshot
// key, never ours. The numpad layout moves F1-F9 to numpad 1-9 and F10 to
// numpad 0, modifiers and all; F11 (TIC) stays. Numpad Enter is never ours.
//
// Each entry: the action, its F-row default, its numpad default, as
// [key, [shift, ctrl, alt]], and the defaults earlier standards shipped - a
// stored bind that is one of those, or empty, moves to today's (XEH_preInit).
// Select / mute net are built in XEH_preInit from KEY_LAYOUT_NETS_F and
// KEY_LAYOUT_NETS_PAD.
#define KEY_MODS_SHIFT [true, false, false]
#define KEY_MODS_CTRL [false, true, false]
#define KEY_MODS_ALT [false, false, true]
#define KEY_MODS_CTRL_SHIFT [true, true, false]
#define KEY_LAYOUT_TABLE [ \
    [QGVAR(button_F1), [DIK_F1, KEYBIND_NO_MODS], [DIK_NUMPAD1, KEYBIND_NO_MODS], [[DIK_NUMPAD5, KEYBIND_NO_MODS], [DIK_NUMPAD6, KEYBIND_NO_MODS]]], \
    [QGVAR(button_F2), [DIK_F2, KEYBIND_NO_MODS], [DIK_NUMPAD2, KEYBIND_NO_MODS], [[DIK_NUMPAD6, KEYBIND_NO_MODS], [DIK_NUMPAD7, KEYBIND_NO_MODS]]], \
    [QGVAR(button_F3), [DIK_F3, KEYBIND_NO_MODS], [DIK_NUMPAD3, KEYBIND_NO_MODS], [[DIK_NUMPAD7, KEYBIND_NO_MODS], [DIK_NUMPAD8, KEYBIND_NO_MODS]]], \
    [QGVAR(button_F4), [DIK_F4, KEYBIND_NO_MODS], [DIK_NUMPAD4, KEYBIND_NO_MODS], [[DIK_NUMPAD8, KEYBIND_NO_MODS], [DIK_NUMPAD9, KEYBIND_NO_MODS]]], \
    [QGVAR(button_F5), [DIK_F1, KEY_MODS_SHIFT], [DIK_NUMPAD1, KEY_MODS_SHIFT], []], \
    [QGVAR(button_F6), [DIK_F2, KEY_MODS_SHIFT], [DIK_NUMPAD2, KEY_MODS_SHIFT], []], \
    [QGVAR(button_F7), [DIK_F3, KEY_MODS_SHIFT], [DIK_NUMPAD3, KEY_MODS_SHIFT], []], \
    [QGVAR(button_F8), [DIK_F4, KEY_MODS_SHIFT], [DIK_NUMPAD4, KEY_MODS_SHIFT], []], \
    [QGVAR(button_up), [DIK_F5, KEYBIND_NO_MODS], [DIK_NUMPAD5, KEYBIND_NO_MODS], []], \
    [QGVAR(button_down), [DIK_F6, KEYBIND_NO_MODS], [DIK_NUMPAD6, KEYBIND_NO_MODS], []], \
    [QGVAR(button_left), [DIK_F7, KEYBIND_NO_MODS], [DIK_NUMPAD7, KEYBIND_NO_MODS], [[DIK_F9, KEYBIND_NO_MODS], [DIK_NUMPAD0, KEYBIND_NO_MODS], [DIK_F5, KEYBIND_NO_MODS]]], \
    [QGVAR(button_right), [DIK_F8, KEYBIND_NO_MODS], [DIK_NUMPAD8, KEYBIND_NO_MODS], [[DIK_F10, KEYBIND_NO_MODS], [DIK_DECIMAL, KEYBIND_NO_MODS], [DIK_F6, KEYBIND_NO_MODS]]], \
    [QGVAR(button_panelUp), [DIK_F1, KEY_MODS_ALT], [DIK_NUMPAD1, KEY_MODS_ALT], []], \
    [QGVAR(button_panelDown), [DIK_F2, KEY_MODS_ALT], [DIK_NUMPAD2, KEY_MODS_ALT], []], \
    [QGVAR(button_panelLeft), [DIK_F3, KEY_MODS_ALT], [DIK_NUMPAD3, KEY_MODS_ALT], []], \
    [QGVAR(button_panelRight), [DIK_F4, KEY_MODS_ALT], [DIK_NUMPAD4, KEY_MODS_ALT], []], \
    [QGVAR(replyUp), [DIK_F5, KEY_MODS_SHIFT], [DIK_NUMPAD5, KEY_MODS_SHIFT], []], \
    [QGVAR(replyDown), [DIK_F6, KEY_MODS_SHIFT], [DIK_NUMPAD6, KEY_MODS_SHIFT], []], \
    [QGVAR(replyOpen), [DIK_F8, KEY_MODS_SHIFT], [DIK_NUMPAD8, KEY_MODS_SHIFT], []], \
    [QGVAR(replyClose), [DIK_F7, KEY_MODS_SHIFT], [DIK_NUMPAD7, KEY_MODS_SHIFT], []], \
    [QEGVAR(wrist,key_wristPrev), [DIK_F9, KEYBIND_NO_MODS], [DIK_NUMPAD9, KEYBIND_NO_MODS], [[DIK_O, KEY_MODS_CTRL]]], \
    [QEGVAR(wrist,key_wristNext), [DIK_F10, KEYBIND_NO_MODS], [DIK_NUMPAD0, KEYBIND_NO_MODS], [[DIK_O, KEY_MODS_SHIFT]]], \
    [QEGVAR(wrist,key_wristOption), [DIK_F9, KEY_MODS_SHIFT], [DIK_NUMPAD9, KEY_MODS_SHIFT], [[DIK_O, KEY_MODS_ALT]]], \
    [QEGVAR(wrist,key_wristLight), [DIK_F10, KEY_MODS_SHIFT], [DIK_NUMPAD0, KEY_MODS_SHIFT], [[DIK_O, KEY_MODS_CTRL_SHIFT]]], \
    [QEGVAR(tacpad_apps,ticKey), [DIK_F11, KEYBIND_NO_MODS], [DIK_F11, KEYBIND_NO_MODS], [[DIK_F10, KEYBIND_NO_MODS], [DIK_SUBTRACT, KEYBIND_NO_MODS]]] \
]
#define KEY_LAYOUT_NETS_F [DIK_F1, DIK_F2, DIK_F3, DIK_F4, DIK_F5, DIK_F6, DIK_F7, DIK_F8]
#define KEY_LAYOUT_NETS_PAD [DIK_NUMPAD1, DIK_NUMPAD2, DIK_NUMPAD3, DIK_NUMPAD4, DIK_NUMPAD5, DIK_NUMPAD6, DIK_NUMPAD7, DIK_NUMPAD8]
// The old net defaults, for the move to today's: select was Shift + F1-F8 and
// plain numpad 1-8, mute was Ctrl + the same.
#define KEY_NET_SELECT_OLD_F KEY_MODS_SHIFT
#define KEY_NET_SELECT_OLD_PAD KEYBIND_NO_MODS
#define KEY_NET_MUTE_OLD KEY_MODS_CTRL
// The F-row layout's backstop: the command bar hidden (shownHUD's "group"
// entry) and the AI's radio sentences off.
#define HUD_GROUP_BAR 6

// A panel's edges; the first is where it sits for a new profile.
#define EDGES ["left", "right"]
#define EDGE_NAMES ["Left", "Right"]
// Where the one BMS Flight Panel sits by default: lower left. Two panels take
// both corners (FUNC(overlayDevices)).
#define EDGE_INDEX_SIDE 0
// A side device's body sits this many pixels of the design's 1080 px screen
// off the bottom and off its edge.
#define DESIGN_SCREEN_PX 1080
#define SIDE_EDGE_PX 24
// The walking devices that sit bottom centre like the phone (the rest take an edge).
#define WALK_BOTTOM_DEVICES ["phone", RDC_DEVICE, FLIGHT_PHONE_FRAME]

// THE WALKING VIEW'S SLIDERS as SETTINGS > PHONE steps them: the ranges
// initSettings.inc.sqf declares (kept as literals there so docs/SETTINGS.md
// prints them) and the step one press takes. A size or opacity reads as a
// percent, the zoom as a map scale to ZOOM_DECIMALS places, as Addon Options
// shows them. The walking-view zoom buttons take the same step.
#define PHONE_FILL_MIN 0.15
#define PHONE_FILL_MAX 0.5
// Three tenths of the screen's height, less 15 % (user, 2026-10-31: "make
// the phone 15% smaller").
#define PHONE_FILL_DEFAULT 0.255
// The design's 360 to 600 px of a 1080 px screen (default 480: 0.44).
#define SIDE_FILL_MIN 0.33
#define SIDE_FILL_MAX 0.56
#define FILL_STEP 0.05
#define FILL_DECIMALS 2
#define ZOOM_MIN 0.005
// Out to the whole map (user, 2026-12-24, flight map panel: "I need a lot
// more than 200 meters").
// Past the game map's own 1 (user, 2026-12-24: "I want to go further than
// what it's capable of"): the walking map's scaleMax is this too (overlay.hpp).
#define ZOOM_MAX 4
#define ZOOM_STEP 0.005
#define ZOOM_DECIMALS 3
#define OPACITY_MIN 0.4
#define OPACITY_MAX 1
#define OPACITY_STEP 0.05
// ---- THE TABLET SCREEN'S RECESS (2026-10-21) ---------------------------------
// The screen sits in a dark recess, the key column's panel colour (sampled
// from art/devices/large_frame.png). Every row is inset this many design px
// from the screen hole, so nothing draws to the bezel's edge. No light rim:
// "there is a light line around the screen that needs to go away" (user,
// 2026-10-21).
// MEASURED, NOT GUESSED (user, 2026-10-21: "use math"): the old frame's key
// panel margin, 14 canvas px at 0.789 units a px = 11 units. Kept at 11 on
// the 2026-12-06 frames (owner: today's values), where one canvas px is one
// unit. (40 was too wide: "gap is too big".)
#define TABLET_RECESS 11
#define COLOUR_RECESS [0.149, 0.153, 0.157, 1]
// The recess band's corner pieces (FUNC(tabletChrome)): the row each fills
// (FUNC(tabletRows)) and its quarter-round texture (tools/gen_devices.py).
#define CORNER_PIECES [["cornerTL", QPATHTOF(data\corner_tl_ca.paa)], ["cornerTR", QPATHTOF(data\corner_tr_ca.paa)], ["cornerBL", QPATHTOF(data\corner_bl_ca.paa)], ["cornerBR", QPATHTOF(data\corner_br_ca.paa)]]

// ---- KEY HINTS (docs/new/DESIGN_OS.md section 5, build step 3) --------------
// A label inside the screen beside each key printed on the frame, saying what
// the key does on this screen now (FUNC(hintPlace), FUNC(hintWords),
// FUNC(hintDraw)). Basic hints - the app on each app key, the workspace to
// the left and right, scrolling - follow the setting tacbft_devices_hintsBasic;
// dynamic ones - a question's answers, a yes / no on left / right - always
// show and win over a basic one on the same key.
// Each class's design canvas, [w, h], the units the sizes below are in.
#define HINT_DESIGN [[DEVICE_CLASS_FULL, [TABLET_DESIGN_W, TABLET_DESIGN_H]], [DEVICE_CLASS_LANDSCAPE, [PHONE_DESIGN_W, PHONE_DESIGN_H]], [DEVICE_CLASS_PORTRAIT, [SIDE_DESIGN_W, SIDE_DESIGN_H]]]
// A hint is one line of the one text size; this wide beside a side-edge key; this far in from the edge.
#define HINT_W_U [[DEVICE_CLASS_FULL, 240], [DEVICE_CLASS_LANDSCAPE, 200], [DEVICE_CLASS_PORTRAIT, 220]]
// A frame of no known class.
#define HINT_W_DEFAULT_U 200
#define HINT_INSET_U 4
// Under a bottom-edge key (the flight frame) a hint is the key's width times this.
#define HINT_BOTTOM_K 1.08
// The text's alignment by the edge its key is on.
#define HINT_ALIGN [["left", "left"], ["right", "right"], ["bottom", "center"]]
// Key names in the order hints are drawn, and the app keys among them.
#define HINT_APP_KEYS ["F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8"]
// What a hint calls an app, where its id is not the word (the rest: the id
// upper-cased), and the home workspace and the walking MAP page.
// The frame's arrows: the bound key under each on the tablet strip (FUNC(hintDraw)).
#define HINT_ARROW_KEYS ["UP", "DOWN", "LEFT", "RIGHT"]
// THE ARROWS' BOUND KEYS ON THE FRAME (FUNC(hintPlace), FUNC(hintDraw)): the
// band from this share of a key up its foot (the cap's foot) to the same share
// into the next key below; under the last key, this share of a key down; as
// wide as this many keys; the text at most this share of the band's height;
// lit on a night frame in the keys' own glow (tools/gen_devices.py KEY_GLOW).
#define KEY_LEGEND_IN_K 0.13
#define KEY_LEGEND_LAST_K 0.35
#define KEY_LEGEND_W_K 1.5
#define KEY_LEGEND_FIT_K 0.8
#define KEY_LEGEND_NIGHT "#96eb73"
#define HINT_APP_NAMES [[VEHICLE_APP, "VEHICLE"], [FLIGHT_PAGE, "FLIGHT"]]
#define HINT_MAP "MAP"
// The walking devices' map, by the owner's word for it (2026-12-13), and the
// tablet's LEFT / RIGHT.
#define HINT_BFT "BFT"
#define HINT_PREV_APP "PREV APP"
#define HINT_NEXT_APP "NEXT APP"
// BACK / DEEPER (user, 2026-12-24): left / right on two panels only
// (FUNC(sideKey)); up / down move the pick there. The tablets keep PREV / NEXT
// APP; two panels have them on Shift + F3 / F4.
#define HINT_BACK "BACK"
#define HINT_DEEPER "DEEPER"
#define HINT_PICK ["PICK UP", "PICK DOWN"]
// A label's look on the tablet: plain, its app or tool is open, it has an alert.
#define HINT_PLAIN 0
#define HINT_OPEN 1
#define HINT_ALERT 2
// KEY LABEL STYLE (user, 2026-12-24: "words, words and icon, icon. With icon
// being the default"): tacbft_devices_keyLabels. A label with no icon - an
// answer, a net, an app without one - stays words.
#define KEY_STYLE_WORDS 0
#define KEY_STYLE_BOTH 1
#define KEY_STYLE_ICON 2
// The icons (art/key_icons, FUNC(keyIcon)): data\keys\<id>_ca.paa. Apps by their
// id (an app from another mod: icon in its CfgTacbftApps class), map tools by
// their tool, key actions by these ids.
#define KEY_ICON_DIR QPATHTOF(data\keys)
#define KEY_ICON_FILE "%1\%2_ca.paa"
#define KEY_ICON_IDS ["map", "msg", "squad", "radio", "weather", "timer", "settings", "vehicle", "medic", "c2", "arty", "log", "menu", "airboard", "airspace", "airtask", "airthreat", "rangecard", "atragmx", "mystatus", "drop", "draw", "tools", "rb", "nav", "contacts", "layers", "more", "zoom_in", "zoom_out", "scroll_up", "scroll_down", "newer", "older", "prev_app", "next_app", "move_call"]
#define KEY_ICON_AS [["", "map"], [PAGE_MAP, "map"], ["bft", "map"], [READER_APP_ID, "msg"], [REPORTS_APP, "log"], [FLIGHT_PAGE, "vehicle"]]
#define KEY_ICON_ZOOM ["zoom_in", "zoom_out"]
#define KEY_ICON_SCROLL ["scroll_up", "scroll_down"]
#define KEY_ICON_PICK ["newer", "older"]
#define KEY_ICON_PREV "prev_app"
#define KEY_ICON_NEXT "next_app"
#define KEY_ICON_BACK "prev_app"
#define KEY_ICON_DEEPER "next_app"
#define KEY_ICON_MOVE "move_call"
// Icon heights: alone, its share of the key's line; with words, its share; under
// PREV / NEXT APP; at most this many text heights. Small devices: one text height.
#define KEY_ICON_ALONE_K 0.8
#define KEY_ICON_WITH_K 0.45
#define KEY_ICON_UNDER_K 0.8
#define KEY_ICON_TEXT_MAX 1.6
// The space after an icon on a small device's line, in icon widths.
#define KEY_ICON_GAP_K 0.3
// The held radio keys' labels (FUNC(keyNets)): what the number keys do while the
// SELECT NET or the MUTE NET modifiers are down. tacbft_common_fnc_netSystem's
// answers.
#define NET_SYSTEM_VOICE "voice"
#define NET_SYSTEM_ACRE "acre"
#define NET_SYSTEM_TFAR "tfar"
// THE RADIO ROWS (user, 2026-12-20: "a second chip row if there is a second
// radio, 3rd if 3 radios ... make the chips a little less wide ... say what the
// radio is in a short form"; FUNC(netChannels)): one row per radio carried, its
// short name in front, a chip per channel of the player's radio layout, by name.
// A radio the layout leaves out shows its first channels as CH n. The tablet
// shows RADIO_TABLET_CHIPS a row; the phone and side devices RADIO_OVERLAY_CHIPS,
// the arrows turning the page. A held radio key works the first row, the second
// modifier the second row.
#define RADIO_CHIP_FALLBACK "CH %1"
// An unnamed PRC-343 chip: its bank and channel (FUNC(netChannels)); ACRE counts
// its channels on across banks of RADIO_343_BANK.
#define RADIO_343_BASE "ACRE_PRC343"
#define RADIO_343_BANK 16
#define RADIO_CHIP_BANK "B%1 CH%2"
#define RADIO_ACRE_PREFIX "ACRE_"
#define RADIO_FALLBACK_CHANNELS 8
#define RADIO_TABLET_CHIPS 9
#define RADIO_OVERLAY_CHIPS 4
#define RADIO_OVERLAY_ROWS 3
// The row's name cell, in tablet design units and in the walking view's text widths.
#define RADIO_LABEL_U 70
#define RADIO_LABEL_K 3.5
// THE RADIO PAGE (FUNC(radioPageView)): its columns (FUNC(overlayTable)), the
// names over them and its words.
#define RADIO_PAGE_COLS [[0, "left"], [0.36, "left"], [0.54, "left"], [0.66, "left"]]
#define RADIO_PAGE_TITLES ["NET", "STATE", "EAR", "ON AIR"]
#define RADIO_PAGE_CHROME_LINES 4
#define RADIO_PAGE_TITLE "RADIO"
#define RADIO_PAGE_SYSTEMS [[NET_SYSTEM_TFAR, "TFAR"], [NET_SYSTEM_ACRE, "ACRE"], [NET_SYSTEM_VOICE, "VOICE"]]
#define RADIO_PAGE_EAR_BOTH "B"
#define RADIO_PAGE_EARS [["L", "LEFT"], ["R", "RIGHT"], [RADIO_PAGE_EAR_BOTH, "BOTH"]]
#define RADIO_PAGE_TALK "TALK"
#define RADIO_PAGE_LISTEN "LISTEN"
#define RADIO_PAGE_MUTED "MUTED"
#define RADIO_PAGE_NO_LINK "NO LINK"
#define RADIO_PAGE_NO_SYSTEM "NO RADIO"
#define RADIO_PAGE_NONE "NO RADIO AND NO VOICE"
#define RADIO_PAGE_NO_NETS "NO NETS"
#define RADIO_PAGE_QUIET "QUIET"
#define RADIO_PAGE_TALKING "%1 TALKING"
#define KEY_NETS_MUTE ["MUTE %1", "UNMUTE %1"]
// The keys nets 1-8 sit on: the tablets', and the small devices', whose F5-F8
// are the arrows.
#define KEY_NETS_TABLET HINT_APP_KEYS
#define KEY_NETS_SMALL ["F1", "F2", "F3", "F4", "UP", "DOWN", "LEFT", "RIGHT"]
// A label that still runs over its lines is set this much smaller, at most this
// many times (FUNC(hintFit)).
#define HINT_SHRINK_K 0.92
#define HINT_SHRINK_MAX 12

// ---- POP-UP HINTS (user, 2026-12-12) ----------------------------------------
// A card that says what you are looking at and which keys do what, the first
// time each thing opens (FUNC(tipShow), FUNC(tips)). GOT IT keeps it closed for
// good, HINTS OFF stops them all; both in the player's profile and settings.
#define TIPS_SEEN_PROFILE "tacbft_devices_tipsSeen"
#define TIP_MAP "map"
#define TIP_SMALL_PREFIX "small:"
#define TIP_W_U 408
#define TIP_ROW_U 28
#define TIP_PAD_U 14
#define TIP_BUTTON_H_U 40
#define TIP_GOT_IT "GOT IT"
#define TIP_OFF "HINTS OFF"
// A small device's card: its share of the map's width, and its text against the
// device's own.
#define TIP_SMALL_W_K 0.8
#define TIP_SMALL_CLOSE "ANY DEVICE KEY CLOSES THIS"
#define HINT_SCROLL ["SCROLL UP", "SCROLL DOWN"]
#define HINT_MSG_PICK ["NEWER", "OLDER"]
#define HINT_MOVE_CALL "MOVE CALL"
// A question's paging is Shift + up / down (tacbft_devices_replyUp / Down).
#define HINT_PAGE_UP "SHIFT: PAGE UP"
#define HINT_PAGE_DOWN "SHIFT: PAGE DOWN %1/%2"
// Two answers on one page are a yes / no: they go on left / right
// (tacbft_tacpad_fnc_askKey, ASK_YES_NO).
#define HINT_YES_NO 2
// The walking pages a device can show: MAP, then each live tile's app.
#define PAGE_LIST ([PAGE_MAP] + (GVAR(pageTiles) apply {_x # 0}))

// ---- THE BOOT SCREEN (docs/new/DESIGN_OS.md section 9, O14, O42, O43; build step 6)
// Decoration: ghostOS with the ghost logo and Linux-like boot text, then a
// TAC//BFT starting screen. Once per life per device: the first time it shows,
// and again after a respawn (FUNC(boot)). Fixed length per device (3 to 6 s;
// the lengths are Claude's pick), same text everywhere, no key skips it.
#define BOOT_LOGO QPATHTOF(data\ghost_logo.paa)
#define BOOT_SECONDS [["large", 6], ["uav", 6], ["rdc", 6], ["vehicle", 6], [FLIGHT_FRAME, 6], [BOAT_FRAME, 6], ["phone", 3], [FLIGHT_PHONE_FRAME, 3], ["airLeft", 4], ["airRight", 4], ["airArrowsLeft", 4], ["airArrowsRight", 4]]
#define BOOT_SECONDS_DEFAULT 4
// The ghostOS part's share of the boot; the TAC//BFT screen has the rest.
#define BOOT_OS_SHARE 0.65
#define BOOT_TICK 0.05
// One text line, in design units of the device's class canvas (HINT_DESIGN);
// the logo's height as a share of the screen's.
#define BOOT_LINE_U 22
#define BOOT_LOGO_K 0.32
#define BOOT_TITLE_K 3
#define BOOT_BAR_U 10
#define BOOT_GROUND [0.04, 0.04, 0.04, 1]
#define BOOT_BAR_COLOUR [0.263, 0.627, 0.278, 1]
#define BOOT_BAR_BACK [1, 1, 1, 0.15]
#define BOOT_INK [1, 1, 1, 1]
#define BOOT_DIM [0.66, 0.66, 0.64, 1]
#define BOOT_TEXT_K 0.8
#define BOOT_TITLE_TEXT_K 0.9
#define BOOT_BAR_GAP_K 1.5
#define BOOT_BAR_W_K 0.5
#define BOOT_LINES [ \
    "ghostOS 4.2 (tty1)", \
    "[    0.000000] Booting ghostOS kernel 6.8.12-ghost", \
    "[    0.012441] Memory: 4096M available", \
    "[    0.104213] gps0: receiver online", \
    "[    0.210877] mesh0: radio link up", \
    "[  <t color='#43a047'>OK</t>  ] Started Datalink Service.", \
    "[  <t color='#43a047'>OK</t>  ] Started Position Reporting.", \
    "[  <t color='#43a047'>OK</t>  ] Reached target Blue Force Tracking." \
]
#define BOOT_TITLE "TAC//BMS"
#define BOOT_STARTING "STARTING"

// ---- THE SMALL DEVICES' RADIO APP'S TABS (DESIGN_OS.md O27, 2026-12-06)
// NETS is TAC-BFT's; every other tab is one an addon added (GVAR(radioPages)
// - TAC-VOIP's CALLS and MANAGE: the base BFT has no calling). The tablet's
// RADIO tab keys step the same list (FUNC(tabletRadioTab)). What an empty
// list says when the tab does not say.
#define RADIO_TAB_NETS "nets"
#define RADIO_TABS_ALL ([RADIO_TAB_NETS] + (GVAR(radioPages) apply {_x param [0, ""]}))
#define RADIO_EMPTY_TEXT "Nothing here."

// ---- THE NAV PAGE (docs/new/PLAN_ATAK_STYLE.md step 18) ------------------------
// The small devices stay readouts (O17): the nav readout is one more page
// after the apps (FUNC(navPageView)). An arrow at its top turned to the NAV TO
// target from where you face (FUNC(navPageArrow), drawn by FUNC(overlayPage)),
// the target's range and bearing, the range and bearing to what was selected
// last on MAP FIRST (GVAR(navSelected), FUNC(mfDetails)), and the nearest
// hostile marks you can read (quick drop's HOSTILE, colour key "opfor").
#define NAV_PAGE "nav"
#define NAV_PAGE_TITLE "NAV"
#define NAV_PAGE_NONE "NO NAV TARGET"
#define NAV_PAGE_SELECTED "SELECTED  %1"
#define NAV_PAGE_HOSTILE "HOSTILE MARKS"
#define NAV_PAGE_HOSTILE_NONE "NONE"
#define NAV_PAGE_HOSTILE_KEY "opfor"
#define NAV_PAGE_HOSTILE_PREFIX "o_"
#define NAV_PAGE_MARK "MARK"
#define NAV_PAGE_KIND_MARKER "marker"
#define NAV_PAGE_HOSTILE_MAX 3
#define NAV_PAGE_TEXT_GAP "  "
// A page's arrow (GVAR(pageArrows)): its side, a share of the page's height,
// and at most this share of its width; turned about its centre.
#define PAGE_ARROW_TEX QPATHTOF(data\nav_arrow_ca.paa)
#define PAGE_ARROW_K 0.3
#define PAGE_ARROW_W_K 0.5
#define PAGE_ARROW_CENTRE 0.5
#define PAGE_ARROW_NONE -1
#define PAGE_TURN_FULL 360

// ---- PRESETS AND FIRST BOOT SETUP (user, 2026-12-12) ---------------------------
// "preset of customizations, for sf units mech/armor and reg infantry"; "as
// part of the first boot the text scroll, then a prompt to set the preset and
// a role question ... leader, inf, medic, eng"; "once that is saved never ask
// again but in settings have a reset device option to rerun it".
// The unit is the server's or mission's setting (tacbft_devices_unit; user,
// 2026-12-13), the role the player's pick: TAC-BFT has no roles (roles come from a
// separate PAC mod).
// A preset sets the player's own choices (FUNC(presetApply)); he changes any
// of them after.
// UNITS: [id, name, phone and side device keys 1-4, layers on, layers off (every
// device), DROP MARK's first mark (tacbft_draw_mark1), the LEFT arrow's quick look]. App keys
// take only the key apps (SOFT_KEY_IDS). The tablet's keys are the same for
// every unit; the player changes them in SETTINGS > KEYS.
#define PRESET_UNITS [ \
    ["sf", "SPECIAL FORCES", [MSG_APP, "squad", "radio", "settings"], \
        ["enemy", "numbers", "threat", "impact"], ["sustain"], "opfor:recon", NAV_PAGE], \
    ["mech", "MECH / ARMOR", [MSG_APP, "squad", "radio", "settings"], \
        ["friendly", "enemy", "measures", "sustain"], [], "opfor:armor", "c2"], \
    ["inf", "INFANTRY", [MSG_APP, "squad", "radio", "settings"], \
        ["squad", "friendly", "enemy", "measures"], ["impact"], "opfor:inf", NAV_PAGE] \
]
// ROLES, on top of the unit: [id, name, app on small key 4 ("" keeps the
// unit's), layers on, the LEFT arrow's quick look ("" keeps the unit's)].
#define PRESET_ROLES [ \
    ["leader", "LEADER", "", ["friendly", "measures"], "c2"], \
    ["rifle", "INFANTRY", "", [], ""], \
    ["medic", "MEDIC", "medic", [], "medic"], \
    ["eng", "ENGINEER", "", ["measures", "sustain"], "c2"] \
]
#define PRESET_ROLE_KEY 3
// The device classes whose layers a preset sets (tacbft_bft_fnc_setLayer).
#define PRESET_LAYER_CLASSES ["full", "landscape", "portrait", "vehicle"]
// The unit setting as it ships.
#define PRESET_UNIT_DEFAULT "inf"
// The saved answer, [unit, role]; none until the setup is answered.
#define PRESET_PROFILE "tacbft_devices_preset"
#define PRESET_RESET_DO "RUN SETUP"
// SETTINGS > KEYS, one device at a time (FUNC(settingsRows)).
#define KEYS_PAGES ["TABLET", "TABLET: MORE PAGES", "TWO PANELS: SHIFT F3 / F4", "PHONE", "FLIGHT PANELS", "OTHER KEYS"]
#define KEYS_PAGE_TABLET 0
#define KEYS_PAGE_MORE 1
#define KEYS_PAGE_CYCLE 2
#define KEYS_PAGE_PHONE 3
#define KEYS_PAGE_SIDE 4
// THE PLAYER'S OWN ORDERS (user, 2026-12-13: "players need to define the order of
// all apps, also include a none"; FUNC(appOrder)): the pages MORE turns the F keys
// to, and the apps Shift + F3 / F4 step through on two flight panels
// (2026-12-24). Saved as ids with ORDER_NONE for an empty place; an empty
// setting is the usual order. CYCLE_SLOTS: the places SETTINGS > KEYS shows
// for them.
#define ORDER_MORE "more"
#define ORDER_CYCLE "cycle"
#define ORDER_NONE "none"
#define ORDER_NONE_NAME "NONE"
#define CYCLE_SLOTS 8
#define KEYS_HOLD "HOLD FOR A QUICK LOOK"
// The setup over the tablet's screen after the boot (FUNC(setup)), a display
// of its own over the dialog: a title, the step, a button per answer.
#define SETUP_DISPLAY "RscDisplayEmpty"
#define SETUP_TITLE "SET UP THIS DEVICE"
#define SETUP_ROLE "YOUR ROLE"
#define SETUP_HINT "CHANGE IT ANY TIME IN SETTINGS > SETUP"
#define SETUP_W_K 0.5
#define SETUP_ROW_K 0.09
#define SETUP_GAP_K 0.025
#define SETUP_TOP_K 0.12

// SIDE LAYOUT A (owner, 2026-12-23: "the side devices need a completely
// different layout for apps, you can not take the phone layout and make it
// fit"; design board A, LIST): a 3:5 panel's app page takes the whole room
// between the status row and the radio chips - a one-line header (name,
// qualifier, count), full-width rows (two lines an item, one a label / value
// pair), the picked row outlined, a foot line with the Shift keys, the key
// labels in a column on the key edge (FUNC(sidePage), FUNC(sideList),
// FUNC(sideDraw)). A row is [kind, ...]:
//     SIDE_ROW_ITEM  [kind, title, right, sub, sub right, right RGBA or [], dim, bold]
//     SIDE_ROW_RICH  [kind, line 1 left, line 1 right, line 2 left, line 2 right], structured
//     SIDE_ROW_PAIR  [kind, label, value, value RGBA or []]
//     SIDE_ROW_TEXT  [kind, structured text], one line
//     SIDE_ROW_HEAD  [kind, a section's name]
#define SIDE_ROW_ITEM "item"
#define SIDE_ROW_RICH "rich"
#define SIDE_ROW_PAIR "pair"
#define SIDE_ROW_TEXT "text"
#define SIDE_ROW_HEAD "head"
// The key labels' column, in the 600-wide canvas's units, while a page shows
// with key labels on (tacbft_devices_hintsSmall).
#define SIDE_KEYS_U 120
// The picked row's outline, in screen pixels; the header's lift, the ink at
// this alpha over the ground.
#define SIDE_PICK_PX 2
#define SIDE_HEAD_ALPHA 0.1
// A label / value row: the label's share of the row.
#define SIDE_PAIR_LABEL_K 0.4
// A pair row's air, a share of a row's (FUNC(sideDraw)): a 9-line on one page.
#define SIDE_PAIR_PAD_K 0.15
// The air between a row's left and right words, in text heights.
#define SIDE_WORD_GAP_K 0.5
#define SIDE_CLIP_MORE "..."
#define SIDE_POS "%1 / %2"
#define SIDE_SEP " - "
// The foot lines.
#define SIDE_FOOT_MSG "SHIFT UP / DOWN PICK - SHIFT RIGHT REPLY"
#define SIDE_FOOT_SHIFT "SHIFT %1 %2"
// The app panel of two (FUNC(sidePage), FUNC(sideKey)).
#define SIDE_FOOT_PICK "UP / DOWN PICK - RIGHT OPEN"
#define SIDE_FOOT_SCROLL "UP / DOWN SCROLL"
#define SIDE_FOOT_DEEP "LEFT BACK - UP / DOWN SCROLL"
// A message in full: the section its quick replies are under (FUNC(sidePage)).
#define SIDE_REPLIES_HEAD "QUICK REPLIES"
// TWO PANELS ARE ONE DEVICE (user, 2026-12-24: "the non-primary one is a map,
// and the one with the F keys is an app"; "the screens are supposed to be like
// an extension of each other"; FUNC(overlayPair)): the panel with the F keys
// always shows an app, the other always the map, with no status row of its
// own; the radio rows split between them, the first half (the odd one too)
// under the app panel (FUNC(overlayRows)).
#define PAIR_ROLE_MAIN "main"
// Two panels' Shift + F3 / F4 (FUNC(sideKey); user, 2026-12-24: "scroll
// through the apps on the active one with the F keys"), the F7 / F8 keybinds:
// the F-key panel's app before / after. F1-F4 open the apps set for the
// panels' keys, as on one panel. THE ARROW KEYS (F5-F8) ARE THE F-KEY PANEL'S
// (user, 2026-12-24: "the message reader with the arrow keys being able to
// expand it and read down, scroll up and down"); Shift + F1 / F2 zoom the map
// panel's map, and Alt + F1-F4 are the map panel's four keys (KEY_PANEL_ARROWS).
#define SIDE_KEY_APP_PREV (KEY_INDEX_F5 + 2)
#define SIDE_KEY_APP_NEXT (KEY_INDEX_F5 + 3)
#define SIDE_KEY_ZOOM_IN KEY_INDEX_F5
#define SIDE_KEY_ZOOM_OUT (KEY_INDEX_F5 + 1)
#define PAIR_ROLE_EXT "ext"
#define PAIR_NETS 2
// Two flight panels' Shift + F3 / F4 apps by default (FUNC(appOrder)): the
// messages and FLIGHT.
#define PAIR_CYCLE_DEFAULT [MSG_APP, FLIGHT_PAGE]
// The map panel's four keys on Alt + F1-F4: [keybind's last part, key index,
// title]. The ids are the old arrows', so a player's own binding stays.
// Their keybinds are QGVAR(button) + "_" + the label; the label is this + the arrow.
#define PANEL_KEY_PREFIX "panel"
#define KEY_PANEL_ARROWS [["panelUp", KEY_INDEX_UP, "Flight panels: map zoom out"], ["panelDown", KEY_INDEX_DOWN, "Flight panels: map zoom in"], ["panelLeft", KEY_INDEX_LEFT, "Flight panels: map layer"], ["panelRight", KEY_INDEX_RIGHT, "Flight panels: map key app"]]
// THE MAP PANEL'S LEFT KEY (user, 2026-12-24: "F7 customizable but default
// height layer on"; tacbft_devices_mapKey3, FUNC(mapLayerToggle)): a BFT map
// layer group turned on / off, [id, BFT layer ids, name]. Height shading by
// default. The ids are BFT's (tacbft_bft LAYERS); SHOW_NO is its "off".
#define MAP_KEY_LAYERS [["height", ["height"], "HEIGHT SHADING"], ["measures", ["measures", "airspace"], "CONTROL MEASURES"], ["threat", ["threat", "impact"], "DANGER AREAS"], ["runways", ["runways", "helipads"], "RUNWAYS AND HELIPADS"], ["friendly", ["friendly"], "FRIENDLY"], ["enemy", ["enemy", "numbers"], "ENEMY"], ["sustain", ["sustain"], "SUPPLY POINTS"], ["sensor", ["sensor"], "SENSORS"]]
#define MAP_KEY_LAYER_DEFAULT 1
#define MAP_LAYER_SHOW_NO "no"
// The flight panels' status line (FUNC(overlayDraw)): these cells, values
// only, and the value a cell with no source has (FUNC(overlayStatus)), left
// out there.
#define PANEL_STATUS_CELLS ["GPS", "HDG", "BATT"]
// The speed cell's value, km/h (FUNC(overlayProviders)).
#define SPD_FORMAT "%1 KM/H"
// THE HEADING CELL (FUNC(overlayProviders), HDG): degrees round, digits, the degree sign.
#define HDG_DEGREES 360
#define HDG_DIGITS 3
#define HDG_DEGREE_SIGN 176
#define STATUS_NO_VALUE "--"
// The walking map's aim is corrected only for a miss of at least this many
// metres (FUNC(overlayFollow)); less is the man moving between frames.
#define FOLLOW_MISS_MIN 2
// The flight panels' frames: their map has no squad name key (user,
// 2026-12-24: "not needed for flight"; tacbft_bft_fnc_drawMemberKey).
#define FLY_PANEL_FRAMES ["airLeft", "airRight", "airArrowsLeft", "airArrowsRight"]
#define SIDE_THREAD "THREAD"
#define SIDE_CLAIMED "CLAIMED"
#define SIDE_LAST "LAST"
#define SIDE_REPLIES "REPLIES"
#define SIDE_NEW "%1 NEW"
#define SIDE_NETS "%1 NETS"
#define SIDE_EAR "EAR %1"
#define SIDE_NET_STATE "STATE"
#define SIDE_NET_ONAIR "ON AIR"
#define SIDE_NET_EAR "EAR"
#define SIDE_RADIO_CHANNEL "CHANNEL"
#define SIDE_NET_RISK "TX RISK"
#define SIDE_NOBODY "NOBODY"

// NET TRANSMIT RISK (owner, 2026-12-24): a colour on every net / channel chip,
// green the channel is clear, yellow transmitting is risky, red dangerous.
// TAC-BFT has no electronic-warfare source: another mod sets it
// (FUNC(setNetRisk), FUNC(netRisk)); every net is clear until one does. The
// chip shows it as a bar along its inside bottom, NET_RISK_PX screen pixels.
#define NET_RISK_CLEAR 0
#define NET_RISK_RISKY 1
#define NET_RISK_DANGER 2
#define NET_RISK_COLOURS [COLOUR_NET_OK, COLOUR_WARN, COLOUR_ALERT]
#define NET_RISK_WORDS ["CLEAR", "RISKY", "DANGER"]
#define NET_RISK_PX 3
// The squad's name key on the walking map, a share of its text size
// (FUNC(overlayPlace)): the one text size (user, 2026-12-24: "too small").
#define MEMBER_KEY_WALK_K 1
// The player's Squad names size on it (tacbft_devices_squadNamesSize), a share of that.
#define SQUAD_NAMES_SIZE_MIN 0.5
#define SQUAD_NAMES_SIZE_MAX 2
#define SQUAD_NAMES_SIZE_DEFAULT 1
#define SQUAD_NAMES_SIZE_STEP 0.25
// The walking view's compass stands this many text heights in from the map's corner (FUNC(overlayPlace)).
#define WALK_COMPASS_INSET_K 0.3
// HOW TO USE THE DEVICES (FUNC(diary)): the map screen's diary subject.
#define DIARY_SUBJECT "tacbms"
#define DIARY_NAME "TAC-BMS"
