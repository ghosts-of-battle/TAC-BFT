#define COMPONENT c2
#define COMPONENT_BEAUTIFIED C2
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_C2
    #define DEBUG_MODE_FULL
#endif
    #ifdef DEBUG_SETTINGS_C2
    #define DEBUG_SETTINGS DEBUG_SETTINGS_C2
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

#define APP_ID              "c2"
// MAP FIRST's C2 layer (FUNC(paneLayer)): the shapes drawn as a line, not an
// outline, and the ones that are a point (tacbft_bft SHAPES_OPEN, SHAPES_SPOT).
#define PANE_SHAPES_OPEN ["line", "free", "arrow"]
#define PANE_SHAPES_SPOT ["point", "label"]
#define APP_W               0.62
#define APP_H               0.70
#define APP_REFRESH         2
// The world HUD (AiTR goggles): lines and areas within LINE_RANGE, an
// objective's outline to LINE_RANGE, points as a dot beyond POINT_DOT_RANGE.
#define LINE_RANGE          1000
#define POINT_DOT_RANGE     250
#define HUD_SIZE            0.028
#define HUD_FONT            "RobotoCondensedBold"
#define HUD_UP              1.5
#define DOT_ICON            "\a3\ui_f\data\map\markers\military\dot_ca.paa"
#define POINT_ICON          "\a3\ui_f\data\map\markers\military\flag_ca.paa"
// Personal warnings: within WARN_RANGE of an LOA when its type names no
// range. A prompted report stays sendable with the action key for
// REPORT_WINDOW seconds.
#define WARN_RANGE          50
#define REPORT_WINDOW       60
#define TICK_SECONDS        1
#define REPORT_NET          "C2.reports"
#define NOTE_TITLE          "C2"
#define NOTE_COLOUR         [0.8, 0.263, 0.192, 1]
#define NOTE_WARN           [0.95, 0.4, 0.2, 1]
#define COLOUR_INK          [0.95, 0.95, 0.93, 1]
#define REPORT_TEMPLATE     "freetext"
#define REPORT_FIELD        "Text.A"
// World drawing: lines this far above the ground; the far point's dot size.
#define LINE_LIFT           0.3
#define DOT_SIZE            0.5

