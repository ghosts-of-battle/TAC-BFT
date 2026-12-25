#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// Which of a tasking's points is steered to, thread id to its place in
// tacbft_flight_fnc_points.
GVAR(steerAt) = createHashMap;

ADDON = true;
