#define COMPONENT draw
#define COMPONENT_BEAUTIFIED Draw
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_DRAW
    #define DEBUG_MODE_FULL
#endif
    #ifdef DEBUG_SETTINGS_DRAW
    #define DEBUG_SETTINGS DEBUG_SETTINGS_DRAW
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// ---- THE BFT BAR (TAC-BFT docs/DESIGN_BFT_UI.md section 14,
// docs/TODO_BFT_DRAW_BAR.md) -------------------------------------------------
// Only in the BFT view on a full-size device, docked right of the map and
// always open. The MARK card everywhere else is not touched.

// ---- items ------------------------------------------------------------------
// Every bar item is a record the server holds, drawn by FUNC(draw).
#define ITEM_ID             "D%1"
// FUNC(srvC2)'s answer when C2 refused the control (never a measure id): the
// save or move is refused whole (FUNC(srvItemSave), FUNC(srvItemMove)).
#define C2_REFUSED          "REFUSED"
#define ITEM_ID_LOCAL       "L%1"
#define KIND_MARKER         "marker"
#define KIND_LINE           "line"
#define KIND_FREE           "free"
#define KIND_RECT           "rect"
#define KIND_CIRCLE         "circle"
#define KIND_AXIS           "axis"
#define KIND_TASK           "task"
#define KINDS               [KIND_MARKER, KIND_LINE, KIND_FREE, KIND_RECT, KIND_CIRCLE, KIND_AXIS, KIND_TASK]
// The kinds that can carry a control (DESIGN_OS.md 7.2): a point on a marker.
#define KINDS_TAGGED        [KIND_MARKER, KIND_LINE, KIND_FREE, KIND_RECT, KIND_CIRCLE]
#define CONTROL_NONE        "NONE"
#define POINTS_MAX          400
// tacbft_c2's POINTS_MAX: a longer line is thinned before it goes to C2 (FUNC(srvC2)).
#define C2_POINTS_MAX       200
#define TEXT_MAX            40
#define AXIS_POINTS_MIN     2
#define AXIS_POINTS_MAX     6
#define LINE_POINTS_MIN     2

// ---- the DRAW row -------------------------------------------------------------
#define TOOL_MARKER         "MARKER"
#define TOOL_LINE           "LINE"
#define TOOL_SQUARE         "SQUARE"
#define TOOL_CIRCLE         "CIRCLE"
#define TOOL_FREE           "FREE"
#define TOOLS_DRAW          [TOOL_LINE, TOOL_SQUARE, TOOL_CIRCLE, TOOL_FREE, TOOL_MARKER]
// The kind a tool makes.
#define TOOL_KINDS          createHashMapFromArray [[TOOL_MARKER, KIND_MARKER], [TOOL_LINE, KIND_LINE], [TOOL_SQUARE, KIND_RECT], [TOOL_CIRCLE, KIND_CIRCLE], [TOOL_FREE, KIND_FREE]]
// FREE: a point is kept when the cursor has gone this far (m), and the line
// is simplified on release to this tolerance (m, Douglas-Peucker).
#define FREE_STEP           8
#define FREE_TOLERANCE      4

