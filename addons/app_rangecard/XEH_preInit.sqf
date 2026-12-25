#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// The cards worked out, by weapon, ammo, zero and bore height (FUNC(card)).
GVAR(cards) = createHashMap;

ADDON = true;
