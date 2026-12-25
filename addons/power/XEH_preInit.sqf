#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// The device items with a battery, read once from config (FUNC(classes)).
([] call FUNC(classes)) params ["_all", "_atak"];
GVAR(classes) = _all;
GVAR(atakClasses) = _atak;

GVAR(charging) = false;
GVAR(chargePfh) = -1;
GVAR(chargeStart) = [];
GVAR(tickLast) = 0;

ADDON = true;