// ---- the tabs: what the mark is for (user, 2026-12-13) ------------------------
// An entry is a marker class, or one of these and an id: a unit type
// (UNIT_TYPES), whose class the side picked makes (FUNC(unitIcon)); an axis
// arrow (AXES); a task graphic (CfgTacbftTaskShapes).
#define PICK_UNIT           "@"
#define PICK_AXIS           "axis:"
#define PICK_TASK           "task:"
#define TAB_UNITS           "units"
#define TAB_POINTS          "points"
#define TAB_ATTACK          "attack"
#define TAB_DEFEND          "defend"
#define TAB_OBSTACLE        "obstacle"
#define TAB_PLACES          "places"
// The task tabs' ids are the graphics' own "tab" (CfgTaskShapes.hpp).
#define TABS_GRAPHIC        [TAB_ATTACK, TAB_DEFEND, TAB_OBSTACLE]
// [id, label, tooltip, entries]. A class the game does not have is left out. A
// marker of ours listed nowhere goes to POINTS, the flags to PLACES
// (FUNC(catalog)).
#define TABS_ICONS [ \
    [TAB_UNITS, "UNITS", "Ground units: the side picked sets the shape", ["@inf", "@motor_inf", "@mech_inf", "@armor", "@recon", "@art", "@mortar", "@antiair", "@hq", "@unknown"]], \
    ["air", "AIR", "Aircraft, landing zones and air points", ["@air", "@plane", "@uav", "tacbft_markers_lz", "tacbft_markers_pz", "iconcasilz", "iconcaselz", "iconcasflz", "iconcasdz", "iconXMARKacrew", "tacbft_markers_wp", "iconcasip", "iconcasbp", "iconcasap", "iconcascp", "iconcasop", "iconcascck", "iconcasep", "iconcaspup", "tacbft_markers_pop", "iconcasipsym", "iconcasbpsym", "iconcasapsym", "iconcascpsym", "iconcasepsym"]], \
    ["support", "SUPPORT", "Medical, supply, repair and pickup", ["@med", "@support", "@service", "@maint", "@ordnance", "mil_pickup", "tacbft_markers_axp", "tacbft_markers_farp"]], \
    [TAB_POINTS, "POINTS", "Control points, objectives, start and end, warnings, arrows", ["tacbft_markers_ckp", "tacbft_markers_rly", "tacbft_markers_sp", "tacbft_markers_rp", "tacbft_markers_pd", "tacbft_markers_pp", "tacbft_markers_lu", "tacbft_markers_contact", "tacbft_markers_coord", "tacbft_markers_dp", "tacbft_markers_trp", "mil_dot", "mil_objective", "mil_start", "mil_end", "mil_join", "mil_flag", "mil_marker", "mil_warning", "mil_unknown", "mil_destroy", "mil_ambush", "iconXMARKx", "mil_arrow", "mil_arrow2", "mil_circle", "mil_box", "mil_triangle", "iconassultd", "iconsupportd"]], \
    [TAB_ATTACK, "ATTACK", "Axis arrows and attack tasks", []], \
    [TAB_DEFEND, "DEFEND", "Defend tasks", []], \
    [TAB_OBSTACLE, "OBSTACLES", "Mines, wire and ditches", []], \
    ["water", "WATER", "Boats and dive points", ["@naval", "iconXMARKdive", "iconXMARKsurface", "iconXMARKland", "iconXMARKnrp", "iconXMARKnsp", "iconXMARKnnp"]], \
    [TAB_PLACES, "PLACES", "Civilians, buildings and flags", ["@installation", "c_unknown", "c_car", "c_ship", "c_air", "c_plane", "loc_Church", "loc_Chapel", "loc_Cross", "loc_Hospital", "loc_Fuelstation", "loc_Bunker", "loc_Fortress", "loc_ViewTower", "loc_Transmitter", "loc_Power", "loc_WaterTower", "loc_Stack", "loc_Quay", "loc_Lighthouse", "loc_BusStop", "loc_Tourism", "loc_Ruin"]] \
]
// PLACES' flags: at most this many, these first.
#define FLAG_PREFIX         "flag_"
#define FLAGS_LEAD          ["flag_NATO", "flag_CSAT", "flag_AAF", "flag_FIA", "flag_UN", "flag_USA", "flag_UK"]
#define FLAGS_MAX           30
#define TAB_FIRST           TAB_UNITS
// The unit types: [the NATO marker class after its side's prefix, name].
#define UNIT_TYPES [ \
    ["inf", "INFANTRY"], ["motor_inf", "MOTOR INFANTRY"], ["mech_inf", "MECH INFANTRY"], ["armor", "ARMOR"], \
    ["recon", "RECON"], ["art", "ARTILLERY"], ["mortar", "MORTAR"], ["antiair", "AIR DEFENSE"], ["hq", "HQ"], \
    ["unknown", "UNIT"], ["air", "HELICOPTER"], ["plane", "PLANE"], ["uav", "UAV"], ["med", "MEDICAL"], \
    ["support", "SUPPORT"], ["service", "SERVICE"], ["maint", "REPAIR"], ["ordnance", "AMMUNITION"], \
    ["naval", "BOAT"], ["installation", "INSTALLATION"] \
]
#define UNIT_DEFAULT        "inf"
// The sides: [colour id, name, NATO marker class prefix]. The prefix is the
// shape - a rectangle for a friend, a diamond for a hostile, a square for a
// neutral (user, 2026-12-13). A type the game has not for a side takes the
// neutral one, then the side's "unknown", then a dot.
#define SIDES               [["opfor", "HOSTILE", "o_"], ["blufor", "FRIEND", "b_"], ["indep", "NEUTRAL", "n_"], ["unknown", "UNKNOWN", "u_"]]
#define SIDE_PREFIX_SPARE   "n_"
#define UNIT_TYPE_FALLBACK  "unknown"
#define ICON_FALLBACK       "mil_dot"

// ---- AXIS ---------------------------------------------------------------------
// [id, name, colour id, dashed]. Width in metres from S M L.
#define AXES                [["main", "MAIN ATTACK", "blufor", false], ["support", "SUPPORTING ATTACK", "blufor", true], ["enemy", "ENEMY", "opfor", false], ["counter", "COUNTERATTACK", "opfor", true]]
// Halved and halved again (user, 2026-12-05: "the arrows your drawing are way
// too big"; they were 120 / 250 / 500).
#define AXIS_WIDTHS         createHashMapFromArray [["S", 30], ["M", 60], ["L", 120]]
#define AXIS_HEAD           0.5
#define AXIS_FILL           0.28
#define AXIS_STEPS          6

