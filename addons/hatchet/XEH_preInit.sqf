#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// The Hatchet version found (VERSIONS), "" for none: the bridge is off.
GVAR(prefix) = "";
GVAR(base) = "";
GVAR(inbox) = "";
GVAR(selected) = "";

// The messages already in the cockpit, and each cockpit message's thread.
GVAR(given) = createHashMap;
GVAR(threads) = createHashMap;
// The aircraft whose cockpit the player is in, what its map page was last given,
// and when it is next.
GVAR(flying) = objNull;
GVAR(fed) = [];
GVAR(feedAt) = 0;
// Until when the newest TIC alert seen runs (FUNC(tick)).
GVAR(ticUntil) = 0;

ADDON = true;
