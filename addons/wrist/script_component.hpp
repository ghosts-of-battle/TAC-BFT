#define COMPONENT wrist
#define COMPONENT_BEAUTIFIED Wrist
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\z\tacbft\addons\main\script_macros.hpp"

// TAC//WRIST (docs/DESIGN_WATCH.md). Not "watch": jmsb's `watch` addon is the
// Watch HUD and owns the context action key.

// ------------------------------------------------------------- screens -----
#define SCREEN_TIME "time"
#define SCREEN_SQUAD "squad"
#define SCREEN_NAV "nav"
#define SCREEN_HALO "halo"
#define SCREEN_DIVE "dive"
#define SCREEN_NET "net"
// The order is the page dots' order (DESIGN_WATCH_MOCKUPS.html, section 2).
#define WRIST_SCREENS [SCREEN_TIME, SCREEN_SQUAD, SCREEN_NAV, SCREEN_HALO, SCREEN_DIVE, SCREEN_NET]
// Only these need a phone, side device or tablet (section 6).
#define WRIST_PAIRED_SCREENS [SCREEN_SQUAD, SCREEN_NET]
// Auto screens, strongest first (section 5).
#define WRIST_AUTO_SCREENS [SCREEN_DIVE, SCREEN_HALO, SCREEN_NAV]
// The screens the mockup draws the status line on. Section 3b says every
// screen; the mockup shows it on Time and Nav only (open question).
#define WRIST_STATUS_SCREENS [SCREEN_TIME, SCREEN_NAV]

// The watch's own keys (FUNC(button)) - not the device keys, which are the
// net chips (user, 2026-12-05: "the buttons conflict").
#define KEY_F1 0
#define KEY_F2 1
#define KEY_F3 2
#define KEY_F4 3
#define KEY_LEFT 4
#define KEY_RIGHT 5
// [keybind id, name, tooltip, button index, default [DIK, [shift, ctrl, alt]]].
// The watch's four keys are F9 / F10 and Shift + F9 / F10 (owner, 2026-12-06);
// the fifth, pin, stays on O with a modifier ("also use the + O where it does
// not conflict"). With tacbft_devices loaded its key layout gives the default
// (tacbft_devices_fnc_keyDefault: numpad 9 / 0 in the numpad layout); these
// are the F row's.
#define WRIST_KEYS [ \
    ["wristNext", "Wrist watch: next screen", "Only while the watch is up. F10 by default (numpad layout: numpad 0).", KEY_RIGHT, [DIK_F10, [false, false, false]]], \
    ["wristPrev", "Wrist watch: previous screen", "Only while the watch is up. F9 by default (numpad layout: numpad 9).", KEY_LEFT, [DIK_F9, [false, false, false]]], \
    ["wristOption", "Wrist watch: option", "The open screen's option (Squad: the range, Nav: the next waypoint). Only while the watch is up. Shift + F9 by default (numpad layout: Shift + numpad 9).", KEY_F1, [DIK_F9, [true, false, false]]], \
    ["wristLight", "Wrist watch: backlight", "Night: dim or full. Only while the watch is up. Shift + F10 by default (numpad layout: Shift + numpad 0).", KEY_F4, [DIK_F10, [true, false, false]]], \
    ["wristPin", "Wrist watch: pin screen", "Holds the screen shown; automatic screens off until pressed again. Only while the watch is up. Shift + Alt + O by default.", KEY_F2, [DIK_O, [true, false, true]]] \
]

// ----------------------------------------------------------- raise key -----
#define DIK_O 24
// F9 / F10, the watch's keys (the values of \a3\ui_f\hpp\definedikcodes.inc).
#define DIK_F9 67
#define DIK_F10 68
// A press shorter than this is a tap: the watch stays up. Longer is a look:
// it goes when the key is let go. Not checked against the vanilla watch.
#define WRIST_TAP_S 0.3
// Screens and the ring refresh this often while the watch is up (section 5).
// Nothing runs while it is down.
#define WRIST_TICK 0.2

// The watch slot holds this; ACE hides the analogue watch from the tag.
#define WATCH_ITEM QGVAR(watch)