// ---- colours: the APP-6 standard identity colours first ------------------------
// [id, label, meaning, medium RGBA (lines, icons), light RGBA (fills)]. The
// light shades match Metis Marker's CfgMarkerColors; the medium shades are
// not confirmed by any source read (DESIGN_BFT_UI.md section 14).
#define STD_COLOURS [ \
    ["blufor", "FRIEND", "Friend", [0, 0.659, 0.863, 1], [0.502, 0.878, 1, 1]], \
    ["opfor", "HOSTILE", "Hostile", [1, 0.188, 0.192, 1], [1, 0.502, 0.502, 1]], \
    ["indep", "NEUTRAL", "Neutral", [0, 0.886, 0.431, 1], [0.667, 1, 0.667, 1]], \
    ["unknown", "UNKNOWN", "Unknown", [1, 1, 0, 1], [1, 1, 0.502, 1]] \
]
#define COLOUR_DEFAULT      "blufor"

// ---- size, width ----------------------------------------------------------------
#define SIZES               [["S", 0.7], ["M", 1], ["L", 1.5]]
#define SIZE_DEFAULT        "M"
// Line width in screen pixels.
#define LINE_WIDTHS         createHashMapFromArray [["S", 2], ["M", 4], ["L", 7]]
#define FILL_ALPHA          0.28
// A C2 corridor drawn with LINE: its width from S M L, metres.
#define CORRIDOR_WIDTHS     createHashMapFromArray [["S", 400], ["M", 1000], ["L", 2000]]
#define LINE_DASH_PX        10
#define LINE_GAP_PX         7

// ---- markers ---------------------------------------------------------------------
#define MARKER_PX           28
#define TEXT_PX             0.045
#define AMP_TEXT            0.035
// Metis Marker's info shape (DESIGN_BFT_UI.md section 14, read only):
// [[identity, dashed, hq], [icon, mod1, mod2], [echelon, reinforced, reduced],
//  designation, additional, higher, opCondition, [date, timeZone, short], direction]
#define ECHELONS            ["", "TEAM", "SQUAD", "SECTION", "PLATOON", "COMPANY", "BATTALION", "REGIMENT", "BRIGADE", "DIVISION", "CORPS", "ARMY", "ARMY GROUP"]
#define ECHELON_MARKS       ["", "Ø", "•", "••", "•••", "I", "II", "III", "X", "XX", "XXX", "XXXX", "XXXXX"]
#define STRENGTHS           ["", "+", "-", "±"]
#define CONDITIONS          ["", "FULLY CAPABLE", "DAMAGED", "DESTROYED"]
#define CONDITION_COLOURS   [[], [0, 0.8, 0, 1], [1, 1, 0, 1], [1, 0, 0, 1]]
// The bar's DESTROYED button: its index in CONDITIONS.
#define CONDITION_DESTROYED 3
// The bar's SIZE and DIRECTION, as cTab's marker menus: [echelon index, label];
// [label, degrees], -1 stationary, laid out three across like a compass.
#define UNIT_SIZES          [[0, "SINGULAR"], [1, "Ø FIRETEAM"], [2, "• SQUAD"], [3, "•• SECTION"], [4, "••• PLATOON"]]
#define MOVE_DIRECTIONS     [["NW", 315], ["N", 0], ["NE", 45], ["W", 270], ["STATIONARY", -1], ["E", 90], ["SW", 225], ["S", 180], ["SE", 135]]
#define MOVE_COLS           3
#define DESIGNATION_MAX     3
#define HIGHER_MAX          6
#define ADDITIONAL_MAX      20
#define TIME_ZONE           "Z"

