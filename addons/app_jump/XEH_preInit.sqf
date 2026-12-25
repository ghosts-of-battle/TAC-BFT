#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// The light the page last drew (FUNC(watch)).
GVAR(drawn) = LIGHT_OFF;
// The server's lit aircraft (FUNC(srvLight), FUNC(srvTick)).
GVAR(lit) = [];

ADDON = true;
