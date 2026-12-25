#define COMPONENT bft
#define COMPONENT_BEAUTIFIED BFT
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_BFT
    #define DEBUG_MODE_FULL
#endif
    #ifdef DEBUG_SETTINGS_BFT
    #define DEBUG_SETTINGS DEBUG_SETTINGS_BFT
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"
// The tablet's sizes, fonts and host (the icon menus).
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// THE MEMBER ICON (docs/DESIGN_BFT_MEMBERS.md): three textures in data/, one
// size for all of them - the ring is the outer edge of the same 128 px canvas.
#define MEMBER_SIZE 24
#define MEMBER_BODY QPATHTOF(data\member_body_ca.paa)
#define MEMBER_OUTLINE QPATHTOF(data\member_outline_ca.paa)
#define MEMBER_RING QPATHTOF(data\member_ring_ca.paa)
#define MEMBER_BLANK "#(argb,8,8,3)color(0,0,0,0)"
#define MEMBER_OUTLINE_RGBA [0.13, 0.12, 0.11, 1]
#define MEMBER_DOWN_ALPHA 0.5
// What a squad mate's label says (tacbft_bft_memberLabel):
// his number and name, or his number only. No link to him greys it.
#define MEMBER_LABEL_FULL 0
#define MEMBER_LABEL_NUMBER 1
#define MEMBER_LABEL_CHOICES [MEMBER_LABEL_FULL, MEMBER_LABEL_NUMBER]
#define MEMBER_LABEL_NAMES ["NUMBER AND NAME", "NUMBER ONLY"]
#define MEMBER_NOLINK_RGBA [0.55, 0.55, 0.55, 1]
// THE WALKING VIEW'S MARKS (docs/DESIGN_PHONE_WALKING.md, "Map"), drawn only on
// a map control that asks for them (FUNC(drawMembers)); the textures are
// tools/gen_member_art.py's. YOUR OWN ICON there is a plain disc this much
// larger than a member's, on a dark disc that much larger again for its edge
// (the outline's circle over the body's), with a dark arrow in it that turns
// with you - in place of the number.
#define MEMBER_DISC QPATHTOF(data\member_disc_ca.paa)
#define MEMBER_SELF_SCALE 1.25
#define MEMBER_SELF_EDGE 1.12
// The ACE3 / vanilla fire team colours (FUNC(drawMembers)).
#define TEAM_RGBA [["MAIN", [1, 1, 1, 1]], ["RED", [0.90, 0.22, 0.21, 1]], ["GREEN", [0.26, 0.63, 0.28, 1]], ["BLUE", [0.12, 0.53, 0.90, 1]], ["YELLOW", [0.99, 0.85, 0.21, 1]]]
// YOUR FACING CONE: its length in px, half its angle, the
// inner brighter part's share of the length, and its alpha a layer.
#define SELF_CONE_PX 70
#define SELF_CONE_HALF 30
#define SELF_CONE_INNER 0.55
#define SELF_CONE_ALPHA 0.18
// THE NUMBER KEY (FUNC(drawMemberKey)): a structured text panel this many px
// in from the map's lower left corner, this much air at its sides, its words
// given this much more than measured, its back.
#define MEMBER_KEY_CLASS "RscStructuredText"
#define MEMBER_KEY_INSET_PX 8
#define MEMBER_KEY_PAD_PX 6
#define MEMBER_KEY_SLACK 1.2
#define MEMBER_KEY_MAX_LINES 16
// At most this share of the map's height (ATAK: the people in the squad are
// taking up the entire screen); the names past it fold into "+N".
#define MEMBER_KEY_MAX_SHARE 0.35
#define MEMBER_KEY_MORE "+%1"
#define MEMBER_KEY_RGBA [0.059, 0.082, 0.071, 0.8]
// No link to him: the outline dashed, the circle left hollow, the number dark.
#define MEMBER_DASHED QPATHTOF(data\member_dashed_ca.paa)
// Wounded: a red + off the circle's lower right, as far out as the buddy's
// star is off its upper left (a share of the icon's size), in the alert red.
#define WOUNDED_TEXT "+"
#define WOUNDED_OFFSET 0.55
#define WOUNDED_RGBA [1, 0.337, 0.235, 1]
// THE BUDDY: a star
// over the upper left of your buddy's circle (docs/DESIGN_PHONE_WALKING.md,
// "Map"), as a share of MEMBER_SIZE - offset and size - in the BUDDY colour.
#define BUDDY_STAR QPATHTOF(data\member_buddy_ca.paa)
#define BUDDY_OFFSET 0.55
#define BUDDY_SIZE 0.6
#define BUDDY_RGBA [0.99, 0.85, 0.21, 1]
// Who is talking, as FUNC(memberTick) records it: nothing, direct voice, a radio net.
#define VOICE_NONE 0
#define VOICE_DIRECT 1
#define VOICE_RADIO 2
// tacbft_voice's net kind for direct speech, and the engine's Direct VON channel.
#define VOICE_KIND_DIRECT "direct"
#define VON_CHANNEL_DIRECT 5
// Talking rings (red is only for bad): radio green, direct pale green.
#define RING_RADIO [0.298, 0.702, 0.420, 1]
#define RING_DIRECT [0.659, 0.878, 0.710, 1]