// ---- channels ----------------------------------------------------------------------
// MY MAP is this player's alone, kept on his machine. The rest are the
// built-in ones, by the names in the mission's settings (CHANNEL_SETTINGS):
// [id, name, who is on it]. Rules:
// all, own_squad, own_platoon, squad:<NAME> (FUNC(ruleMatch)); no roles.
#define CHANNEL_MINE        "mine"
#define CHANNEL_MINE_NAME   "ME"
#define CHANNEL_LAYER       "ch:%1"
// A channel's note (FUNC(channelName); user, 2026-12-20: layout B).
#define CHANNEL_NOTE_MINE   "ONLY YOU SEE THEM"
#define CHANNEL_NOTE_SQUAD  "YOUR SQUAD"
#define CHANNEL_NOTE_PLATOON "YOUR PLATOON"
#define CHANNEL_NOTE_DRAWN  "FOR %1"
// The words a who[] rule is said with; any other says its argument.
#define CHANNEL_RULE_WORDS createHashMapFromArray [ \
    ["all", "EVERYONE"], ["own_squad", "THE SQUAD"], ["own_platoon", "THE PLATOON"] \
]
// The answer of tacbft_bft_fnc_layerShow for a layer that is off.
#define LAYER_HIDDEN        "no"
// The built-in layers: [id, name, who is on it] (FUNC(channels)).
#define CHANNELS_DEFAULT [ \
    ["squad", "SQUAD", ["own_squad"]], \
    ["platoon", "PLATOON", ["own_platoon"]], \
    ["c2", "COMMAND", ["all"]], \
    ["fires", "FIRES", ["all"]], \
    ["air", "AIR", ["all"]], \
    ["intel", "INTEL", ["all"]] \
]
// Each built-in layer's name setting (a server CBA setting, initSettings.inc.sqf):
// [layer id, setting]. An empty name drops the layer.
#define CHANNEL_SETTINGS [ \
    ["squad", QGVAR(layerSquad)], \
    ["platoon", QGVAR(layerPlatoon)], \
    ["c2", QGVAR(layerC2)], \
    ["fires", QGVAR(layerFires)], \
    ["air", QGVAR(layerAir)], \
    ["intel", QGVAR(layerIntel)] \
]
#define CHANNEL_DEFAULT     "squad"
// The layer drop-down (FUNC(layerPick)): the arrow, closed and open, its
// height of the row, and the note of a layer that is off.
#define LAYER_PICK_ARROW      "\A3\ui_f\data\GUI\RscCommon\RscCombo\arrow_combo_ca.paa"
#define LAYER_PICK_ARROW_OPEN "\A3\ui_f\data\GUI\RscCommon\RscCombo\arrow_combo_active_ca.paa"
#define LAYER_PICK_ARROW_K    0.5
#define LAYER_PICK_OFF        "LAYER OFF"
// The map's own layer drop-down (FUNC(layerDrop); user, 2026-12-24: "a drop
// down on screen to pick your layer"): its words and its ground's opacity.
#define LAYER_DROP_WORD       "LAYER: %1"
#define LAYER_DROP_ALPHA      0.85
// The measured words get this much more room: at the measured width the line
// wrapped under itself (user, 2026-12-24: "the drop down for map layer is not
// wide enough. It's wrapping the text").
#define LAYER_DROP_SLACK      1.3

// ---- storage -------------------------------------------------------------------------
// Per mission: the server's profile, and the player's own for MY MAP.
#define STORE_KEY           "tacbft_draw_%1"
#define STORE_KEY_MINE      "tacbft_drawmine_%1"
// The same in the database (tacbft_db), and what its read answers when found.
#define DB_KEY              "draw.%1"
#define DB_OK               "ok"
#define SAVE_EVERY          10
#define SERVER_OWNER        2

// ---- the bar's layout -----------------------------------------------------------------
#define BAR_ICON_K          0.7
#define BAR_TEXT_HINT       "NAME OR NUMBER"

// ---- input ---------------------------------------------------------------------------------
#define MOUSE_LEFT          0
#define MOUSE_RIGHT         1
#define KEY_DELETE          211
// Ctrl+Z / Ctrl+Y over the draw bar: UNDO / REDO (FUNC(undo)).
#define KEY_Z               44
#define KEY_Y               21
// UNDO (FUNC(undo), FUNC(srvUndo)): how many changes are kept a player, a
// list entry's word for a shared change and for MY MAP, and the refusals.
#define UNDO_MAX            20
#define UNDO_SERVER         "srv"
#define UNDO_MINE           "mine"
#define UNDO_NOTHING        "Nothing to undo."
#define UNDO_CHANGED        "Not undone: it was changed since."
// A press within this many pixels of an item is on it.
#define HIT_PX              10
#define NOTE_TITLE          "DRAW"
#define NOTE_WARN           [0.95, 0.4, 0.2, 1]
#define DEG_TURN            360
#define KEY_ENTER           28
#define KEY_NUMPAD_ENTER    156
// The task graphics (CfgTacbftTaskShapes): parts in unit space - a line
// graphic from (0, 0) at the first press to (1, 0) at the second, y to the
// left of that; an area graphic 0 to 1 corner to corner.
#define CFG_TASKS           "CfgTacbftTaskShapes"
#define TASK_LINE           "line"
#define TASK_AREA           "area"
#define ARC_STEP            15
// Map drawing: a white texture drawTriangle fills in the colour given (as
// tacbft_bft's MEASURE_FILL); a transparent icon carries a text.
#define FILL_TEX            "#(rgb,1,1,1)color(1,1,1,1)"
#define BLANK_ICON          "#(argb,8,8,3)color(0,0,0,0)"
#define MAP_FONT            "RobotoCondensedBold"
#define CIRCLE_STEPS        36
#define ARROW_PX            12
#define ARROW_DEG           25
#define DOT_ICON            "\a3\ui_f\data\map\markers\military\dot_ca.paa"
// The tablets' device class (tacbft_devices).
#define DEVICE_FULL         "full"
// With APP-6 colours off (setting app6), the side row takes the game's own.
#define STD_GAME            createHashMapFromArray [["blufor", "ColorWEST"], ["opfor", "ColorEAST"], ["indep", "ColorGUER"], ["unknown", "ColorUNKNOWN"]]

