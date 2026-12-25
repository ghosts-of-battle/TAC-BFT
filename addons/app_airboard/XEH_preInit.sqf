#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// The picked aircraft, and what SORT and SHOW are on (indices into SORTS, SHOWS).
GVAR(picked) = objNull;
GVAR(sortAt) = 0;
GVAR(showAt) = 0;

ADDON = true;