// ---- THE MEASURE STORE (TAC-BFT docs/DESIGN_C2_APP.md, Data shapes) --------
// A measure's id is the server's serial; names are upper case and short.
#define MEASURE_ID          "M%1"
#define MEASURE_ID_PREFIX   "M"
#define NAME_MAX            40
#define POINTS_MAX          200
// Corridor width, circle radius, rectangle and ellipse half-axes, metres.
#define SIZE_MAX            50000
// Shapes. A point, a label, a circle, an ellipse and a rectangle hold one
// point (the centre); a line, an arrow and a corridor two or more; an area
// three or more. A plain drawing may also be a label.
#define SHAPE_LINE          "line"
#define SHAPE_ARROW         "arrow"
#define SHAPE_CORRIDOR      "corridor"
#define SHAPE_RECTANGLE     "rectangle"
#define SHAPE_CIRCLE        "circle"
#define SHAPE_ELLIPSE       "ellipse"
#define SHAPE_AREA          "area"
#define SHAPE_POINT         "point"
#define SHAPE_LABEL         "label"
#define SHAPES_PATH         [SHAPE_LINE, SHAPE_ARROW, SHAPE_CORRIDOR]
#define SHAPES_CENTRE       [SHAPE_POINT, SHAPE_LABEL, SHAPE_CIRCLE, SHAPE_ELLIPSE, SHAPE_RECTANGLE]
#define SHAPES_SIZED_NUMBER [SHAPE_CORRIDOR, SHAPE_CIRCLE]
#define SHAPES_SIZED_ARRAY  [SHAPE_RECTANGLE, SHAPE_ELLIPSE]
#define SHAPES_DRAWING      [SHAPE_LINE, SHAPE_ARROW, SHAPE_CORRIDOR, SHAPE_RECTANGLE, SHAPE_CIRCLE, SHAPE_ELLIPSE, SHAPE_AREA, SHAPE_POINT, SHAPE_LABEL]
// Decision 1 (2026-12-05): phones and side devices place only these.
#define SHAPES_SMALL        [SHAPE_POINT, SHAPE_LABEL]
#define DEVICE_CLASSES_SMALL ["landscape", "portrait"]
#define PATH_MIN            2
#define AREA_MIN            3
// The shapes a map TOOLS ROUTE can give (the C2 DRAW cells, the app), and
// the points each needs.
#define ROUTE_SHAPES        [[SHAPE_POINT, 1], [SHAPE_ARROW, PATH_MIN], [SHAPE_LINE, PATH_MIN], [SHAPE_AREA, AREA_MIN]]
#define RECT_SIZE_COUNT     3
#define ALT_COUNT           2
// Owners: a squad, a platoon, or the side (shared). A plain drawing's
// audience says which of them it is.
#define OWNER_SQUAD         "squad"
#define OWNER_PLATOON       "platoon"
#define OWNER_SHARED        "shared"
#define OWNER_KINDS         [OWNER_SQUAD, OWNER_PLATOON, OWNER_SHARED]
#define AUDIENCE_SIDE       "side"
#define AUDIENCES           [OWNER_SQUAD, OWNER_PLATOON, AUDIENCE_SIDE]
#define SOURCE_ORDER        "order"
#define SOURCE_GAME         "game"
// The type table's alt: none, optional, required.
#define ALT_REQUIRED        2
#define ALT_NONE            0
// Triggers of the type table (CfgTacbftMeasures, tacbft_bft).
#define TRIGGER_CROSS       "cross"
#define TRIGGER_CROSS_WARN  "cross_warn"
#define TRIGGER_NEAR_WARN   "near_warn"
#define TRIGGER_ENTER       "enter"
#define TRIGGER_NEAR        "near"
#define TRIGGER_NOFIRE      "nofire"
#define TRIGGER_AIR_LEAVE   "air_leave"
#define TRIGGER_AIR_ENTER   "air_enter"
#define TRIGGERS_LINE       [TRIGGER_CROSS, TRIGGER_CROSS_WARN, TRIGGER_NEAR_WARN]
// The bft layers C2 feeds (tacbft_bft_fnc_registerLayer).
#define LAYER_MEASURES      "measures"
#define LAYER_AIRSPACE      "airspace"
#define LAYER_IMPACT        "impact"
#define LAYER_THREAT        "threat"
#define LAYER_RUNWAYS       "runways"
#define LAYER_SUSTAIN       "sustain"
// The air layers: an air measure's checks and warnings (FUNC(measureCheck),
// FUNC(srvTick), FUNC(tick)).
#define LAYERS_AIR          [LAYER_AIRSPACE, LAYER_IMPACT, LAYER_THREAT, LAYER_RUNWAYS, LAYER_SUSTAIN]