// ---- the bar's layout (docs/images/bft_draw_bar.svg and bft_bar_*.svg) ------------
// Every height is a share of the bar's width, as the mockup draws it: the bar
// 252 wide, an icon cell 32 high, a button row 18, a colour row 16, a swatch
// 14, a section label 14, 3 between cells, 6 between sections, 8 margin.
#define BAR_K_MARGIN        0.032
#define BAR_K_HEADER        0.087
#define BAR_K_LABEL         0.056
#define BAR_K_ICON_CELL     0.127
#define BAR_K_ROW           0.071
#define BAR_K_SIDE          0.063
#define BAR_K_SWATCH        0.056
#define BAR_K_FIELD         0.063
#define BAR_K_GAP           0.012
#define BAR_K_SECTION       0.024
// No row shorter than its words: a label line this many text lines, a button
// row this many (FUNC(bar)).
#define BAR_LABEL_MIN_K     1.05
#define BAR_ROW_MIN_K       1.2
// An icon cell never under this many text lines: fewer across, bigger icons
// (user, 2026-12-24: "the icons are too small to see").
#define BAR_ICON_MIN_K      2.4
// The card fills the map's height: rows stretch by up to this much (FUNC(bar))...
#define BAR_STRETCH_MAX     1.8
// ...and not for less than this (no redraw for a sliver).
#define BAR_STRETCH_MIN     1.02
// Too tall for the map: gaps and shares squeezed down to this, rows held at their words.
#define BAR_SQUEEZE_MAX     0.4
// The bar's height against that width, at most: what its marker tab takes with a
// row of icons, so all of it stands on the map.
#define BAR_K_HEIGHT        2.53
// An icon cell: the icon in its top share, the short name under it.
#define BAR_K_ICON_TOP      0.5
#define BAR_DRAW_COLS       5
#define BAR_TAB_COLS        3
// The icons of a tab, all on one page (user, 2026-12-13): as few across as fit
// the height left, between these; a cell's height is this over the count.
#define BAR_ICON_COLS_MIN   7
#define BAR_ICON_COLS_MAX   14
#define BAR_ICON_CELL_K     0.9
// The swatches after the side colours: one row of nine (the mockup's).
#define BAR_SWATCHES        ["ColorBlack", "ColorGrey", "ColorRed", "ColorBrown", "ColorOrange", "ColorYellow", "ColorKhaki", "ColorGreen", "ColorCIV"]
#define BAR_ICON(name)      QPATHTOF(data\icons\DOUBLES(name,ca).paa)
// The graphic tabs' icons by file stem, axis_<id> and task_<class>
// (tools/gen_bar_icons.py draws them from AXES and CfgTaskShapes).
#define BAR_GRAPHIC_ICON(stem) (QPATHTOF(data\icons) + "\" + (stem) + "_ca.paa")
#define BAR_DRAW_ICONS      createHashMapFromArray [[TOOL_LINE, BAR_ICON(line)], [TOOL_SQUARE, BAR_ICON(square)], [TOOL_CIRCLE, BAR_ICON(circle)], [TOOL_FREE, BAR_ICON(free)], [TOOL_MARKER, BAR_ICON(marker)]]
// ---- MAP TOOLS, its own pane (user, 2026-12-13: "move tools to its own app") --
// [label, tacbft_maptools tool id, icon, what to press while it runs].
#define BAR_TOOL_CENTRE     "centre"
#define BAR_TOOL_CLEAR      "clear"
#define BAR_TOOL_GOTO       "goto"
#define MAP_TOOLS [ \
    ["RULER", "ruler", BAR_ICON(ruler), "PRESS TWO POINTS"], \
    ["PROTRACTOR", "protractor", BAR_ICON(protractor), "PRESS THE CENTRE, THEN A BEARING"], \
    ["RANGE RINGS", "rings", BAR_ICON(rings), "PRESS THE CENTRE"], \
    ["ROUTE", "route", BAR_ICON(route), "PRESS EACH POINT IN TURN"], \
    ["ROAD ROUTE", "road", BAR_ICON(road), "PRESS EACH POINT: THE LEGS FOLLOW THE ROADS"], \
    ["LINE OF SIGHT", "los", BAR_ICON(los), "PRESS THE START, THEN THE TARGET"], \
    ["VIEWSHED", "viewshed", BAR_ICON(viewshed), "PRESS WHERE TO LOOK FROM"], \
    ["READ GRID", "grid", BAR_ICON(grid), "MOVE THE CURSOR TO READ A GRID"], \
    ["CENTRE ON ME", BAR_TOOL_CENTRE, BAR_ICON(centre), ""] \
]
#define MAP_TOOLS_HINT      "PICK A TOOL, THEN PRESS THE MAP"
#define BAR_GRID_HINT       "TYPE A GRID"
// FILL / STYLE for SQUARE and CIRCLE: the fill, percent.
#define FILLS               [0, 25, 50]
// Modifiers, drawn inside the frame: 1 above the icon, 2 below
// (ICONS_TO_MAKE.md section 6). Letters until the textures are made.
#define MODIFIERS_1         [["", "-"], ["ABN", "AIRBORNE"], ["AASLT", "AIR ASSAULT"], ["MTN", "MOUNTAIN"], ["AMPH", "AMPHIBIOUS"], ["LT", "LIGHT"], ["HVY", "HEAVY"]]
#define MODIFIERS_2         [["", "-"], ["WHL", "WHEELED"], ["TRK", "TRACKED"], ["TOW", "TOWED"], ["SNOW", "OVER-SNOW"]]
#define CONDITION_SHORT     ["OK", "FULL", "DMG", "DEST"]
#define DTG_MAX             16
#define ALT_DIGITS          6
#define PERCENT             100
#define MOD_OFFSET_K        0.6
#define MOD_TEXT            0.028