// ------------------------------------------------------------ tracks -----
// The track table (docs/DESIGN_BFT_FUNCTIONS.md sections 2-5, PORT.md P7): one
// track per device carrier or crewed vehicle, sampled on a tick, aged into
// live / stale / dropped. A record is an array; these are its fields.
#define TRACK_ID 0
#define TRACK_KIND 1
#define TRACK_CALLSIGN 2
#define TRACK_POS 3
#define TRACK_DIR 4
#define TRACK_LAST 5
#define TRACK_GPS 6
#define TRACK_TYPE 7
#define TRACK_OBJECT 8
#define TRACK_NEXT 9
#define TRACK_SOURCE 10

#define KIND_SQUAD "squad"
#define KIND_FRIENDLY "friendly"
#define KIND_FRIENDLY_AIR "friendlyAir"
#define KIND_HOSTILE "hostile"
#define KIND_NEUTRAL "neutral"
#define KIND_UNKNOWN "unknown"
// Kinds drawn where the man or vehicle is now while the link is live
// (FUNC(drawTracks)): your side's, not reported contacts.
#define KINDS_LIVE [KIND_SQUAD, KIND_FRIENDLY, KIND_FRIENDLY_AIR]
#define KINDS_REPORTED [KIND_HOSTILE, KIND_NEUTRAL, KIND_UNKNOWN]

#define SOURCE_SAMPLER "sampler"
#define SOURCE_PERSON "person"

#define STATE_LIVE "live"
#define STATE_STALE "stale"
#define STATE_DROPPED "dropped"

// The tick that drives sampling and ageing. Squad and other tracks keep their
// own intervals (settings); this is how often the table is looked at.
#define TRACK_TICK 1

// Link state (section 5): a device or none. White for this long after a
// device is equipped.
#define LINK_WHITE "white"
#define LINK_GREEN "green"
#define LINK_RED "red"
#define LINK_WHITE_S 10
#define LINK_COLOURS createHashMapFromArray [["white", [1, 1, 1, 1]], ["green", [0.30, 0.80, 0.35, 1]], ["red", [0.90, 0.20, 0.20, 1]]]

// What makes a man a device carrier: the devices addon's handheld, flight
// handheld and flight panels, the three ATAK items (NO LINK on the ATAK) and the Android.
// The NGBM tablet too (NO LINK with only the tablet carried).
#define DEVICE_ITEMS [QEGVAR(devices,tablet), QEGVAR(devices,phone), QEGVAR(devices,flightPhone), QEGVAR(devices,flightSide), QEGVAR(devices,flightDualLeft), QEGVAR(devices,flightDualRight), QEGVAR(atak,s20), QEGVAR(atak,jugg), "ItemAndroid", "ItemAndroidMisc"]
// A vehicle with nobody in it reports nothing; these never report at all.
#define TRACK_VEHICLE_EXCLUDED ["StaticWeapon", "ParachuteBase"]

