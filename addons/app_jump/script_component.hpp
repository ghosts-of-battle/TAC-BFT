#define COMPONENT app_jump
#define COMPONENT_BEAUTIFIED Jump
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_JUMP
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_JUMP
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_JUMP
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"

// THE APP (user, 2026-12-24: "Jumpmaster should be all aircraft crew and ...
// leaders"; "if they say yes, it turns into a red light, green light app").
#define APP_ID "jump"
#define APP_TITLE "JUMP"
#define APP_W 0.3
#define APP_H 0.34
// tacbft_tacpad_fnc_radialSeat's answer for a crew seat of an aircraft.
#define SEAT_AIR "air"
#define SERVER_OWNER 2

#define JUMP_TICK 1

// THE LIGHT, one per aircraft, the server's (FUNC(srvLight)): off, red or
// green, on the aircraft's variable for everyone aboard - shown on the JUMP
// page and told by a popup, no light in the aircraft (user, 2026-12-24: "for
// now, it will just be a screen notification"). RED is a warning,
// the presser picks how long (user, 2026-12-24: "a 30-second warning or
// 60-second warning, whatever they decide"); GREEN is go.
#define LIGHT_OFF ""
#define LIGHT_RED "red"
#define LIGHT_GREEN "green"
#define RED_SECONDS [60, 30]
#define RED_TITLE "RED LIGHT"
#define RED_TEXT "%1 SECONDS"
#define GREEN_TITLE "GREEN LIGHT"
#define GREEN_TEXT "GO"
// The popups' colour: a warning is the caution colour, go is done (red is for
// failures only).
#define RED_NOTE SWATCH_YELLOW
#define GREEN_NOTE SWATCH_GREEN

// The page (FUNC(app)).
#define WORD_LIGHT "LIGHT"
#define WORD_OFF "OFF"
#define WORD_RED "RED"
#define WORD_GREEN "GREEN"
#define WORD_RED_KEY "RED %1"
#define WORD_GREEN_KEY "GREEN"
#define WORD_NO_AIRCRAFT "NOT IN AN AIRCRAFT"
#define KEY_H_K 2
