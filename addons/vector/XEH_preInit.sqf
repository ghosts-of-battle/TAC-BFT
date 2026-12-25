#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// Each target marker's name carries a running number, and the in-world names
// wait here until they run out (FUNC(show3DMarker)).
GVAR(markerIndex) = 0;
GVAR(marker3DQueue) = [];

ADDON = true;