// Drawing (section 6, 7, 10).
#define TRACK_SIZE 24
#define TRACK_TEXT_SIZE 0.035
#define TRACK_LABEL_MAX_SCALE 0.12
#define TRACK_SLASH_RGBA [0.05, 0.05, 0.05, 1]
#define TRACK_SLASH_PX 0.5
#define NOLINK_TEXT_SIZE 0.05
#define NOLINK_TOP 0.08
// EVERY BFT MAP LABEL (FUNC(drawLabel)):
// one font, drawIcon's outline shadow, the strip behind it - its padding each
// side and its height against the text size, its colour (the screen token,
// faint), its fill.
#define LABEL_FONT "RobotoCondensedBold"
#define LABEL_OUTLINE 2
// The text size with no tablet shell loaded (tacpad off): the old track size.
#define LABEL_SIZE_ALONE 0.035
// The smallest a map label is drawn, whatever the tablet's fill (FUNC(drawLabel)).
#define LABEL_SIZE_MIN 0.035
#define LABEL_PAD_K 0.25
#define LABEL_CHAR_K 0.48
#define LABEL_STRIP_K 1.1
#define LABEL_BACK_RGBA [0.059, 0.082, 0.071, 0.55]
#define LABEL_FILL "#(rgb,8,8,3)color(1,1,1,1)"
#define TRACK_FONT "RobotoCondensed"
#define TRACK_BLANK "#(argb,8,8,3)color(0,0,0,0)"
#define LABEL_CALLSIGN 0
#define LABEL_CALLSIGN_AGE 1
#define LABEL_OFF 2
#define PERCENT 100
#define SECONDS_PER_MINUTE 60
#define SECONDS_PER_HOUR 3600
// Affiliation prefixes of the vanilla NATO map markers (CfgMarkers b_ / o_ / n_).
#define AFFIL_FRIENDLY "b"
#define AFFIL_HOSTILE "o"
#define AFFIL_NEUTRAL "n"
#define AFFIL_UNKNOWN "u"
#define TYPE_FALLBACK "unknown"

// Target numbers (DESIGN_BFT_UI.md section 9): squad abbreviation, dash, 1-9.
#define TN_DIGITS 9
#define TN_ABBREV_LEN 3
#define TN_ABBREV_FALLBACK "TGT"
// Upper-case A and Z as toArray gives them
#define CHAR_A 65
#define CHAR_Z 90
#define CHAR_0 48
#define CHAR_9 57
// A squad's name on a map label (FUNC(squadShort)): characters in all, and how
// many of them may be its figures.
#define SQUAD_SHORT_LEN 4
#define SQUAD_SHORT_FIGURES 2
// The draw bar's tool a point control goes on (CfgTacbftMeasures draw[]).
#define MEASURE_DRAW_MARKER "MARKER"
#define TN_FADE_S 60
#define TN_OFFSET 0.7

// ------------------------------------------------------- draw list entry -----
// FUNC(drawPrepare) builds one per drawn track; the menus hit-test them.
#define DRAW_POS 0
#define DRAW_ID 7
#define DRAW_KIND 8
#define DRAW_OBJECT 9

// The device classes (tacbft_devices DEVICE_CLASS_*).
#define CLASS_FULL "full"
#define CLASS_LANDSCAPE "landscape"
#define CLASS_PORTRAIT "portrait"

// ------------------------------------------------------------- filters -----
// DESIGN_BFT_UI.md section 11. Kept in the profile.
#define PROFILE_FILTERS QGVAR(filters)
#define FILTER_FRIENDLY "friendly"
#define FILTER_ENEMY "enemy"
#define FILTER_MAX_AGE "maxAge"
#define FILTER_GROUPS "groups"
#define FILTER_RANGE "range"
// Every man, or one icon per group.
#define GROUPS_EACH 0
#define GROUPS_ROLLED 1
// Tracks at any range, or only inside the Nearby radius.
#define RANGE_ALL 0
#define RANGE_NEARBY 1
#define FRIENDLY_ALL 0
#define FRIENDLY_SQUAD 1
#define FRIENDLY_NONE 2
#define ENEMY_ALL 0
#define ENEMY_NONE 1
// Minutes; 0 = any age.
#define MAX_AGES [0, 5, 15, 30, 60]
// SETTINGS > BFT (FUNC(settingsRows)): the Track labels setting's choices, and
// the Stale fade setting's range and step, percent.
#define LABEL_CHOICES [LABEL_CALLSIGN, LABEL_CALLSIGN_AGE, LABEL_OFF]
#define LABEL_NAMES ["CALL SIGN", "CALL SIGN AND AGE", "OFF"]
#define STALE_FADE_MIN 10
#define STALE_FADE_MAX 90
#define STALE_FADE_STEP 10
#define STALE_FADE_DEFAULT 40
// Always on the page (DESIGN_BFT_UI.md section 11).
#define FRATRICIDE_WARNING "HIDING FRIENDLIES RAISES THE RISK OF FRATRICIDE"

