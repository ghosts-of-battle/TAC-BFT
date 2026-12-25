#define COMPONENT common
#include "\z\tacbft\addons\main\script_mod.hpp"

#include "\a3\ui_f\hpp\defineCommonGrids.inc"
#include "\a3\ui_f\hpp\defineResincl.inc"
#include "\a3\ui_f\hpp\defineResinclDesign.inc"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_COMMON
    #define DEBUG_MODE_FULL
#endif
    #ifdef DEBUG_SETTINGS_COMMON
    #define DEBUG_SETTINGS DEBUG_SETTINGS_COMMON
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

// Admin chat-command prefix. Seven characters - fnc_debugCommand slices on it.
#define DEBUG_PREFIX "#tacbft "

// Who sent a request (FUNC(sender), FUNC(senderIsAdmin), FUNC(adminCheck)):
// the server is always machine 2; `admin` answers 2 for a #login'd admin.
#define SERVER_OWNER     2
#define ADMIN_LOGGED_IN  2
// How long a client waits for #login / #logout to take before asking again.
#define ADMIN_LOGIN_WAIT 5
// How often the server sets the admin flags again (s): Zeus is an admin
// (user, 2026-12-20), and Zeus can be given or taken at any time.
#define ADMIN_FLAGS_PERIOD 5
// The admin lists the CBA settings give (FUNC(adminsLoad)): their source's name,
// what may stand between two Steam ids, and what one looks like.
#define ADMINS_CBA "cba"
// The admin panel's own source, TEMP ADMIN grants (tacbft_app_adminpanel_fnc_srvAct):
// not a listed admin for the code box (FUNC(adminCheck), strict).
#define ADMIN_SOURCE_GRANTS "grants"
// A Zeus the admin panel's ZEUS button made carries this flag (true): it does not
// make its holder an admin, and goes once he is not one (FUNC(adminFlags)).
#define PANEL_ZEUS QEGVAR(app_adminpanel,own)
#define ADMIN_ID_BREAKS ", ;""'[]"
#define STEAM_ID_PATTERN "7656[0-9]{13}"
// The tick timings are written to the RPT this often, seconds (FUNC(perfReport)).
#define PERF_REPORT_S    60
// How often the radio plan looks for a new radio, s (FUNC(radioPlanRun)).
#define RADIO_PLAN_S 2

// How many alerts a device keeps. Enough to answer "what was that?"
// after a busy few minutes, not a mission log.
#define ALERT_KEEP 12

// An artillery team is a squad whose ORBAT kind (its map icon, on the group as
// tacbft_bft_type) is one of these (fnc_artyGroups; user, 2026-10-25).
#define ARTY_KIND_VAR "tacbft_bft_type"
#define ARTY_KINDS ["art", "mortar"]

// The net row's voice systems (FUNC(netSystem), FUNC(netState); docs/PORT.md P6).
#define NET_SYSTEM_VOICE "voice"
#define NET_SYSTEM_ACRE "acre"
#define NET_SYSTEM_TFAR "tfar"
// Two voice mods loaded: the notice (XEH_postInit).
#define VOICE_CLASH_TITLE "VOICE"
#define VOICE_CLASH_TEXT "More than one voice mod is loaded (%1). Load one."
// A radio row from ACRE or TFAR. The suite voice has its own kinds.
#define NET_KIND_RADIO "radio"
// Heard in person, not on a radio (FUNC(netTalkers)), and how far TFAR's voice
// carries at its loudest, metres (TFAR_VOLUME_YELLING).
#define NET_KIND_DIRECT "direct"
#define TFAR_VOICE_RANGE 60
#define NET_EAR_LEFT "L"
#define NET_EAR_BOTH "B"
#define NET_EAR_RIGHT "R"
// THE RADIO ROWS (user, 2026-12-20: "a second chip row if there is a second
// radio, 3rd if 3 radios"): at most this many radios carried, each a row
// (FUNC(netRadios)). TFAR's kinds; an ACRE radio's kind is its base class.
#define RADIO_ROWS_MAX 3
#define RADIO_KIND_SR "SR"
#define RADIO_KIND_LR "LR"
// The radio's short name on its row: at most this many characters of its class
// after these prefixes (PRC152, RF7800, RT1523, PRC343; FUNC(radioShort)). A
// vehicle's TFAR radio is VEH.
#define RADIO_SHORT_MAX 6
#define RADIO_SHORT_VEHICLE "VEH"
#define RADIO_SHORT_PREFIXES ["TFAR_", "ACRE_", "AN"]
// THE RADIO SET-UP (the mission's tac\bft\radio.hpp, description.ext
// CfgTacbftRadio; docs/new/SETTINGS_CONFIG.md "radio.hpp"): class Default,
// what every player gets at start, and class Presaves, any number, each a name
// and a complete channel layout he applies on the RADIO app (FUNC(radioPlan)).
// A line per radio. The mod's own (CfgTacbftRadio.hpp) fills what the mission
// leaves out. No groups, no radios given.
#define CFG_TACBFT_RADIO "CfgTacbftRadio"
#define RADIO_CFG_DEFAULT "Default"
#define RADIO_CFG_PRESAVES "Presaves"
#define RADIO_CFG_NAME "name"
// The lines each radio mod reads: [the line's key, the radios it sets (TFAR's
// kinds, ACRE's base classes), its number is the radio's channel (the PRC-343,
// whose frequencies are fixed) rather than a frequency]. Only the loaded mod's.
#define RADIO_LINES_TFAR [["tfarSr", [RADIO_KIND_SR], false], ["tfarLr", [RADIO_KIND_LR], false]]
#define RADIO_LINES_ACRE [["acre343", ["ACRE_PRC343"], true], ["acre152", ["ACRE_PRC152", "ACRE_PRC148"], false], ["acre117", ["ACRE_PRC117F"], false]]
// A line: a comma between channels; in each the last word is the number, the
// rest the name (FUNC(radioLine)).
#define RADIO_LINE_SEP ","
#define RADIO_LINE_WORD " "
#define RADIO_LINE_BAD "radio.hpp: '%1' ends in no number - skipped"
// A presave name that is "default" or another presave's (FUNC(radioPlan)).
#define RADIO_PRESAVE_TAKEN "radio.hpp: presave name '%1' is taken (default or another presave) - skipped"
// The default, first of FUNC(radioPlan)'s entries: what his radios have until a
// presave is applied. A presave may not be named default.
#define RADIO_BASE_ID "default"
#define RADIO_BASE_NAME "DEFAULT"
#define RADIO_LAYOUT_TITLE "RADIO"
#define RADIO_LAYOUT_SET "Presave %1 set on your radios."
// A mission maker's init line naming a presave radio.hpp does not have (FUNC(radioPresaveSet)).
#define RADIO_LAYOUT_UNKNOWN "radioPresaveSet: no presave named %1 (the mission's tac\bft\radio.hpp)"
// TFAR row ids, and the value GVAR(netTx) holds while that radio transmits.
#define NET_TFAR_SW "tfar:sw:"
#define NET_TFAR_LR "tfar:lr:"
// TFAR's tangent event radio types (0 SW, 1 LR, 2 underwater).
#define TFAR_TANGENT_SW 0
#define TFAR_TANGENT_LR 1
// TFAR's LR radio is [object, qualifier].
#define TFAR_LR_RADIO_PARTS 2
// PLACED MARKS ZOOMED OUT (FUNC(markScale)): full size up to this map scale,
// then smaller with the map, never under this share.
#define MARK_FULL_SCALE 0.1
#define MARK_MIN_K 0.25