// ---- THE BOARD (one per side) -----------------------------------------------
#define BOARD_COLUMNS       8
#define BOARD_ROWS          12
#define MARKER_KEY          "mk:"
// tacbft_draw's item kind and channel for a marker column (FUNC(markerGet)).
#define DRAW_KIND_MARKER    "marker"
#define DRAW_CHANNEL_MINE   "mine"
#define CELL_KEY            "%1|%2"
#define OVERRIDE_MAX        60
// Status values; the words shown for them live here alone.
#define STATUS_NA           "na"
#define STATUS_ENROUTE      "enroute"
#define STATUS_AT           "at"
#define STATUS_SET          "set"
#define STATUS_HOLDING      "holding"
#define STATUS_CROSSED      "crossed"
#define STATUS_COMPLETE     "complete"
#define STATUSES            [STATUS_NA, STATUS_ENROUTE, STATUS_AT, STATUS_SET, STATUS_HOLDING, STATUS_CROSSED, STATUS_COMPLETE]
#define STATUS_WORDS        [["na", "N/A"], ["enroute", "EN ROUTE"], ["at", "AT"], ["set", "SET"], ["holding", "HOLDING"], ["crossed", "CROSSED"], ["complete", "COMPLETE"]]
#define STATUS_SHORT        [["na", "N/A"], ["enroute", "EN RTE"], ["at", "AT"], ["set", "SET"], ["holding", "HOLD"], ["crossed", "CRSD"], ["complete", "DONE"]]
#define ORDER_KIND_MOVE     "move"
#define ORDER_KIND_HOLD     "hold"
#define REPLY_WILCO         "wilco"
#define REPLY_CANTCO        "cantco"
#define REPORT_MODE_AUTO    "auto"
#define REPORT_MODE_PROMPT  "prompt"
#define REPORT_MODE_OFF     "off"
// The setting GVAR(nearRange): metres from a point, marker or line that count as AT it.
#define NEAR_RANGE_MIN      5
#define NEAR_RANGE_MAX      200
#define NEAR_RANGE_DEFAULT  25
#define WORD_OVERRIDE       "OVERRIDE"
// ---- THE APP (TAC-BFT docs/DESIGN_C2_APP.md, Board UI) ----------------------
// Three tabs. The board needs a full-size device; a phone or side device gets
// the LIST and MAP AND DRAW only (test 7).
#define TAB_BOARD           "board"
#define TAB_DRAW            "draw"
#define TAB_LIST            "list"
#define APP_TABS            [[TAB_BOARD, "BOARD"], [TAB_DRAW, "MAP AND DRAW"], [TAB_LIST, "LIST"]]
// ON A LIST HOST (HOST_LIST, the ATAK's pane; user, 2026-12-24: "All apps on
// the ATAK need a redesign to fit"): the tabs' short words, the board as a
// list (FUNC(appBoardList)), the menus as full-width rows (FUNC(boardMenu)),
// the draw tab's tool keys this many to a row.
#define APP_TABS_LIST       [[TAB_BOARD, "BOARD"], [TAB_DRAW, "DRAW"], [TAB_LIST, "LIST"]]
#define LIST_KEYS_PER_ROW   2
#define WORD_BACK           "BACK"
#define WORD_COLUMNS        "COLUMNS - WHAT THE BOARD TRACKS"
#define WORD_LAST_REPORT    "LAST REPORT"
#define WORD_NO_BOARD       "NO BOARD YET"
#define WORD_NO_BOARD_WHY   "THE SERVER PUBLISHES IT AT MISSION START"
#define WORD_TRACKS         "%1 TRACKED"
#define WORD_OVERRIDE_FOR   "OVERRIDE FOR %1"
#define WORD_COLUMN_ROW     "%1  %2"
#define WORD_DRAW_TIP       "PICK A TOOL, DRAW, PICK ITS CONTROL, PLACE"
#define WORD_DRAW_CONTROL   "CONTROL"
#define WORD_DRAW_ROUTE     "ROUTE: %1 POINT%2"
#define WORD_DRAW_ROUTE_HOW "DRAW IT WITH MAP TOOLS > ROUTE"
#define WORD_DRAW_NAME      "NAME"
#define WORD_DRAW_SAVE      "SAVE"
#define WORD_DRAW_LEADERS   "LEADERS DRAW MEASURES."
#define WORD_DRAW_LEADERS_WHERE "THEY SHOW ON YOUR MAP AND IN THE LIST."
#define WORD_LIST_COUNT     "%1 MEASURE%2 ON THE MAP"
#define WORD_LIST_SHOW      "SHOW  %1"
#define WORD_LIST_BY        "%1  %2 M"
#define WORD_DELETE         "DELETE"
// The DELETE key's width on a list row, a share of the row.
#define LIST_DELETE_K       0.3

// The C2 filters (DESIGN_OS.md O45), in the owner's order, and the default;
// the player's pick is kept in the profile (FUNC(filterMatch)).
#define FILTER_PLATOON      "ground_platoon"
#define FILTER_SQUAD        "ground_squad"
#define FILTER_GROUND       "ground"
#define FILTER_AIR          "air"
#define FILTER_EVERYONE     "everyone"
#define FILTERS             [[FILTER_PLATOON, "GROUND PLATOON"], [FILTER_SQUAD, "GROUND SQUAD"], [FILTER_GROUND, "ALL GROUND"], [FILTER_AIR, "AIR"], [FILTER_EVERYONE, "EVERYONE"]]
#define FILTER_NOW          (profileNamespace getVariable [QGVAR(filter), FILTER_EVERYONE])
#define FILTER_ROW_K        0.9