// --------------------------------------------- the sliders and the mission's -----
// initSettings.inc.sqf: the decimals a CBA slider shows (SLIDER_WHOLE: none).
// The server settings' (initSettings.inc.sqf) lowest, highest and default.
#define SLIDER_WHOLE 0
// Tracks: seconds between updates, own squad and everyone else.
#define TICK_SQUAD_MIN 1
#define TICK_SQUAD_MAX 30
#define TICK_SQUAD_DEFAULT 2
#define TICK_OTHER_MIN 1
#define TICK_OTHER_MAX 60
#define TICK_OTHER_DEFAULT 5
// Tracks: seconds before a mark is old, minutes before it leaves (0: never).
#define STALE_AFTER_MIN 10
#define STALE_AFTER_MAX 600
#define STALE_AFTER_DEFAULT 60
#define DROP_AFTER_MIN 0
#define DROP_AFTER_MAX 60
#define DROP_AFTER_DEFAULT 10
// Tracks: minutes a target number lasts.
#define TARGET_NUMBER_LIFE_MIN 1
#define TARGET_NUMBER_LIFE_MAX 30
#define TARGET_NUMBER_LIFE_DEFAULT 5
// Tracks: the most marks drawn.
#define TRACKS_DRAWN_MIN 10
#define TRACKS_DRAWN_MAX 500
#define TRACKS_DRAWN_DEFAULT 150
// Tracks: metres, the NEAR choice of HOW FAR.
#define NEARBY_RADIUS_MIN 250
#define NEARBY_RADIUS_MAX 10000
#define NEARBY_RADIUS_DEFAULT 2000
// Group markers: seconds between updates; the lag's positions and weight.
#define GROUP_UPDATE_MIN 1
#define GROUP_UPDATE_MAX 60
#define GROUP_UPDATE_DEFAULT 5
#define TRAIL_COUNT_MIN 1
#define TRAIL_COUNT_MAX 25
#define TRAIL_COUNT_DEFAULT 5
#define TRAIL_WEIGHT_MIN 0
#define TRAIL_WEIGHT_MAX 1
#define TRAIL_WEIGHT_DEFAULT 0.75
// Group marks (FUNC(groupTick), FUNC(groupMarks), FUNC(groupSpot)): how often the
// slot is looked at, seconds; the icon of a group nobody gave one; how far from his leader a man still counts, metres;
// the trackingMode, trailingMode and markerShape settings' values.
#define GROUP_TICK 0.5
#define GROUP_ICON_DEFAULT "inf"
#define GROUP_SPREAD_M 500
#define TRACKING_MIDDLE "weightedAverage"
#define LAG_NONE "none"
#define LAG_DELAYED "delayed"
#define SHAPE_BY_SIDE "a"
// The leader's menu (FUNC(leaderMenu), FUNC(leaderChoices)): its letter
// tiles (tools/gen_menu_icons.py) and its three lists.
#define MENU_LETTER QPATHTOF(data\menu\%1_ca.paa)
#define MENU_LETTERS "abcdefghijklmnopqrstuvwxyz"
#define CHOICE_NAME "name"
#define CHOICE_ICON "icon"
#define CHOICE_COLOUR "colour"
// Helipads: metres, helipads this close are one mark (0: never).
#define HELIPAD_CLUSTER_MIN 0
#define HELIPAD_CLUSTER_MAX 500
#define HELIPAD_CLUSTER_DEFAULT 100