// ------------------------------------------------------------ the art -----
// The watch is square art; its size is a fraction of the safe zone height at 100%.
#define WRIST_BASE_H 0.26
// docs/images/TAC_WRIST_WATCH_layout.json "screen": the round screen cut out
// of the art, as fractions of the texture.
#define WRIST_SCREEN_CX 0.5
#define WRIST_SCREEN_CY 0.5
#define WRIST_SCREEN_R 0.2168
// Inside the screen everything is placed in the mockup's own units: the
// screen's bounding square is -100..100 (DESIGN_WATCH_MOCKUPS.html).
#define UNITS 100
// ctrlSetAngle turns a picture about this point of itself (its middle).
#define ROTATE_CENTRE 0.5
#define SCREEN_BOX [-100, -100, 200, 200]

// Textures (tools/gen_wrist_art.py). All marks are white, tinted at runtime.
#define TEX_FACE QPATHTOF(data\wrist_face_ca.paa)
#define TEX_RING QPATHTOF(data\wrist_ring_ca.paa)
#define TEX_TICKS QPATHTOF(data\wrist_ticks_ca.paa)
#define TEX_RANGE QPATHTOF(data\wrist_range_ca.paa)
#define TEX_TRACK QPATHTOF(data\wrist_track_ca.paa)
#define TEX_DISC QPATHTOF(data\wrist_disc_ca.paa)
#define TEX_NOTCH QPATHTOF(data\wrist_notch_ca.paa)
#define TEX_ARROW QPATHTOF(data\wrist_arrow_ca.paa)
#define TEX_SELF QPATHTOF(data\wrist_self_ca.paa)

// Fonts as the tablet (section 3b): numbers and labels.
#define FONT_NUM "EtelkaMonospacePro"
#define FONT_NUM_BOLD "EtelkaMonospaceProBold"
#define FONT_LABEL "RobotoCondensed"
#define FONT_LABEL_BOLD "RobotoCondensedBold"
// Text is given by its baseline, as the mockup's SVG gives it. A line's box is
// its font size tall and starts this much of the size above the baseline.
// Not checked in game.
#define TEXT_ASCENT 0.78
// A text control's width; the text is aligned inside it.
#define TEXT_BOX_W 200
// Text boxes end at the screen circle (section 3b: "Keep everything inside the screen circle").
#define TEXT_R UNITS
#define ANCHOR_CENTRE "C"
#define ANCHOR_LEFT "L"
#define ANCHOR_RIGHT "R"
#define ZONE_LABEL "label"
#define ZONE_MAIN "main"
#define ZONE_SECOND "second"
#define ZONE_THIRD "third"
#define ZONE_ACCENT "accent"
#define ZONE_RANGE "range"
#define ZONE_BOX "box"
#define ZONES_TEXT [ZONE_LABEL, ZONE_MAIN, ZONE_SECOND, ZONE_THIRD, ZONE_ACCENT, ZONE_RANGE]
// An accent box: filled with the accent and lettered in the ground (HALO,
// Net), or the ground at BOX_GROUND_ALPHA lettered in ink (Squad).
#define BOX_ACCENT "accent"
#define BOX_GROUND "ground"
#define BOX_GROUND_ALPHA 0.85

// ------------------------------------------------------------- colours -----
// Section 10: without tacbft_tacpad the screen takes TAC-BFT Night's values
// (tacbft_tacpad_fnc_theme "nightJmsb"): ground, ink, accent, line.
#define NIGHT_THEME [[0.125, 0.149, 0.110, 1], [0.914, 0.894, 0.831, 1], [0.761, 0.659, 0.471, 1], [0.914, 0.894, 0.831, 0.20]]
// The three meaning colours (section 3b). Waypoint blue is tacbft_bft's
// Friendly colour (the mockup's #4A90D9 is its default) and hostile red its
// Hostile colour; these are their defaults, used when BFT is not loaded.
#define WAYPOINT_FALLBACK [0.290, 0.565, 0.851]
#define HOSTILE_FALLBACK [0.851, 0.325, 0.310]
// Link green: tacbft_bft's link dot green (LINK_COLOURS). BFT has no setting for it.
#define LINK_GREEN [0.30, 0.80, 0.35, 1]
// The white edge round a ring dot, and the dark letter on a squad dot (mockup).
#define DOT_EDGE_RGBA [1, 1, 1, 1]
#define LETTER_RGBA [0.067, 0.067, 0.067, 1]
// Unlit at night the screen's marks are dim (F4, the backlight).
#define UNLIT_NIGHT_ALPHA 0.35
#define NIGHT_SUN 0.5

