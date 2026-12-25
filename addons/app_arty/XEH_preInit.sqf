#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// ARTY (FUNC(app)): the target the calculator solves for (ASL, [] none)
// and the counter-battery radar's last fix sent to this player's team
// ([pos, mission time, what], [] none).
GVAR(artyTarget) = [];
GVAR(artyFix) = [];
// RANGE TABLES: the tables worked out, per gun type and magazines
// (FUNC(table)), and the picked charge.
GVAR(tables) = createHashMap;
GVAR(charge) = 0;

ADDON = true;