// --------------------------------------------------------- icon menus -----
// DESIGN_BFT_UI.md section 8.
#define MENU_HIT_PX 16
#define MENU_ROW_PX 26
#define MENU_W_PX 150
#define MENU_PAD_PX 6
#define MENU_TEXT TEXT_BODY
#define MENU_HEAD_TEXT TEXT_LABEL
#define MENU_DETAILS_W 1.5
#define HALF 0.5
#define ACT_MESSAGE "message"
#define ACT_TUNE "tune"
#define ACT_WAYPOINT "waypoint"
#define ACT_PATH "path"
#define ACT_RANGE "range"
#define ACT_LOCK "lock"
#define ACT_DETAILS "details"
#define ACT_MARKER "marker"
#define ACT_NUMBER "number"
#define ACT_CFF "cff"
#define ACT_CAS "cas"
#define ACT_CLEAR "clear"
#define ACTS_FRIENDLY [ACT_MESSAGE, ACT_TUNE, ACT_WAYPOINT, ACT_PATH, ACT_RANGE, ACT_LOCK, ACT_DETAILS]
#define ACTS_ENEMY [ACT_MARKER, ACT_NUMBER, ACT_CFF, ACT_CAS, ACT_RANGE, ACT_CLEAR, ACT_DETAILS]
#define ACT_LABELS createHashMapFromArray [["message", "MESSAGE"], ["tune", "TUNE RADIO"], ["waypoint", "SET WAYPOINT"], ["path", "SET PATH"], ["range", "RANGE LINE"], ["lock", "LOCK"], ["details", "DETAILS"], ["marker", "MARKER"], ["number", "TARGET NUMBER"], ["cff", "CALL FOR FIRE"], ["cas", "CAS"], ["clear", "CLEAR"]]
// The enemy marker types the MARKER action cycles (TRACK_TYPE).
#define MARKER_TYPES ["inf", "motor_inf", "mech_inf", "armor", "recon", "art", "air", "unknown"]
#define LINE_TEXT 0.04
// tacbft_support's cards (fnc_builtinFires, fnc_builtinCards): the grid line
// and the description line each opens with.
#define TEMPLATE_CFF "callforfire"
#define TEMPLATE_CAS "cas"
#define FIELD_CFF_GRID "Warno3A.A"
#define FIELD_CFF_DESC "Description.A"
#define FIELD_CAS_GRID "Line6.A"
#define FIELD_CAS_DESC "Line5.A"
#define NET_SYSTEM_VOICE "voice"
#define MARKER_WAYPOINT "mil_flag"

// ------------------------------------------------------------ the tile -----
// DESIGN_BFT_UI.md section 5.
#define APP_ID "bft"
// The LAYERS pane (FUNC(layersPanel)): row height, gaps, ON cell
// width as fractions of the drawer's width; the ON cell's inset of a row.
#define LAYERS_ROW_K 0.1
#define LAYERS_GAP_K 0.03
#define LAYERS_ON_K 0.2
#define LAYERS_CELL_INSET 0.15
// A layer stands in under its heading.
#define LAYERS_INDENT_K 0.06
#define LAYERS_TEXT TEXT_BODY
// The pane on a list host (FUNC(layersList)): a heading's rows on, of all.
#define LAYERS_LIST_COUNT "%1/%2"
#define TILE_STATES createHashMapFromArray [["white", "rest"], ["green", "ok"], ["red", "alert"]]

// ------------------------------------------------------- record, extended -----
// Fields after TRACK_SOURCE. Older records are shorter: read these with param.
#define TRACK_SUSPECTED 11
#define TRACK_COUNT 12
#define TRACK_EXPIRES 13
#define TRACK_ECHELON 14
#define TRACK_NOTE 15
#define TRACK_ALT 16
#define TRACK_EXTRA 17

#define KIND_RUNWAY "runway"
#define KIND_HELIPAD "helipad"
#define KINDS_TERRAIN [KIND_RUNWAY, KIND_HELIPAD]
#define KINDS_FRIENDLY [KIND_SQUAD, KIND_FRIENDLY, KIND_FRIENDLY_AIR]
#define SOURCE_TERRAIN "terrain"
#define SOURCE_REGISTERED "registered"

// -------------------------------------------------------------- layers -----
// What the map shows, on or off per device class (FUNC(setLayer)), kept in the
// profile. There are no views (layers replace them).
#define PROFILE_LAYERS QGVAR(layersByDevice)
// The vehicle tablet keeps its own layers.
#define CLASS_VEHICLE "vehicle"
#define DEVICE_VEHICLE "vehicle"
#define CLASSES_SMALL [CLASS_LANDSCAPE, CLASS_PORTRAIT]

