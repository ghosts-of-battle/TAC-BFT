#define COMPONENT vector
#define COMPONENT_BEAUTIFIED Vector
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_VECTOR
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_VECTOR
    #define DEBUG_SETTINGS DEBUG_SETTINGS_VECTOR
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

// The server's machine, for remoteExec to it (review R1).
#define SERVER_OWNER 2

// The Vector designators, their reach (the raycast's 5 km, the weapon's
// maxRange) and the slack the server allows past it for the eye-to-camera
// offset when it checks a marked point.
#define VECTOR_DESIGNATORS [QGVAR(Vector_Designator), QGVAR(Vector_Designator_NVG)]
#define VECTOR_RANGE 5000
#define VECTOR_RANGE_SLACK 50

// Aiming again within this many metres of the personal waypoint clears it.
#define WAYPOINT_TOGGLE_RANGE 15
// The in-world name sits this far above the marked point (m), in the shared
// Draw3D icon's size and text size.
#define MARKER3D_LIFT 1.5
#define MARKER3D_ICON "\A3\ui_f\data\map\markers\military\dot_CA.paa"
#define MARKER3D_ICON_SIZE 0.7
#define MARKER3D_TEXT_SIZE 0.035
#define MARKER3D_FONT "PuristaMedium"
#define MARKER3D_SHADOW 2
// Notification colours: placed (green), cleared (amber), nothing in view (red,
// a failure).
#define VECTOR_NOTE_OK [0.4, 0.702, 0.4, 1]
#define VECTOR_NOTE_CLEARED [0.871, 0.361, 0.188, 1]
#define VECTOR_NOTE_FAIL [0.831, 0.267, 0.267, 1]
// The shared target marker's server settings (initSettings.inc.sqf): the default
// seconds its name shows in the world, and the most seconds for that and for
// how long it stays on the map.
#define MARKER3D_DURATION_DEFAULT 120
#define MARKER3D_DURATION_MAX 600
#define MARKER_DURATION_MAX 1800
// Bearings print with three digits.
#define BEARING_DIGITS 3
// Default keys: Ctrl+Shift+M (target marker), Ctrl+Shift+T (waypoint).
#define KEY_M 50
#define KEY_T 20
