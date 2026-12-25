#define COMPONENT app_atragmx
#define COMPONENT_BEAUTIFIED ATragMX
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_ATRAGMX
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_ATRAGMX
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_ATRAGMX
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// The app, the solver's figures (ACE ATragMX: ace_atragmx_fnc_calculate_solution
// and fnc_calculate_target_solution), ACE's variables, the keys, the layout
// and the words.
#define APP_ID "atragmx"
#define APP_TITLE "ATRAGMX"
#define APP_W 0.56
#define APP_H 0.36
#define SOLVE_TEMPERATURE 15
#define SOLVE_STABILITY 1.5
#define MOA_TO_MIL 0.2908882
#define ACE_LATITUDE "ace_common_mapLatitude"
#define INPUTS_DEFAULT [500, 0, 3, 0]
#define KEY_ENTER 28
#define KEY_NUM_ENTER 156
#define INPUTS ["RANGE M", "WIND M/S", "FROM O'CLOCK", "TARGET M/S"]
#define RESULTS ["ELEV MIL", "WIND MIL", "LEAD MIL", "TOF S", "VEL M/S"]
#define SOLVE_WORD "SOLVE"
#define INFO_FORMAT "%1   ZERO %2 M   MV %3 M/S   %4 C"
#define NO_WEAPON "NO RIFLE - A PRIMARY WEAPON WITH A BULLET MAGAZINE LOADED"
#define NO_RANGE "TYPE A RANGE ABOVE 0"
