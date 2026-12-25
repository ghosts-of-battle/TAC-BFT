#define COMPONENT app_task
#define COMPONENT_BEAUTIFIED Air Task
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_TASK
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_TASK
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_TASK
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"
#include "\z\tacbft\addons\flight\shared.inc.hpp"

// The replies the page sends (tacbft_messaging_fnc_builtinRequests has the four of
// an attack run) and their one line of text.
#define CARD_WILCO "wilco"
#define CARD_ONTASK "inprogress"
#define CARD_CANTCO "cantco"
#define CARD_READBACK "readback"
#define CARD_IN "in"
#define CARD_HOT "clearedhot"
#define CARD_ABORT "abort"
#define CARD_BDA "bda"

// WHERE THE TASKING IS (FUNC(stage)): the thread's state, then the last word of
// an attack run. Grey is waiting, amber is running, green is cleared or done, red is
// an abort.
#define STAGES_STATE [["ISSUED", "TASKED", FLIGHT_GREY], ["RECEIPT", "TASKED", FLIGHT_GREY], ["ACCEPTED", "ACCEPTED", FLIGHT_AMBER], ["IN_PROGRESS", "ON TASK", FLIGHT_AMBER]]
#define STAGES_RUN [[CARD_IN, "IN", FLIGHT_AMBER], [CARD_HOT, "CLEARED HOT", FLIGHT_GREEN], [CARD_ABORT, "ABORT", FLIGHT_RED], [CARD_BDA, "BDA SENT", FLIGHT_GREEN]]
#define STAGE_HOT "CLEARED HOT"

// A 9-line's keys: what the readback says, and the time on target.
#define KEY_ELEVATION "Line4.A"
#define KEY_TARGET "Line6.A"
#define KEY_REMARKS "Remarks.A"
#define KEY_TOT "TOT.A"
// The lines said bold besides the grids (line 4; line 6 is a grid).
#define TITLE_ELEVATION "Line 4"
#define TITLE_LINE "Line "

// The time on target (FUNC(tot)).
#define SECONDS_PER_HOUR 3600
#define SECONDS_PER_MINUTE 60
#define SECONDS_PER_DAY 86400
#define HOURS_PER_DAY 24
#define TOT_HHMM 4
#define TOT_HHMMSS 6
#define TIME_MULTIPLIER_MIN 0.1
// Under this speed, m/s, a time to the point means nothing.
#define SPEED_MIN 5
#define DIGITS_BEARING 3
#define DIGITS_TIME 2
