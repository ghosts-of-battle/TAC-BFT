#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

#include "initSettings.inc.sqf"

// Which squads the platoon view has open, groupId to bool. A squad not in here
// answers its default - the leader's own open, the rest folded - so the map is
// only ever what somebody actually toggled.
GVAR(platoonOpen) = createHashMap;

// The walking page's filter, an index into VIEW_FILTERS (FUNC(pageKeys)).
GVAR(pageFilter) = 0;

// MY STATUS's note as typed, sent or not (FUNC(status)).
GVAR(noteDraft) = "";

ADDON = true;