#define LAYER_SQUAD "squad"
#define LAYER_FRIENDLY "friendly"
#define LAYER_ENEMY "enemy"
#define LAYER_NEUTRAL "neutral"
#define LAYER_UNKNOWN "unknown"
#define LAYER_NUMBERS "numbers"
#define LAYER_MEASURES "measures"
#define LAYER_AIRSPACE "airspace"
#define LAYER_THREAT "threat"
#define LAYER_IMPACT "impact"
#define LAYER_SENSOR "sensor"
#define LAYER_RUNWAYS "runways"
#define LAYER_HELIPADS "helipads"
#define LAYER_SUSTAIN "sustain"
#define LAYER_HEIGHT "height"
// The rows the LAYERS pane lists, by heading (FUNC(layerGroups)): [the layers a
// row turns on and off together, its name, a dim note]. User, 2026-12-13: merged
// to ten, clear names; 2026-12-20: layout B, units one row per side (aircraft
// and boats go with their side), the squad row named after the player's group.
#define LAYER_GROUPS [\
    ["UNITS", [\
        [[LAYER_SQUAD], "", LAYER_SQUAD_NOTE],\
        [[LAYER_FRIENDLY], "FRIENDLY", ""],\
        [[LAYER_ENEMY, LAYER_NUMBERS], "ENEMY", ""],\
        [[LAYER_NEUTRAL], "NEUTRAL", ""],\
        [[LAYER_UNKNOWN], "UNKNOWN", ""]\
    ]],\
    ["MAP DATA", [\
        [[LAYER_RUNWAYS, LAYER_HELIPADS], "RUNWAYS AND HELIPADS", ""],\
        [[LAYER_MEASURES, LAYER_AIRSPACE], "CONTROL MEASURES", ""],\
        [[LAYER_THREAT, LAYER_IMPACT], "DANGER AREAS", ""],\
        [[LAYER_SUSTAIN], "SUPPLY POINTS", ""],\
        [[LAYER_SENSOR], "SENSORS", ""],\
        [[LAYER_HEIGHT], "HEIGHT SHADING", ""]\
    ]]\
]
// The squad row's name when the player has no group.
#define LAYER_SQUAD_NAME "MY SQUAD"
#define LAYER_SQUAD_NOTE "YOUR SQUAD"
#define LAYER_GROUP_CHANNELS "MARKS BY"
// Empty until an addon feeds them (FUNC(registerLayer)): not listed before.
#define LAYERS_FED [LAYER_MEASURES, LAYER_AIRSPACE, LAYER_THREAT, LAYER_IMPACT, LAYER_SENSOR, LAYER_SUSTAIN]
#define LAYERS [LAYER_SQUAD, LAYER_FRIENDLY, LAYER_ENEMY, LAYER_NEUTRAL, LAYER_UNKNOWN, LAYER_NUMBERS, LAYER_MEASURES, LAYER_AIRSPACE, LAYER_THREAT, LAYER_IMPACT, LAYER_SENSOR, LAYER_RUNWAYS, LAYER_HELIPADS, LAYER_SUSTAIN, LAYER_HEIGHT]
// Off until switched on, on the phone and the side device. A row's layers go
// together.
#define LAYERS_OFF_SMALL [LAYER_THREAT, LAYER_IMPACT, LAYER_RUNWAYS, LAYER_HELIPADS, LAYER_SUSTAIN]
// Off until switched on, on every device (FUNC(drawHeight):, Default off, but
// able to turn on).
#define LAYERS_OFF [LAYER_HEIGHT]
// The layers the GROUPS filter rolls up, one icon per group.
#define LAYERS_ROLLED [LAYER_SQUAD, LAYER_FRIENDLY]

// How a layer is drawn when on: plain, rolled up, only when zoomed in, with
// the approach cone.
#define SHOW_NO "no"
#define SHOW_YES "yes"
#define SHOW_ROLLED "rolled"
#define SHOW_ZOOM "zoom"
#define SHOW_CONE "cone"
#define LAYER_SHOW createHashMapFromArray [[LAYER_RUNWAYS, SHOW_CONE], [LAYER_HELIPADS, SHOW_ZOOM]]
// Friendly aircraft show their altitude and heading, on the FRIENDLY layer,
// never rolled up into their group.
#define KINDS_ALT [KIND_FRIENDLY_AIR]

// A marker's layer (FUNC(markerLayer)): the class's own property, else the
// first row with a part of its name.
#define MARKER_LAYER_PROPERTY QUOTE(DOUBLES(PREFIX,layer))
#define MARKER_LAYER_PARTS [\
    [LAYER_AIRSPACE, ["iconcas", "acrew"]]\
]
// Helipads "when zoomed in", clusters only when zoomed out (map scale).
#define ZOOM_IN_SCALE 0.06
// An entry's zoom rule: always, zoomed in only, zoomed out only.
#define ZOOM_ANY 0
#define ZOOM_IN 1
#define ZOOM_OUT 2

// Draw list entry, the fields after DRAW_OBJECT.
#define DRAW_SIZE 10
#define DRAW_DASHED 11
#define DRAW_ZOOM 12
#define DRAW_TN_SIZE 13
#define DRAW_ECHELON 14
#define DRAW_SHAPE 15

