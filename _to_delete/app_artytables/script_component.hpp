#define COMPONENT app_artytables
#define COMPONENT_BEAUTIFIED Artillery Tables
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_ARTYTABLES
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_ARTYTABLES
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_ARTYTABLES
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// The app, ARTY beside it (O36), the table's step and reach, the layout and
// the words.
#define APP_ID "artytables"
#define ARTY_APP "arty"
#define APP_TITLE "ARTILLERY TABLES"
#define APP_W 0.62
#define APP_H 0.66
#define TABLE_STEP 250
#define TABLE_MAX 40000
#define CHARGES_PER_ROW 4
#define LINK_W 0.18
#define LINK_ARTY "ARTY"
#define COLUMNS ["RANGE M", "LOW MIL", "TOF S", "HIGH MIL", "TOF S"]
#define CHARGE_FORMAT "%1  %2 M/S"
#define NOT_REACHED "-"
#define NO_GUN "NO GUN - GET IN ONE, OR STAND NEAR ONE"
#define NO_TABLE "THIS GUN HAS NO CHARGE ARTY CAN SOLVE"