// ------------------------------------------------------------- the ring -----
// Section 3b "The ring", drawn as the mockup draws it.
#define RING_R 93
#define NOTCH_BOX [-5, -100, 10, 9]
#define N_DISC_R 6.5
#define N_TEXT_SIZE 9
#define N_TEXT_DROP 3
#define RING_DOT_R 6
#define RING_DOT_EDGE 1.2
#define RING_DOTS_MAX 4
// "Nearest largest": the nearest dot is the mockup's size, the others this
// much of it. The doc gives no size for them (open question).
#define RING_DOT_FAR_SCALE 0.7

// ------------------------------------------------------ the status line -----
#define STATUS_Y -58.5
#define STATUS_SIZE 9
#define STATUS_ALPHA 0.8
#define STATUS_DOT_X -30
#define STATUS_DOT_Y -62
#define STATUS_DOT_R 3.5
#define STATUS_WORD_X -23
#define STATUS_NET_X 34
// The mark while someone talks: the Net screen's activity dot, after the net
// name. Not drawn in the mockup (open question).
#define TALK_GAP 3
#define WORD_LINK "LINK"
#define WORD_NO_LINK "NO LINK"

// ---------------------------------------------------------- page dots -----
#define PAGE_Y 74
#define PAGE_X0 -22.5
#define PAGE_STEP 9
#define PAGE_R 2.6
#define PAGE_OFF_ALPHA 0.3

// --------------------------------------------------- layout per screen -----
// Each zone: [x, baseline y, size, font, alpha, anchor], from the mockup's
// screens. The box: [x, y, w, h, kind]. Section 3b's zones, top to bottom:
// status line, label, main, second line, accent line, page dots.
#define LAYOUT_TIME [[ZONE_MAIN, [0, -8, 44, FONT_NUM_BOLD, 1, ANCHOR_CENTRE]], [ZONE_SECOND, [0, 14, 13, FONT_NUM, 0.85, ANCHOR_CENTRE]], [ZONE_THIRD, [0, 34, 17, FONT_NUM_BOLD, 1, ANCHOR_CENTRE]], [ZONE_ACCENT, [0, 54, 11, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE]]]
#define LAYOUT_SQUAD [[ZONE_RANGE, [60, -2, 8, FONT_LABEL, 0.6, ANCHOR_RIGHT]], [ZONE_ACCENT, [0, 62.5, 9.5, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE]], [ZONE_BOX, [-46, 52, 92, 14, BOX_GROUND]]]
#define LAYOUT_NAV [[ZONE_MAIN, [0, 22, 26, FONT_NUM_BOLD, 1, ANCHOR_CENTRE]], [ZONE_SECOND, [0, 38, 12, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE]], [ZONE_ACCENT, [0, 54, 10.5, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE]]]
#define LAYOUT_HALO [[ZONE_LABEL, [0, -38, 9.5, FONT_LABEL, 0.75, ANCHOR_CENTRE]], [ZONE_MAIN, [0, 2, 46, FONT_NUM_BOLD, 1, ANCHOR_CENTRE]], [ZONE_SECOND, [0, 22, 15, FONT_NUM, 1, ANCHOR_CENTRE]], [ZONE_ACCENT, [0, 44.5, 12, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE]], [ZONE_BOX, [-34, 31, 68, 18, BOX_ACCENT]]]
#define LAYOUT_DIVE [[ZONE_LABEL, [0, -38, 9.5, FONT_LABEL, 0.75, ANCHOR_CENTRE]], [ZONE_MAIN, [0, 2, 46, FONT_NUM_BOLD, 1, ANCHOR_CENTRE]], [ZONE_SECOND, [0, 24, 14, FONT_NUM, 1, ANCHOR_CENTRE]], [ZONE_ACCENT, [0, 44, 10.5, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE]]]
#define LAYOUT_NET [[ZONE_LABEL, [0, -38, 9.5, FONT_LABEL, 0.75, ANCHOR_CENTRE]], [ZONE_MAIN, [0, -8, 32, FONT_NUM_BOLD, 1, ANCHOR_CENTRE]], [ZONE_ACCENT, [0, 14.5, 10.5, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE]], [ZONE_BOX, [-44, 2, 88, 17, BOX_ACCENT]]]
#define WRIST_LAYOUT createHashMapFromArray [[SCREEN_TIME, createHashMapFromArray LAYOUT_TIME], [SCREEN_SQUAD, createHashMapFromArray LAYOUT_SQUAD], [SCREEN_NAV, createHashMapFromArray LAYOUT_NAV], [SCREEN_HALO, createHashMapFromArray LAYOUT_HALO], [SCREEN_DIVE, createHashMapFromArray LAYOUT_DIVE], [SCREEN_NET, createHashMapFromArray LAYOUT_NET]]
// Between the parts of one line, as the mockup writes them.
#define SEP " · "

