#define COMPONENT app_airspace
#define COMPONENT_BEAUTIFIED Airspace
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_AIRSPACE
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_AIRSPACE
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_AIRSPACE
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"
#include "\z\tacbft\addons\flight\shared.inc.hpp"

// THE MEASURES IT LISTS: these layers, and of them the ones that keep an aircraft
// out - those that warn on entry, and a kill box (tacbft_bft CfgTacbftMeasures).
#define LAYERS_LISTED ["airspace", "impact"]
#define TRIGGER_KEEP_OUT "air_enter"
#define TYPES_KEEP_OUT ["kill_box"]

// What FILTER goes through.
#define FILTER_ALL "ALL"
#define FILTER_KEEP_OUT "KEEP OUT"
#define FILTER_CONFLICT "CONFLICTS"
#define FILTERS [FILTER_ALL, FILTER_KEEP_OUT, FILTER_CONFLICT]

// FUNC(rows)' columns.
#define ROW_ID 0
#define ROW_LABEL 1
#define ROW_BAND 2
#define ROW_DISTANCE 3
#define ROW_INSIDE 4
#define ROW_KEEP_OUT 5
#define ROW_CONFLICT 6
#define ROW_ADVICE 7
#define ROW_EDGE 8

// The columns of the list, as shares of its width: name, band, where.
#define COL_BAND 0.42
#define COL_WHERE 0.74
#define PICK_ALPHA 0.14
#define DIGITS_BEARING 3
// Who an airspace request goes to, where the mission has that net.
#define NET_REQUEST "C2"

// SAID PLAINLY (user, 2026-12-24: "I don't know what the airspace app does.
// That makes no sense to what the airspace clear means."): the line at the top,
// what stands in the list with nothing drawn, the tile then, and each button's
// help on a rest of the mouse.
#define AIRSPACE_NOTE "Air controls your side drew on the map (ROZ, no-fly, corridor, kill box) against your height. CLEAR: you are inside none. Red: you are inside one. Press a row, then MAP or REQUEST."
#define AIRSPACE_NONE_NOTE "NOTHING DRAWN. On the map, DRAW a square, circle or line and pick an air CONTROL (ROZ, NO FLY AREA, AIR CORRIDOR, KILL BOX); it shows here."
#define AIRSPACE_NONE_WORD "NONE"
#define AIRSPACE_NONE_DETAIL "NO AIRSPACE DRAWN"
#define AIRSPACE_FILTER_HELP "Which to list: ALL, only the ones aircraft must keep out of, or only the keep-out ones you are inside now."
#define AIRSPACE_NEXT_HELP "Picks the next one in the list."
#define AIRSPACE_MAP_HELP "Moves the map to the picked one, at its nearest edge."
#define AIRSPACE_REQUEST_HELP "Opens a message to C2 asking to enter the picked one at your height. You send it."
