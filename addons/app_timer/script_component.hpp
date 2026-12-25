#define COMPONENT app_timer
#define COMPONENT_BEAUTIFIED Timer
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_TIMER
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_TIMER
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_TIMER
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"

// The app's id: its registration, its tile and its walking page (unchanged
// from tacbft_tacpad_apps, so saved layouts and keys still find it).
#define APP_ID "timer"

// An alarm's countdown goes red inside TIMER_RED_SECS and amber (TILE_AMBER)
// inside TIMER_AMBER_SECS.
#define TIMER_RED_SECS 30
#define TIMER_AMBER_SECS 120
// TIMER, THE OLD TIMER IN A CLEANER LAYOUT (user, 2026-11-01: "old timer but
// better visual design" - the IN / AT rework of DESIGN_TABLET_REVIEW 3.7 is
// reverted). The quick keys in minutes, each ARMING on the press; the CUSTOM
// delay's and the ALARM AT time's steps, [label, minutes]; the delay's floor
// and ceiling and the day (s). The page: the frame's width (host fractions),
// the label column's share of the body, the DEL key's share, the value size
// (never under the tile detail size, R1) and the air round a section rule in
// pads.
#define TIMER_QUICK [1, 2, 3, 5, 10]
#define TIMER_CUSTOM_STEPS [["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["+60", 60]]
#define TIMER_AT_STEPS [["-1H", -60], ["-10", -10], ["-1", -1], ["+1", 1], ["+10", 10], ["+1H", 60]]
#define TIMER_DELAY_MIN 60
#define TIMER_DELAY_MAX 86400
#define TIMER_DAY_SECS 86400
#define TIMER_APP_W 0.5
#define TIMER_LABEL_W 0.26
#define TIMER_DEL_W 0.2
#define TIMER_VALUE_TEXT TEXT_DISPLAY
#define TIMER_SECTION_AIR 3
// ON A LIST HOST (HOST_LIST, the ATAK's pane; user, 2026-12-24: "All apps on
// the ATAK need a redesign to fit"): one column, the keys this many to a row,
// and DEL's width on an alarm's row as a share of the row.
#define TIMER_LIST_KEYS 3
#define TIMER_LIST_DEL_K 0.25

// Seconds in a minute, for the steps given in minutes.
#define SECONDS_PER_MINUTE 60

// THE WALKING PAGE'S KEY (FUNC(pageKeys), DESIGN_OS.md 7.3): the device key
// that starts and stops the stopwatch, and its hint words - the app's own
// START / STOP.
#define PAGE_KEY_TOGGLE "UP"
#define PAGE_WORD_START "START"
#define PAGE_WORD_STOP "STOP"

// THE ALARMS (FUNC(alarmAdd)): the most armed at once, the longest delay, how
// long a ring beeps (s), the beep's period (s) and sound, and the ring's
// notification colour.
#define ALARM_MAX_ARMED 20
#define ALARM_MAX_DELAY 86400
#define ALARM_RING_SECS 15
#define ALARM_BEEP_PERIOD 1.2
#define ALARM_BEEP_SOUND "3DEN_notificationWarning"
#define ALARM_NOTE_COLOUR [0.816, 0.271, 0.227, 1]
