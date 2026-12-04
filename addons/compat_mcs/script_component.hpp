#define COMPONENT compat_mcs
#define COMPONENT_BEAUTIFIED Compat MCS
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_COMPAT_MCS
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_COMPAT_MCS
    #define DEBUG_SETTINGS DEBUG_SETTINGS_COMPAT_MCS
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

// The tacpad's host macros (HOST_DISPLAY, IDC_HOST_MAP) for the map layer.
#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// ------------------------------------------------------------------ ticks ---
// The server pass (FUNC(serverTick)): emitters, frequencies, ACM shelves.
#define SERVER_TICK_S       1
// The client pass that hangs the map layer on new map controls (FUNC(mapHook)).
#define CLIENT_TICK_S       1
// How long one reading of the air picture (FUNC(picture)) is kept.
#define PICTURE_CACHE_S     1

// The vanilla map: display 12, control 51.
#define MAP_DISPLAY         12
#define MAP_CONTROL         51

// --------------------------------------------------------- MCS's own words ---
// MCS's jam states on a drone (mcs_jamState; the EW Drone Jammer's
// EWDJ_jamState) and its friend-or-foe answers (mcs_fnc_droneIff).
#define JAM_FREE            ""
#define JAM_SOFT            "soft"
#define JAM_HARD            "hard"
#define IFF_FRIEND          "friend"
#define IFF_HOSTILE         "hostile"
#define IFF_UNKNOWN         "unknown"

// One entry of mcs_netPublic (mcs_fnc_serverTick):
// [net, callsign, container, workstation, on, emitting, broadband, [MHz], mode, 0]
#define NET_I_NET           0
#define NET_I_CALLSIGN      1
#define NET_I_CONTAINER     2
#define NET_I_WS            3
#define NET_I_EMIT          5

// The command post's class (Land_MCS_CommandPost_F) and the mast icon MCS
// ships, drawn on our maps for its masts.
#define CLASS_CP            "Land_MCS_CommandPost_F"
#define ICON_MAST           "\mcs\ew\data\ui\mcs_ui_ic_mast_ca.paa"
// MCS's own file behind mcs_fnc_cpDrawMap, run by FUNC(cpDrawMap).
#define FILE_CP_DRAW        "\mcs\ew\functions\cp\fn_cpdrawmap.sqf"

// ----------------------------------------------------------- EW (tacbft_ew) ---
// A transmitting MCS workstation is an EW emitter (tacbft_ew_fnc_addEmitter)
// on the drone video band. MCS gives its jammers no power figure; this is the
// EW addon's own site figure (SITE_TX_DBM, 47 dBm = 50 W), so ES hears it as
// it hears a jammer site.
#define EMITTER_BANDS       ["VIDEO"]
#define EMITTER_DBM         47
#define EMITTER_INTENT      "jam"
#define EMITTER_ID          "mcs_%1_%2"
#define VIDEO_BAND          "VIDEO"

// ------------------------------------------------------------------- ACM ---
// The medical container's "Medical Supplies" value our mcs_acm patch adds
// (MCS's own: 0 standard, 1 ACE + KAT, 2 empty). MCS fills value 3 as
// standard (the ACE crates); FUNC(acmFill) adds ACM's crates on top.
#define ACM_SUPPLY_VALUE    3
#define ACM_FRONT_CRATES    ["ACM_MedicalSupplyCrate_Advanced"]
#define ACM_REAR_CRATES     ["ACM_MedicalSupplyCrate_Basic", "ACM_CBRN_SupplyCrate"]

// ------------------------------------------------------------- map layer ---
#define MAP_ICON_PX         22
#define MAP_TEXT_SIZE       0.04
#define MAP_RING_ALPHA      0.8
#define MAP_FILL_ALPHA      0.07
#define MAP_BLINK_S         1
#define MAP_BLINK_ON        0.6
#define MAP_JAM_RING_M      60
#define MAP_FONT            "RobotoCondensed"
#define MAP_FILL_TEXTURE    "#(argb,8,8,3)color(1,1,1,1)"
