#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// The picked measure's id and what FILTER is on (an index into FILTERS).
GVAR(picked) = "";
GVAR(filterAt) = 0;

ADDON = true;
