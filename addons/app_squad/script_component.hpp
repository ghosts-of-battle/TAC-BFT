#define COMPONENT app_squad
#define COMPONENT_BEAUTIFIED Squad
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_SQUAD
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_SQUAD
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_SQUAD
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"

// The app's id: its registration, its tile and its walking page (unchanged
// from tacbft_tacpad_apps, so saved layouts and keys still find it).
#define APP_ID "squad"
// The MEDIC app (tacbft_app_medic): a medic's press on a name opens it on him.
#define MEDIC_APP "medic"
// MY STATUS (FUNC(status)): its id (CfgTacbftApps.hpp has the class), its size on
// the vanilla map, its three lines and each one's answers. KIA is not offered:
// the engine answers that one for everybody.
#define STATUS_APP "mystatus"
#define STATUS_TITLE "MY STATUS"
#define STATUS_W 0.3
#define STATUS_SEEN "YOUR SQUAD LEADER SEES THIS ON SQUAD"
// Its notes: the heading, the box in buttons' heights, the most it holds, and the
// button before and after it was sent. FUNC(member) shows them.
#define NOTE_HEAD "NOTES"
#define NOTE_BOX_K 2.4
#define NOTE_MAX 160
#define NOTE_SEND "SEND NOTE"
#define NOTE_SENT "NOTE SENT"
#define NOTE_VAR QEGVAR(tacpad_apps,aceNote)
#define STATUS_LINES [ \
    [0, "A - AMMUNITION", ["GRN", "AMB", "RED", "BLK"]], \
    [1, "C - CASUALTIES", ["NONE", "WIA", "URGENT"]], \
    [2, "E - EQUIPMENT", ["OK", "DEGR", "LOST", "NMC"]] \
]
// The report as published: an index per line, the first answer until pressed.
#define STATUS_DEFAULT [0, 0, 0]
// An answer's colour square, as a share of its button.
#define STATUS_DOT_K 0.42
// SQUAD's table: [column, its left as a share of the table, alignment]. ALL has
// the whole pane, SKILLS the same with a mod's skills, PICKED beside a selected
// man's MEMBER page, which has the width MEMBER_W. STRENGTH_GAP: the air between
// the strength line's figures, in pads.
#define COLS_ALL [["#", 0, "center"], ["CALLSIGN", 0.04, "left"], ["ROLE", 0.23, "left"], ["STATUS", 0.3, "left"], ["ACE", 0.52, "left"], ["GRID", 0.66, "left"], ["RADIO", 0.75, "left"], ["LINK", 0.84, "left"], ["RANGE", 0.915, "right"]]
#define COLS_SKILLS [["#", 0, "center"], ["CALLSIGN", 0.035, "left"], ["ROLE", 0.17, "left"], ["SKILLS", 0.21, "left"], ["STATUS", 0.42, "left"], ["ACE", 0.555, "left"], ["GRID", 0.7, "left"], ["RADIO", 0.79, "left"], ["LINK", 0.865, "left"], ["RANGE", 0.935, "right"]]
#define COLS_PICKED [["#", 0, "center"], ["CALLSIGN", 0.06, "left"], ["STATUS", 0.36, "left"], ["ACE", 0.68, "left"], ["RANGE", 0.87, "right"]]
#define MEMBER_W 0.36
#define STRENGTH_GAP 3
// The radial menu's item (FUNC(radialItems), docs/new/PLAN_ATAK_STYLE.md step 17).
#define RADIAL_KIND_TRACK "track"
#define RADIAL_SQUAD "SQUAD"

// Squad health swatches. Hue IS the data here and nowhere else in the suite -
// it is the one place allowed to break the near-mono rule, and only because
// "amber" and "black" mean something a shade of the accent cannot say.
#define HEALTH_OK [0.20, 0.55, 0.25, 1]
#define HEALTH_WIA [0.85, 0.68, 0.15, 1]
#define HEALTH_UNCON [0.55, 0.55, 0.55, 1]
#define HEALTH_KIA [0.10, 0.10, 0.10, 1]
#define HEALTH_RED [0.85, 0.20, 0.10, 1]