// Roll-up (DESIGN_VIEWS.md section 2): one icon per group, echelon dots over it.
#define ECHELONS ["", "Ø", "•", "••", "•••", "I", "II"]
#define ECHELON_NAMES ["NONE", "TEAM", "SQUAD", "SECTION", "PLATOON", "COMPANY", "BATTALION"]
// Men per group at or above which each echelon is drawn (team, squad, section, platoon).
#define ECHELON_MEN [1, 5, 9, 13]
#define ECHELON_OFFSET 0.75

// --------------------------------------------------- runways, helipads -----
// DESIGN_VIEWS.md sections 6 and 7. Drawn shapes on the map, not icons.
#define SHAPE_ICON 0
#define SHAPE_RUNWAY 1
#define SHAPE_HELIPAD 2
#define RUNWAY_HALF_W 25
#define RUNWAY_LENGTH_DEFAULT 1500
#define RUNWAY_LENGTH_MIN 300
#define RUNWAY_CONE_LENGTH 4000
#define RUNWAY_CONE_HALF_DEG 6
// The runway's box: a colour of its own (tacbft_bft_colourRunway), not white
// over the map's white strip, filled this faintly; each
// end's number this many half widths in from the end.
#define RUNWAY_FILL_ALPHA 0.2
#define RUNWAY_END_INSET 2
// The bar's fill (white; the colour above tints it - as drawn before, not checked against the wiki note).
#define RUNWAY_FILL "#(argb,8,8,3)color(1,1,1,1)"
#define RUNWAY_NUMBERS 36
#define RUNWAY_HALF_TURN 18
#define DEGREES_PER_NUMBER 10
#define HALF_TURN 180
#define FULL_TURN 360
#define TERRAIN_RESCAN_S 60
#define NAMED_PLACES ["NameCityCapital", "NameCity", "NameVillage", "NameLocal", "Airport"]
#define NAMED_RADIUS 3000
#define HELIPAD_MARKER "mil_box"
#define HELIPAD_TEXT "H"
#define HELIPAD_RGBA [0.85, 0.85, 0.85, 1]
#define HELIPAD_CLASS "HeliH"
#define HELIPAD_INVISIBLE ["Land_HelipadEmpty_F", "HeliHEmpty"]

// Icon menu: runway and helipad (DESIGN_BFT_UI.md section 8.4), marker edit.
#define ACT_LZ "lz"
#define ACT_SIZE "size"
#define ACT_NOTE "note"
#define ACT_TYPE "type"
#define ACTS_TERRAIN [ACT_WAYPOINT, ACT_RANGE, ACT_LZ, ACT_DETAILS]
#define ACT_LABELS_MORE createHashMapFromArray [["lz", "SEND AS LZ"], ["size", "SIZE"], ["note", "NOTE"], ["type", "TYPE"]]
#define TEMPLATE_HLZ "hlz"
#define FIELD_HLZ_GRID "Line1.A"
#define NOTE_MAX 40
#define FEET_PER_METRE 3.28084
#define FEET_ROUND 100
#define DRAW_RING 16