// The radial menu's word for a drawing it was opened on (FUNC(radialTarget)).
#define RADIAL_KIND_DRAW "draw"
// C2's radial items (step 17): a new marker at the point, loaded in the bar on
// POINTS, whose marks are the point controls; a line or shape loaded in the bar
// for its CONTROL.
#define RADIAL_ADD_MEASURE "ADD MEASURE HERE"
#define RADIAL_CONTROL "CONTROL"
// A marker's tasking items (user, 2026-12-24): the cards they open and the
// fields the marker fills - messaging's built-in call for fire and 9-line
// CASEVAC.
#define RADIAL_CFF "CALL FOR FIRE"
#define RADIAL_MEDEVAC "MEDEVAC"
#define RADIAL_TEMPLATE "TEMPLATE"
#define TEMPLATE_CFF "callforfire"
#define FIELD_CFF_GRID "Warno3A.A"
#define FIELD_CFF_DESC "Description.A"
#define TEMPLATE_MEDEVAC "casevac"
#define FIELD_MEDEVAC_GRID "Line1.A"
// POINT HERE (user, 2026-12-24): a pointer for your squad - how long it shows,
// the least gap between one man's pointers, seconds; the ring's pulse, s,
// its radius and the dot, px.
#define RADIAL_POINT "POINT HERE"
#define POINT_SHOW_S 10
#define POINT_GAP_S 2
#define POINT_PULSE_S 1
#define POINT_RING_PX 18
#define POINT_DOT_PX 14
// The mark ADD MEASURE HERE starts on.
#define RADIAL_MEASURE_ICON "tacbft_markers_ckp"
// How long a first press on DELETE EVERY MARK AND DRAWING waits for the second, s.
#define CLEAR_ARM_S 10

