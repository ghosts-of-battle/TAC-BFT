#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// The launches at this player's aircraft, newest last:
// [id, bearing, what, where the aircraft was, when, the clock then].
GVAR(launches) = [];
// The picked row's id, and what RANGE and SHOW are on.
GVAR(picked) = "";
GVAR(rangeAt) = RANGE_START;
GVAR(showAt) = 0;

ADDON = true;