// ---------------------------------------------------------------- squad -----
// The radar: two range rings (r 62 = the range, and 31), your arrow at the
// centre, each member a dot with his role (section 5, mockup "Squad").
#define WRIST_DOTS 12
#define RADAR_R 62
#define SELF_BOX [-9, -9, 18, 18]
#define MEMBER_R 9
#define MEMBER_TEXT_SIZE 8.5
#define MEMBER_TEXT_DROP 3.2
// tacbft_tacpad_fnc_roleShort can be a whole role description; the dot holds this many letters.
#define ROLE_CHARS 3
#define SQUAD_RANGES [50, 100, 250]
#define TEAM_COLOURS createHashMapFromArray [["MAIN", [1, 1, 1]], ["RED", [0.90, 0.22, 0.21]], ["GREEN", [0.26, 0.63, 0.28]], ["BLUE", [0.12, 0.53, 0.90]], ["YELLOW", [0.99, 0.85, 0.21]]]
// tacbft_bft record fields (bft script_component.hpp TRACK_*).
#define BFT_TRACK_POS 3
#define BFT_STATE_LIVE "live"
#define BFT_STATE_STALE "stale"
#define BFT_STATE_DROPPED "dropped"
#define BFT_LINK_RED "red"

// ------------------------------------------------------------------ nav -----
// The arrow sits this far from the centre, toward the waypoint, and turns to it.
#define ARROW_ORBIT 30
#define ARROW_BOX 40
#define KM 1000
#define TENTHS 10
#define KMH_PER_MS 3.6
// Slower than this (m/s) there is no time to go.
#define MOVING_MS 0.5
#define NO_VALUE "--"
#define WAYPOINT_NAME "WAYPOINT"
// The tablet's NAV TO target (tacbft_draw_navTo), first on the Nav screen.
#define NAV_TARGET_NAME "NAV"

// ------------------------------------------------------------ HALO, dive -----
// Freefall: on foot, off the ground, falling faster than this (m/s).
#define FREEFALL_VZ -8
#define FEET_PER_METRE 3.28084
#define ALT_AGL 0
#define ALT_ASL 1
#define UNITS_METRES 0
#define UNITS_FEET 1
// The arc that empties to the opening height: r 78, stroke 5, from the top
// clockwise, drawn as overlapping dots.
#define ARC_R 78
#define ARC_DOT_R 2.5
#define ARC_DOTS 120

// ------------------------------------------------------------------ net -----
// The other nets under the active one (mockup "Net").
// tacbft_common_fnc_netState: a row's active flag.
#define NET_STATE_ACTIVE 3
#define NET_ROWS 3
#define NET_ROW_Y 32
#define NET_ROW_STEP 12
#define NET_DOT_X -36
#define NET_DOT_RISE 3
#define NET_DOT_R 2.8
#define NET_DOT_OFF_ALPHA 0.3
#define NET_TEXT_X -29
#define NET_TEXT_SIZE 10
#define NET_TEXT_ALPHA 0.9
#define NET_MUTED_ALPHA 0.45
#define NET_TAG_X 40
#define NET_TAG_SIZE 8.5
#define NET_TAG_ALPHA 0.5
#define NET_TAG "muted"

// ------------------------------------------------------------ settings -----
#define OPEN_TIME 0
#define OPEN_LAST 1
#define BACKLIGHT_AUTO 0
#define BACKLIGHT_MANUAL 1
#define HOURS_PER_DAY 24
#define MINUTES_PER_HOUR 60
#define SECONDS_PER_MINUTE 60
#define MONTHS ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
#define FULL_TURN 360
#define PERCENT 100

// ------------------------------------------------------------ watch state -----
#define STATE_DOWN 0
#define STATE_HELD 1
#define STATE_KEPT 2
// -1 on an option: follow the setting until F1 is pressed.
#define OPTION_SETTING -1
