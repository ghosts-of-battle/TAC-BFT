#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// The range tables worked out, per gun type and magazines (FUNC(table)), and
// the picked charge.
GVAR(tables) = createHashMap;
GVAR(charge) = 0;

ADDON = true;