// THE SQUAD ROSTER'S MEMBER MARK (FUNC(squadIcon)): tacbft_bft's map member
// icon on a row - its outline and body textures, the fire-team colours and
// whether the number on each is dark, exactly as tacbft_bft_fnc_drawMembers
// draws them - and how faint a man who is down or dead is drawn.
#define SQUAD_ICON_BODY QPATHTOEF(bft,data\member_body_ca.paa)
#define SQUAD_ICON_OUTLINE QPATHTOEF(bft,data\member_outline_ca.paa)
#define SQUAD_ICON_OUTLINE_RGBA [0.13, 0.12, 0.11, 1]
#define SQUAD_ICON_TEAMS [["MAIN", [[1, 1, 1, 1], true]], ["RED", [[0.90, 0.22, 0.21, 1], false]], ["GREEN", [[0.26, 0.63, 0.28, 1], false]], ["BLUE", [[0.12, 0.53, 0.90, 1], false]], ["YELLOW", [[0.99, 0.85, 0.21, 1], true]]]
#define SQUAD_ICON_DARK_TEXT [0.13, 0.12, 0.11]
#define SQUAD_ICON_LIGHT_TEXT [1, 1, 1]
#define SQUAD_ICON_DOWN_ALPHA 0.5
// The icon's height as a share of the row it sits in.
#define SQUAD_ICON_ROW_K 0.8
// THE MEMBER PAGE (FUNC(appSquadMember)): ACE's full blood volume in litres
// (tacbft_app_medic's BLOOD_VOLUME_FULL), the ammunition share that reads low (the
// same 35 the STRENGTH tile's AMMO AVG goes hot under), and how many patient
// wound parts the WOUNDS line names before it says "+N".
#define SQUAD_BLOOD_FULL 6
#define SQUAD_AMMO_LOW 35
#define SQUAD_WOUND_PARTS 2
// DIST's bearing: whole degrees, 360 folded to 000, three figures.
#define SQUAD_BEARING_FULL 360
#define SQUAD_BEARING_DIGITS 3
// A living, conscious man under this much health (percent) is wounded - the
// table's WIA and the walking page's.
#define SQUAD_HURT_BELOW 90

// THE WALKING PAGE (FUNC(page), FUNC(pageView), FUNC(pageKeys); DESIGN_OS.md
// 7.1 / 7.3: "a quick view-only version", filters all / squad / platoon).
// The filters in the order UP / DOWN step through them, [id, word]; the
// kicker's and the foot's size against the page's text; lines the page keeps
// for its title and foot; the words.
#define VIEW_FILTER_SQUAD "squad"
#define VIEW_FILTER_PLATOON "platoon"
#define VIEW_FILTER_ALL "all"
#define VIEW_FILTERS [[VIEW_FILTER_SQUAD, "SQUAD"], [VIEW_FILTER_PLATOON, "PLATOON"], [VIEW_FILTER_ALL, "ALL"]]
#define VIEW_ALL_HEAD "ALL SQUADS"
#define VIEW_CHROME_LINES 4
#define VIEW_TITLE "SQUAD"
#define VIEW_STATES [["out", "DOWN"], ["hurt", "WIA"], ["dead", "KIA"], ["ok", "OK"]]
#define VIEW_YOU "YOU"
#define VIEW_RANGE "%1 M"
#define VIEW_BEARING "%1"
#define VIEW_EFFECTIVE "%1 / %2"
// The table's columns (tacbft_devices_fnc_overlayTable): where each starts as a
// share of the width, its alignment, and the names over them.
#define VIEW_COLS_SQUAD [[0, "left"], [0.07, "left"], [0.55, "left"], [0.7, "right"], [0.86, "right"]]
#define VIEW_COLS_SQUAD_TITLES ["#", "NAME", "STATE", "RANGE", "BRG"]
#define VIEW_COLS_GROUPS [[0, "left"], [0.46, "right"], [0.64, "right"], [0.76, "right"], [0.88, "right"]]
#define VIEW_COLS_GROUPS_TITLES ["SQUAD", "UP", "DOWN", "WIA", "KIA"]
#define VIEW_OK "ok"
#define VIEW_MEN "%1 MEN"
#define VIEW_SQUADS "%1 SQUADS"
#define VIEW_KEY_BACK "UP"
#define VIEW_KEY_NEXT "DOWN"
