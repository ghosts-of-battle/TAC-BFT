#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// The watch: down, held (goes on release) or kept (stays until pressed again).
GVAR(state) = STATE_DOWN;
GVAR(downAt) = 0;
GVAR(swallowUp) = false;
GVAR(pfh) = -1;
GVAR(ctrls) = createHashMap;
GVAR(geom) = [];
GVAR(content) = [];
GVAR(fade) = -1;

// Screens: the one shown, the last one chosen by hand, and the auto screen
// raised by itself with the screen it will hand back to.
GVAR(screen) = SCREEN_TIME;
GVAR(lastScreen) = SCREEN_TIME;
GVAR(autoActive) = "";
GVAR(autoFrom) = "";
GVAR(autoSeen) = createHashMap;
GVAR(pinned) = false;

// F1 options. OPTION_SETTING follows the player's setting.
GVAR(zulu) = true;
GVAR(rangeIndex) = OPTION_SETTING;
GVAR(haloAlt) = OPTION_SETTING;
GVAR(diveUnits) = OPTION_SETTING;
GVAR(navIndex) = 0;
// F4: flips the backlight from what the setting says.
GVAR(lightFlip) = false;
GVAR(diveSince) = -1;
GVAR(haloFrom) = -1;

ADDON = true;