// ---- QUICK DROP (docs/new/PLAN_ATAK_STYLE.md step 6) ---------------------------
// A mark in one press: one of the player's eight (user, 2026-12-13: "need to be
// player defined in settings give them 8 choices"; settings mark1 to mark8),
// dropped at the next press on the map or at you, on a draw channel like any
// other mark (A6). A mark's value is "<side>:<unit type>", or "point:<marker
// class>" for one of these: [class, name, colour id].
#define QUICK_MARKS 8
#define QUICK_POINT "point"
#define QUICK_POINTS [ \
    ["mil_dot", "DOT", "blufor"], ["mil_objective", "OBJECTIVE", "blufor"], ["mil_start", "START", "blufor"], \
    ["mil_end", "END", "blufor"], ["mil_warning", "DANGER", "opfor"], ["mil_destroy", "DESTROY", "opfor"], \
    ["mil_unknown", "UNKNOWN POINT", "unknown"], ["mil_pickup", "PICKUP", "blufor"], \
    ["iconcasilz", "LANDING ZONE", "Default"], ["tacbft_markers_pz", "PICKUP ZONE", "Default"], ["tacbft_markers_rly", "RALLY POINT", "Default"], \
    ["tacbft_markers_ckp", "CHECKPOINT", "Default"], ["iconcasdz", "DROP ZONE", "Default"], \
    ["iconXMARKacrew", "DOWNED AIRCREW", "Default"], ["c_unknown", "CIVILIAN", "ColorCIV"], ["c_car", "CIVILIAN CAR", "ColorCIV"] \
]
// The eight out of the box.
#define QUICK_MARK_1 "opfor:inf"
#define QUICK_MARK_2 "opfor:motor_inf"
#define QUICK_MARK_3 "opfor:armor"
#define QUICK_MARK_4 "opfor:air"
#define QUICK_MARK_5 "blufor:inf"
#define QUICK_MARK_6 "unknown:unknown"
#define QUICK_MARK_7 "point:mil_objective"
#define QUICK_MARK_8 "point:mil_warning"
// The player's last mark, 1 to 8, and channel (profile).
#define QUICK_PROFILE "tacbft_draw_quickMark"
#define QUICK_DEFAULT [1, CHANNEL_DEFAULT]
// The tools' panes (DROP MARK, RANGE LINE, NAV, MAP TOOLS): rows and gaps in
// shares of the pane's width; a mark's button is this many rows high, two words
// deep; an icon takes this much of its button's height.
#define QUICK_COLS 2
#define QUICK_ON_LAYER "ON LAYER"
#define QUICK_ROW_K 0.09
#define QUICK_GAP_K 0.016
#define QUICK_MARK_ROWS 1.4
#define QUICK_ICON_K 0.72
#define QUICK_LABEL_K 0.75
#define QUICK_TEXT TEXT_BODY
#define QUICK_HINT "PICK A MARK, THEN PRESS THE MAP"
#define QUICK_ARMED "NOW PRESS THE MAP"
#define QUICK_SET "CHANGE THESE IN SETTINGS > MARKS"
// The drop from where you stand: its two fields (kept with the bar's state,
// FUNC(barEdit)) and the distances of one press, metres.
#define QUICK_FROM_ME "FROM ME - EMPTY IS AT MY FEET"
#define QUICK_KEY_DIR "quickDir"
#define QUICK_KEY_DISTANCE "quickDistance"
#define QUICK_LABEL_DIR "DIRECTION"
#define QUICK_HINT_DIR "TYPE DEGREES"
#define QUICK_LABEL_DISTANCE "DISTANCE"
#define QUICK_HINT_DISTANCE "TYPE METRES"
#define QUICK_DIR_DIGITS 3
#define QUICK_DISTANCE_DIGITS 5
#define QUICK_DISTANCES [50, 100, 150, 200, 250]
// The pick buttons' rows (FUNC(quickList)): at most this many a row, a word
// given this much more than measured.
#define QUICK_PICKS_ROW_MAX 4
#define QUICK_PICKS_SLACK 1.5
#define QUICK_DISTANCE_WORD "%1 M"
#define QUICK_DIRECTIONS [["N", 0], ["NE", 45], ["E", 90], ["SE", 135], ["S", 180], ["SW", 225], ["W", 270], ["NW", 315]]
// THE PANES ON A LIST HOST (HOST_LIST: the ATAK, a handheld's enlarged view;
// user, 2026-12-24: "They're unusable for the amount of screen space you
// have"): rows the list's height, not a share of the pane's width; one column.
#define PANE_ROW(W) ([QUICK_ROW_K * (W) * pixelH / pixelW, LIST_ROW_ONE] select HOST_LIST)
#define PANE_GAP_X(W) ([QUICK_GAP_K * (W), LIST_PAD_X] select HOST_LIST)
#define PANE_GAP_Y(W) ([QUICK_GAP_K * (W) * pixelH / pixelW, LIST_GAP_Y] select HOST_LIST)
#define PANE_COLS ([QUICK_COLS, 1] select HOST_LIST)
#define PANE_LABEL_H(ROW) ([QUICK_LABEL_K * (ROW), [TEXT_BODY] call EFUNC(tacpad,textH)] select HOST_LIST)
// THE PANES ON A LIST HOST'S SCREEN (the ATAK phones, the BMS handheld's big
// screen; user, 2026-12-24: "redesign the window to fit the new format of the
// screen ... not just cram them in", "what you've been doing is just taking
// shit away"): every row the tablet's pane has, laid out for the 16:7 screen
// - wide and short - in columns side by side, so the pane is not scrolled and
// the map stays beside it. A column of settings is this many text heights
// (tacbft_tacpad_fnc_fontH) across at least; with less room the columns
// stand one under the other and the pane scrolls. Columns are this many
// pads apart (LIST_PAD_X).
#define LIST_COLUMN_EM 16
#define LIST_COLUMN_GAP 2
// One text height across, in screen x.
#define LIST_EM (([] call EFUNC(tacpad,fontH)) * pixelW / pixelH)
// DROP MARK on a list host (FUNC(quickList)): the line for DROP HERE's point
// and for an armed mark; the label box (kept with the bar's state) and its
// head and hint (user, 2026-12-24: "on the bottom, there should be a window
// to type in - well, it's going to go right where you placed it"); DROP
// HERE's button. QUICK_DROPPED_EVENT: DROP HERE's mark is down
// (FUNC(quickHere)); the ATAK closes MARKS on it. DROP HERE's point is
// uiNamespace QGVAR(quickAt) (FUNC(radialItems)); the host is asked to open
// the pane by QGVAR(dropWanted).
#define QUICK_LIST_AT "AT %1: PICK, THEN DROP HERE"
#define QUICK_LIST_ARMED "PRESS THE MAP: %1"
#define QUICK_KEY_TEXT "quickText"
#define QUICK_HEAD_TEXT "LABEL"
#define QUICK_HINT_TEXT "TYPE A LABEL - OPTIONAL"
#define QUICK_LIST_DROP "DROP HERE"
#define QUICK_DROPPED_EVENT QGVAR(quickDropped)
// The draw card on a list host (FUNC(barList)): the icons this many across
// beside the tabs; the line when no icon is picked; the colour squares' size
// as a share of an icon's.
#define BAR_LIST_ICON_COLS 7
// The phone card's tabs this many across over the icons (FUNC(barList)); a
// word cell at least this many ems wide, its word given this much more than
// measured.
#define BAR_LIST_TAB_COLS 3
#define BAR_FLOW_MIN_EM 2.5
#define BAR_FLOW_SLACK 1.3
#define BAR_LIST_PICK "PICK AN ICON"
#define BAR_LIST_SWATCH_K 0.8
// MAP TOOLS on a list host (FUNC(toolsPanel)): the tools a column, the rest beside it.
#define TOOLS_LIST_GOTO "GO TO GRID"
#define TOOLS_LIST_CLEAR "CLEAR TOOL DRAWINGS"
// The radial menu's word for a point on the map (tacbft_tacpad RADIAL_KIND_POINT).
#define RADIAL_KIND_POINT "point"

