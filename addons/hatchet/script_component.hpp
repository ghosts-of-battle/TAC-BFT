#define COMPONENT hatchet
#define COMPONENT_BEAUTIFIED Hatchet H-60
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_HATCHET
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_HATCHET
    #define DEBUG_SETTINGS DEBUG_SETTINGS_HATCHET
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"
#include "\z\tacbft\addons\flight\shared.inc.hpp"

// HATCHET'S NAMES, read off its public source: main (2026-12-13) and v0.7.10.
// Between the two it renamed everything the bridge uses and changed nothing else:
// [prefix, helicopter class, inbox variable, picked-message variable]. Newest
// first: the new version keeps the old function names as well.
#define VERSIONS [ \
    ["hct_h60", "hct_H60_base", "hct_jvmf_messages", "hct_jvmf_selected_idx"], \
    ["vtx_uh60", "vtx_H60_base", "vtx_jvmf_messages", "vtx_jvmf_selected_idx"] \
]
// What the bridge calls; one of them missing and it stays off (FUNC(detect)).
#define FN_RECEIVE "_jvmf_fnc_receiveMessage"
#define FN_ADVISORY "_cas_fnc_registerCautionAdvisory"
#define FN_WAYPOINT_ADD "_fms_fnc_addWaypoint"
#define FN_WAYPOINT_HAS "_fms_fnc_hasWaypoint"
#define FN_WAYPOINT_SELECT "_fms_fnc_selectWaypoint"
#define FN_CAMERA "_flir_fnc_syncPilotCamera"
#define FN_NEEDED [FN_RECEIVE, FN_ADVISORY, FN_WAYPOINT_ADD, FN_WAYPOINT_HAS, FN_WAYPOINT_SELECT, FN_CAMERA]
#define EVENT_REPLY "_jvmf_replySent"
#define EVENT_MESSAGE "_jvmf_messageSent"
#define VAR_CAMERA "_flir_controllable"

// A COCKPIT MESSAGE: its types, its ten lines, and how much of a line the page
// shows. The inbox page has room for ten messages.
#define JVMF_TEXT 0
#define JVMF_POSITION 2
#define JVMF_LINES 10
#define JVMF_WIDTH 34
#define JVMF_INBOX 10
#define JVMF_SENT "SENT"
#define JVMF_WAYPOINT_ID "XMIT WAYPT"
// The bridge's own message ids start with this.
#define ID_PREFIX "TACBFT/"
// The pilot's answers as reply cards: [word, card, its lines]. Any other, or one
// the thread does not take, goes as text.
#define ANSWERS [["ACK", "roger", []], ["WILCO", "wilco", []], ["CANTCO", "cantco", [["Reason.A", "Said in the cockpit"]]]]
#define TITLE_LINE "Line "

// What crosses into the cockpit (the setting).
#define CROSS_TASKS "tasks"
#define CROSS_ALL "all"

// The seats with the cockpit's screens: the pilot's and the copilot's.
#define COPILOT_TURRET [0]
#define COCKPIT_TAG "JVMF"

// The watch (FUNC(tick)), s, and how long a fed target outlives its interval.
#define TICK 1
#define FEED_MIN 1
#define FEED_MAX 10
#define FEED_MARGIN 1
// The laser spot is shared again when it has moved this far, m.
#define LASER_MOVED 5
#define LASER_MARKER "mil_destroy"
#define LASER_LAYER "sensor"

// A track's fields and the kinds the cockpit map is given (tacbft_bft TRACK_*, KIND_*).
#define REC_ID 0
#define REC_POS 3
#define REC_TYPE 7
#define REC_OBJECT 8
#define REC_SOURCE 10
#define KINDS_FRIENDLY ["squad", "friendly", "friendlyAir"]
#define KIND_ENEMY "hostile"
#define SOURCE_REPORTED "person"
#define STATE_LIVE "live"
#define LINK_DENIED "red"

// tacbft_common's alerts: [source, text, grid, severity, until].
#define ALERT_TIC "TIC"
#define PRIORITY_FLASH "high"

// A waypoint the pilot transmits becomes this mark.
#define LZ_MARKER "iconcasilz"
#define LZ_COLOUR "Default"
#define RADIAL_KIND_TRACK "track"
#define NOTE_TITLE "COCKPIT"
