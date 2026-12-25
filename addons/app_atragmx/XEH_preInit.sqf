#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// What was typed: range m, wind m/s, wind o'clock, target m/s (FUNC(app)).
GVAR(inputs) = +INPUTS_DEFAULT;

ADDON = true;
