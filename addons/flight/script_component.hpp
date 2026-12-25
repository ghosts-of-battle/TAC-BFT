#define COMPONENT flight
#define COMPONENT_BEAUTIFIED Flight
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_FLIGHT
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_FLIGHT
    #define DEBUG_SETTINGS DEBUG_SETTINGS_FLIGHT
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"
#include "\z\tacbft\addons\flight\shared.inc.hpp"

// ------------------------------------------------------------ the aircraft ---
#define KIND_AIRCRAFT "Air"
#define KIND_PARACHUTE "ParachuteBase"
#define SEAT_CARGO "cargo"

// ---------------------------------------------------------------- the units ---
#define FEET_PER_M 3.28084
#define KT_PER_MS 1.94384
#define KMH_PER_MS 3.6
// Heights are said to the nearest 10 ft or 5 m; under 1 km a range is in metres.
#define ROUND_FEET 10
#define ROUND_METRES 5

// ----------------------------------------------------------------- the fuel ---
// Endurance is what is left at the rate of the last five minutes: a reading
// every BURN_EVERY s, BURN_MAX of them, believed from BURN_MIN_S s and
// BURN_MIN_FUEL on. A rise past BURN_REFILL is a refill and starts it again.
#define BURN_EVERY 10
#define BURN_MAX 30
#define BURN_MIN_S 60
#define BURN_MIN_FUEL 0.004
#define BURN_REFILL 0.002
#define BURN_UNKNOWN -1
#define SECONDS_PER_MINUTE 60
// A limit is said again only after the fuel has been this far over it.
#define LIMIT_AGAIN 0.03
#define LIMIT_MIN 0.05
#define LIMIT_MAX 0.95
#define LIMIT_STEP 0.05

// -------------------------------------------------------------- the weapons ---
// Not weapons: flares, smoke, the laser. Amber at or under a quarter of the
// most it has had since it was last armed.
#define ARMS_SKIP ["shotcm", "shotsmoke", "shotsmokex", "laserdesignate"]
#define ARMS_LOW_K 0.25
// A kind two turrets carry is named by its seat; the pilot's (FUNC(arms)).
#define ARMS_PILOT "PILOT"
#define ARMS_LEFT "L"
#define ARMS_RIGHT "R"
// Words left out of a magazine's name (FUNC(arms)).
#define ARMS_NAME_DROP ["BELT"]

// --------------------------------------------------------------- the reports ---
// The net the reports go to, and the one used where the mission's nets have no
// AIR; what a report is called, the setting that sends it.
#define NET_AIR "AIR"
#define NET_FALLBACK "C2.reports"
#define REPORT_DOWN "wheelsdown"
#define REPORT_STATION "onstation"
#define WORD_WHEELS_UP "WHEELS UP"
#define REPORT_JOKER "joker"
#define REPORT_BINGO "bingo"
#define REPORT_WINCHESTER "winchester"
#define REPORT_DAMAGED "damaged"
#define REPORT_RTB "rtb"
#define THREAD_OVER ["CLOSED", "ABORTED", "DECLINED"]
#define NOTE_TITLE "FLIGHT"

// The watch, every TICK s: up or down for AIR_HOLD s over AIR_MIN_M before it
// is said; weapons and damage every SLOW_EVERY ticks.
#define TICK 1
#define SLOW_EVERY 5
#define AIR_HOLD 4
#define AIR_MIN_M 3
// Part of the aircraft is red from here (tacbft_devices DAMAGE_ALERT).
#define DAMAGE_RED 0.75
#define DAMAGE_SAID "dmg:"
// On station: within this of the task's point, or inside a holding area or
// battle position. Off it again at STATION_LEAVE_K times as far.
#define STATION_HELI_M 1500
#define STATION_PLANE_M 5000
#define STATION_LEAVE_K 1.5
#define STATION_CARDS ["cas", "onstation"]
#define STATION_MEASURES ["holding_area", "battle_position"]
#define STATION_MINUTES "Line1.A"
// Going home: after BINGO or WINCHESTER, pointing at where it took off for
// RTB_HOLD s, further out than RTB_FROM_M.
#define RTB_HOLD 15
#define RTB_ANGLE 25
#define RTB_FROM_M 2000
#define HALF_TURN 180
// A place is named after a landing site this near.
#define PLACE_MEASURES ["lz", "pz", "farp", "landing_strip"]
#define PLACE_NEAR_M 150

// A thread's lines are asked for again after this long.
#define FETCH_EVERY 5

// The open page is drawn again this often, s.
#define LIVE_PERIOD 2

// FLIGHT, the status page (FUNC(pageView)): its title, the heading's digits
// and the degree sign, the endurance, and where a part's damage is amber
// (tacbft_devices DAMAGE_WARN).
#define FLIGHT_STATUS_TITLE "FLIGHT"
#define FLIGHT_HEADING_DIGITS 3
#define FLIGHT_DEGREE_SIGN 176
#define FLIGHT_MINUTES "%1 MIN"
#define FLIGHT_MEASURING "MEASURING"
#define DAMAGE_AMBER 0.25

// SETTINGS > FLIGHT.
#define SECTION_ID "flight"

// Halves, for a page that shares its width.
#define HALF 0.5

// A label / value row of a side panel's list (tacbft_devices SIDE_ROW_PAIR;
// FUNC(viewLines) answers one while tacbft_devices_pageAskList is set).
#define SIDE_ROW_PAIR "pair"