// ---- RANGE AND BEARING (docs/new/PLAN_ATAK_STYLE.md step 7) --------------------
// The player's own lines, on his map only: each end a point or a unit, a
// unit's end following him live. The label at the middle: range, bearing in
// degrees and mils from the first end. At most this many lines; the oldest
// goes. A press on the map within this many pixels of a track ends on that
// track's unit.
#define RB_MAX 8
#define RB_WIDTH_PX 2
#define RB_TEXT_SIZE 0.045
#define RB_LABEL "%1 - %2%3 / %4"
#define RB_FONT "RobotoCondensedBold"
#define RB_MILS 6400
#define RB_DEGREES 360
#define RB_KM 1000
// The pane's steps, the one to do now lit (user, 2026-12-13: "better
// instructions").
#define RB_STEPS ["1  PRESS NEW LINE", "2  PRESS THE START: MAP OR UNIT", "3  PRESS THE END: MAP OR UNIT"]
#define RB_WHAT "SHOWS RANGE AND BEARING"
#define RB_ME "ME"
// The BFT's radial word for a track (tacbft_bft RADIAL_KIND_TRACK).
#define RADIAL_KIND_TRACK "track"

// ---- NAV TO (docs/new/PLAN_ATAK_STYLE.md step 8) ------------------------------
// A route of points and units (live), at most this many: the accent line through
// them, and on the own mark an arrow along the bearing to the first and the
// distance. The arrow is this many pixels long; the label stands this many
// pixels under the mark (NAV_LABEL_DIR, south). Within this many metres a point
// is reached - on foot, in a vehicle - looked at this often (s).
#define NAV_TITLE "NAV"
#define NAV_POINTS_MAX 20
#define NAV_FULL "A route has at most %1 points."
#define NAV_ARROW_PX 40
#define NAV_LABEL_PX 28
#define NAV_LABEL_DIR 180
#define NAV_POINT_PX 18
#define NAV_REACHED_M 10
#define NAV_REACHED_VEHICLE_M 50
#define NAV_TICK 0.5
#define NAV_LABEL "NAV %1"
// ETA to the next NAV point at your own ground speed (FUNC(navEta)): shown
// only above this speed in m/s (slower than a slow walk is standing).
#define NAV_ETA_MIN 0.5
#define NAV_ETA "ETA %1"
#define NAV_LABEL_ETA "NAV %1  %2"
// INTERCEPT on a moving NAV target (FUNC(intercept)): the target's least
// ground speed for one, your least speed it is worked out at (a jog), both
// m/s, the solver's zero, and the readout - range and bearing to the meeting
// point, then minutes:seconds.
#define INTERCEPT_TARGET_MIN 1
#define INTERCEPT_OWN_MIN 4
#define INTERCEPT_EPSILON 0.001
#define INTERCEPT_LABEL "INTERCEPT %1  %2"
#define INTERCEPT_NONE "NO INTERCEPT"
// The line's width in pixels, and what its two colours can be (the settings
// navActive and navRest): hex and name, Ghost orange first, the default.
#define NAV_WIDTH_PX 4
#define NAV_COLOURS [["DE5C30", "GHOST ORANGE"], ["FFFFFF", "WHITE"], ["FFE14D", "YELLOW"], ["7DE08A", "GREEN"], ["2FD8E6", "CYAN"], ["3D8BD8", "BLUE"], ["FF7AB6", "PINK"], ["E6352B", "RED"], ["0A0A0A", "BLACK"]]
// A press that moves this many pixels is a drag.
#define NAV_DRAG_PX 4
#define NAV_HINT_IDLE "PRESS ADD POINTS, THEN THE MAP"
#define NAV_HINT_ARM "PRESS EACH POINT: MAP OR UNIT"
#define NAV_HINT_SHAPE ["DRAG A POINT TO MOVE IT", "DRAG THE LINE TO BEND IT"]
#define NAV_TOTAL "TOTAL  %1"
