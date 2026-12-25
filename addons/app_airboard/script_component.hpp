#define COMPONENT app_airboard
#define COMPONENT_BEAUTIFIED Air Board
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_AIRBOARD
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_AIRBOARD
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_AIRBOARD
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"
#include "\z\tacbft\addons\flight\shared.inc.hpp"

// THE BOARD: [column, its left as a share of the table].
#define COLUMNS [["CALL SIGN", 0], ["TYPE", 0.13], ["CREW", 0.255], ["MISSION", 0.335], ["STATUS", 0.42], ["FUEL", 0.515], ["WEAPONS", 0.57], ["STATION", 0.665], ["TASK", 0.75], ["LAST REPORT", 0.88]]
// What SORT goes through: [word, column of FUNC(rows) it is by].
#define SORTS [["CALL SIGN", ROW_NAME], ["STATUS", ROW_STATUS], ["MISSION", ROW_MISSION], ["FUEL", ROW_FUEL]]
// What SHOW goes through.
#define SHOW_ALL "ALL"
#define SHOW_FLYING "FLYING"
#define SHOW_STATION "ON STATION"
#define SHOW_LOW "LOW FUEL"
#define SHOWS [SHOW_ALL, SHOW_FLYING, SHOW_STATION, SHOW_LOW]
// What an aircraft is out for, as SET MISSION gives it.
#define MISSIONS ["CAS", "LIFT", "MEDEVAC", "ISR", "STRIKE"]
#define CREW_AI "AI"

// FUNC(rows)' columns.
#define ROW_VEHICLE 0
#define ROW_NAME 1
#define ROW_TYPE 2
#define ROW_CREW 3
#define ROW_MISSION 4
#define ROW_STATUS 5
#define ROW_FUEL 6
#define ROW_ARMS 7
#define ROW_STATION 8
#define ROW_TASK 9
#define ROW_LAST 10

// The picked row's wash.
#define PICK_ALPHA 0.14
