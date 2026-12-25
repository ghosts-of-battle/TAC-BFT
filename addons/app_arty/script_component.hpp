#define COMPONENT app_arty
#define COMPONENT_BEAUTIFIED Arty
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_ARTY
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_ARTY
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_ARTY
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"

// The app's id: its registration, its tile and its walking page (unchanged
// from tacbft_tacpad_apps, so saved layouts and keys still find it).
#define APP_ID "arty"
#define APP_TITLE "ARTY"
// Its tabs (FUNC(app)).
#define TAB_CALC "calc"
#define TAB_TABLES "tables"
#define APP_TABS [[TAB_CALC, "CALCULATOR"], [TAB_TABLES, "RANGE TABLES"]]
// The radial menu's item (FUNC(radialItems), docs/new/PLAN_ATAK_STYLE.md step 17).
#define RADIAL_FIRE_MISSION "FIRE MISSION HERE"
// MAP FIRST's ARTY layer (FUNC(paneLayer)): the impact ring round the target
// (not a weapon's figure - a size to read on the map) and the labels.
#define PANE_IMPACT_M 50
#define PANE_GUN "GUN"
#define PANE_TARGET "TARGET"

// ARTY - the artillery team's calculator and tile (user, 2026-10-25). ACE's
// mil is 6400 to the circle (its DEGTOMILS); the standard atmosphere and air
// friction are ACE's defaults (ace_artillerytables). A gun is the piece he is
// in or the nearest within the player's gun range setting; a radar fix younger
// than ARTY_FIX_HOT seconds puts the tile on alert. MRSI offers up to
// ARTY_MRSI_MAX solutions; the marker list holds the nearest ARTY_MARKERS_MAX.
#define ARTY_MILS_PER_DEG 17.7777778
#define ARTY_STD_TEMP 15
#define ARTY_STD_DENSITY 1.225
#define ARTY_ACE_DEFAULT_AF -0.00006
#define ARTY_G 9.8066
#define ARTY_FIX_HOT 120
#define ARTY_MRSI_MAX 3
#define ARTY_MARKERS_MAX 20
#define ARTY_APP_W 0.62
#define ARTY_APP_H 0.66
#define ARTY_ROW_K 1.2

// RANGE TABLES (FUNC(table), FUNC(appTables)): the table's step and reach in
// metres, the layout and the words.
#define TABLE_STEP 250
#define TABLE_MAX 40000
#define CHARGES_PER_ROW 4
#define COLUMNS ["RANGE M", "LOW MIL", "TOF S", "HIGH MIL", "TOF S"]
#define CHARGE_FORMAT "%1  %2 M/S"
#define NOT_REACHED "-"
#define NO_GUN "NO GUN - GET IN ONE, OR STAND NEAR ONE"
#define NO_TABLE "THIS GUN HAS NO CHARGE ARTY CAN SOLVE"
