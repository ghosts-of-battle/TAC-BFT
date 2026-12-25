#define COMPONENT app_threat
#define COMPONENT_BEAUTIFIED Threat
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_THREAT
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_THREAT
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_THREAT
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"
#include "\z\tacbft\addons\flight\shared.inc.hpp"

// WHERE THE THREATS COME FROM (FUNC(contacts)): hostile tracks on the map by their
// symbol, enemy symbols drawn or dropped on it, and threat rings. A track's fields
// (tacbft_bft TRACK_*).
#define REC_CALLSIGN 2
#define REC_POS 3
#define REC_TYPE 7
#define KIND_AA "AIR DEFENSE"
#define KIND_AIR "AIRCRAFT"
#define KIND_LAUNCH "LAUNCH"
#define SYMBOLS [["antiair", KIND_AA], ["air", KIND_AIR], ["plane", KIND_AIR]]
#define SYMBOL_HOSTILE "o_"
#define MEASURE_RING "threat_ring"
// A drawn symbol this near a track of the same kind is the same threat.
#define SAME_M 100

// The ring round air defense whose reach nobody drew, m (the setting's range).
#define AA_RANGE_MIN 500
#define AA_RANGE_MAX 20000
#define AA_RANGE_DEFAULT 5000

// RANGE: how far out it looks, in the player's units.
#define RANGES_NM [1, 3, 5, 10]
#define RANGES_KM [2, 5, 10, 20]
#define RANGE_START 2

// What SHOW goes through.
#define SHOW_ALL "ALL"
#define SHOWS [SHOW_ALL, KIND_AA, KIND_AIR, KIND_LAUNCH]

// A LAUNCH (FUNC(launched)): on the page for LAUNCH_KEEP s, the tile's alert for
// LAUNCH_HOT; another from the same way within LAUNCH_SAME s is the same one.
#define LAUNCH_KEEP 120
#define LAUNCH_HOT 10
#define LAUNCH_SAME 2
#define LAUNCH_SAME_DEG 10
#define EVENT_LAUNCH QGVAR(launch)
#define HALF_TURN 180

// FUNC(contacts)' columns.
#define ROW_ID 0
#define ROW_KIND 1
#define ROW_LABEL 2
#define ROW_POS 3
#define ROW_BEARING 4
#define ROW_DISTANCE 5
#define ROW_RING 6
#define ROW_WHEN 7
#define NO_DISTANCE -1

// The columns of the list, as shares of its width: name, bearing, distance.
#define COL_BEARING 0.55
#define COL_DISTANCE 0.75
#define PICK_ALPHA 0.14
#define DIGITS_BEARING 3
#define DRAW_LINE "line"
#define DRAW_CHANNEL "mine"
#define DRAW_MARKER "marker"
