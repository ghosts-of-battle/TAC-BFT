#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// Server: the MCS workstations registered as EW emitters, id -> container
// (FUNC(emitters)).
GVAR(emitters) = createHashMap;

// Client: the last air picture and when it was read (FUNC(picture)).
GVAR(picture) = [[], [], []];
GVAR(pictureAt) = -1;

// MCS's own command post draw, compiled from its file on first use
// (FUNC(cpDrawMap), CfgFunctions.hpp).
GVAR(cpDrawOrig) = nil;

ADDON = true;