// The small devices' C2 view (FUNC(pageView)): header and count lines, sizes
// as the walking pages' (tacbft_devices PAGE_*_K), and its words.
#define VIEW_CHROME_LINES   3
#define VIEW_BEARING_DIGITS 3
#define VIEW_TITLE          "C2"
#define VIEW_RANGE          "%1 M  %2"
#define VIEW_NONE           "NO MEASURES"
#define VIEW_COUNT          "%1 MEASURES"
#define BOARD_DEVICE_CLASS  "full"
// The grid: the name column's share of the width, the 8 columns share the
// rest; a header two rows high (a name and its grid, a line each) and a foot row
// besides the 12 squads.
#define BOARD_NAME_W        0.16
#define BOARD_HEAD_ROWS     2
#define BOARD_FOOT_ROWS     1
// The share of a column its title may fill on one line.
#define BOARD_TITLE_K       0.9
// How long after a press the board is watched for the server's answer, seconds
// (FUNC(boardWait)).
#define BOARD_WAIT          5
// The TIC chip: its share of the name cell.
#define BOARD_TIC_W         0.24
#define WORD_EMPTY          "empty"
#define WORD_ADD            "ADD"
// A column's list with no measure and no marker to put on it.
#define WORD_NO_TRACK       "DRAW A MARK OR LINE FIRST"
// The figures, for a short word with its number in a name (FUNC(measureLabel)).
#define CHAR_0              48
#define CHAR_9              57
#define WORD_TIC            "TIC"
// A status set by hand carries this mark.
#define MANUAL_MARK         " •"
#define STATUSES_DONE       [STATUS_AT, STATUS_SET, STATUS_CROSSED, STATUS_COMPLETE]
#define COLOUR_AMBER        [0.95, 0.68, 0.2, 1]
#define COLOUR_TIC          [0.8, 0.263, 0.192, 1]
// Distance in a cell: metres under KM_FROM, else km to one decimal.
#define KM_FROM             1000
// The menus: their width as a share of the area; items per column.
#define MENU_W              0.24
#define MENU_ROWS           12
#define MENU_COLUMNS_MAX    3
// Menu kinds (GVAR(menu)).
#define MENU_COLUMN         "column"
#define MENU_CELL           "cell"
#define MENU_SQUAD          "squad"
#define MENU_ORDER          "order"
#define MENU_TRACK          "track"
// A squad's own pick for a column (FUNC(srvBoardTrack); user, 2026-12-20).
#define WORD_OWN_MARKER     "OWN MARKER"
#define WORD_OWN_TITLE      "%1 - OWN FOR %2"
#define WORD_SAME_AS_COLUMN "SAME AS THE COLUMN"
#define SQUAD_BOX           "G:%1"

// ---- ORDERS THROUGH MESSAGING -----------------------------------------------
// MOVE TO and HOLD AT: builtin cards (tacbft_messaging_fnc_registerTemplate).
#define ORDER_MOVE          "c2moveto"
#define ORDER_HOLD          "c2holdat"
#define ORDER_STATE         "ISSUED"
#define ORDER_REPLIES       ["roger", "wilco", "inprogress", "cantco", "freetext", "close"]
#define ORDER_SQUAD_KEY     "Squad.A"
#define ORDER_MEASURE_KEY   "Measure.A"
#define TIC_BROADCAST       "tic"

// ---- THE SERVER ---------------------------------------------------------------
#define SERVER_TICK         1
#define SERVER_OWNER        2
// The mission's C2 in the database (tacbft_db, 2026-12-15): its key, how often
// a change is written (s), and what a read answers when it found the key.
#define STATE_DB_KEY        "c2.%1"
#define STATE_MISSION_KEY   (format ["%1.%2", missionName, worldName])
#define STATE_EVERY         10
#define DB_OK               "ok"
// How long the order load waits for TAC//PAC before going on without it.
#define ORDER_WAIT          600
#define ACE_UNCONSCIOUS     "ACE_isUnconscious"
#define LIFE_DOWN           "INCAPACITATED"

// THE VIEW (user, 2026-12-24: "in the C2 app, I want a view selector ...
// platoon view, squad view"; "in squad view, you only see your squad. You don't
// see everyone else"). Kept in the profile; another addon may force one
// (GVAR(viewForced), the ATAK: squad only). Platoon needs a platoon source
// (tacbft_players_fnc_platoonOf); without one it is the whole side's board.
#define VIEW_PLATOON "platoon"
#define VIEW_SQUAD "squad"
#define VIEWS [[VIEW_PLATOON, "PLATOON"], [VIEW_SQUAD, "SQUAD"]]
// The view key: unbound, the player sets it (keys are player-set).
#define VIEW_KEY_NONE -1