// ------------------------------------------------------ measures, shapes -----
// DESIGN_C2_APP.md "Measure type table" and "BFT changes". One class per type
// in CfgMeasures.hpp; FUNC(measureTypes) reads it once.
#define CFG_MEASURES "CfgTacbftMeasures"
// Shape names (the drawing tool's tools).
#define SHAPE_LINE "line"
#define SHAPE_FREE "free"
#define SHAPE_ARROW "arrow"
#define SHAPE_CORRIDOR "corridor"
#define SHAPE_RECTANGLE "rectangle"
#define SHAPE_CIRCLE "circle"
#define SHAPE_ELLIPSE "ellipse"
#define SHAPE_AREA "area"
#define SHAPE_POINT "point"
#define SHAPE_LABEL "label"
#define SHAPES_OPEN [SHAPE_LINE, SHAPE_FREE, SHAPE_ARROW]
#define SHAPES_CONVEX [SHAPE_RECTANGLE, SHAPE_CIRCLE, SHAPE_ELLIPSE]
#define SHAPES_SPOT [SHAPE_POINT, SHAPE_LABEL]
// A shaped layer row (FUNC(registerLayer)): [shape, points, size, colour,
// label, type, dash, fillAlpha], then two optional fields - the altitude band
// [floor, ceiling] for the label, and the drawn geometry FUNC(drawPrepare)
// caches (FUNC(shapeGeometry)).
#define SROW_SHAPE 0
#define SROW_POINTS 1
#define SROW_SIZE 2
#define SROW_COLOUR 3
#define SROW_LABEL 4
#define SROW_TYPE 5
#define SROW_DASH 6
#define SROW_FILL 7
#define SROW_ALT 8
#define SROW_GEOMETRY 9
// A point's CfgMarkers icon in place of its type's pointIcon ("" for that).
#define SROW_ICON 10
// "Take it from the type table" in a row's colour, dash and fillAlpha.
#define SROW_FROM_TYPE -1
#define MEASURE_RGBA_DEFAULT [1, 1, 1, 1]
// Geometry: segments of a drawn circle or ellipse, how far a corridor's
// corner may reach out (times the half width), and a length treated as zero.
#define MEASURE_CIRCLE_SEGMENTS 36
#define MEASURE_MITER_LIMIT 3
#define MEASURE_EPSILON 0.000001
// Drawing: dash and gap in screen pixels, most dashes per segment (longer
// dashes past that), the solid fill texture drawTriangle tints with the colour
// (wiki), a point's icon size in pixels and its fallback CfgMarkers class.
#define MEASURE_DASH_PX 10
#define MEASURE_GAP_PX 6
#define MEASURE_DASH_MAX 200
#define MEASURE_FILL "#(rgb,1,1,1)color(1,1,1,1)"
#define MEASURE_POINT_PX 20
#define MEASURE_POINT_ICON "mil_dot"
// The hand-drawn strip (DESIGN_VIEWS.md section 6): drawn like a runway.
#define TYPE_LANDING_STRIP "landing_strip"

// Colours of the type table (CfgMeasures.hpp). Red only for no-fire, no-fly
// and the threat - the suite's rule. Loosely the usual military colours:
// friendly manoeuvre blue, boundaries black, routes green, limits and hazards
// amber, airspace cyan, air navigation points magenta, fires purple.
#define RGBA_MEASURE_BLUE {0.30, 0.50, 0.95, 1}
#define RGBA_MEASURE_BLACK {0.12, 0.12, 0.12, 1}
#define RGBA_MEASURE_GREEN {0.30, 0.75, 0.35, 1}
#define RGBA_MEASURE_AMBER {0.95, 0.70, 0.15, 1}
#define RGBA_MEASURE_RED {0.90, 0.20, 0.15, 1}
#define RGBA_MEASURE_CYAN {0.25, 0.80, 0.90, 1}
#define RGBA_MEASURE_MAGENTA {0.85, 0.35, 0.85, 1}
#define RGBA_MEASURE_PURPLE {0.65, 0.45, 0.95, 1}
#define RGBA_MEASURE_RUNWAY {0.85, 0.85, 0.85, 1}

// THE RADIAL MENU (docs/new/PLAN_ATAK_STYLE.md step 2, FUNC(radialTarget),
// FUNC(radialItems)): its word for a track, the most detail lines it shows
// beside the ring, and the tap menu's actions that are pages of that menu.
#define RADIAL_KIND_TRACK "track"
#define RADIAL_DETAIL_LINES 4
#define RADIAL_PAGE_ACTS [ACT_DETAILS, ACT_MARKER]
#define RADIAL_CALL "CALL"

// HEIGHT SHADING (FUNC(drawHeight)). At most this many cells
// across the screen; the cell is the smallest of these steps (metres) that
// keeps under it. The ground's span in view is split into one band a colour,
// low (green) through yellow to high (tan) - no red, it is not a warning.
#define HEIGHT_CELLS 64
#define HEIGHT_STEPS [25, 50, 100, 200, 400, 800, 1600]
#define HEIGHT_GRID_KEY 100000
#define HEIGHT_CELLS_MAX 60000
#define HEIGHT_SPAN_MIN 10
#define HEIGHT_BANDS 8
#define HEIGHT_ALPHA 0.35
#define HEIGHT_COLOURS [[0.16, 0.45, 0.22], [0.27, 0.56, 0.24], [0.42, 0.65, 0.25], [0.6, 0.72, 0.27], [0.78, 0.78, 0.3], [0.84, 0.7, 0.32], [0.76, 0.58, 0.36], [0.66, 0.5, 0.38]]
#define HEIGHT_FILL "#(rgb,8,8,3)color(1,1,1,1)"
