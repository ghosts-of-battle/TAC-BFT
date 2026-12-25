#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// WHICH MEDICAL SYSTEM - ACE alone, KAT or ACM (FUNC(system)). GVAR(ace) is
// any of the three: KAT and ACM both run on ACE medical.
GVAR(system) = [] call FUNC(system);
GVAR(ace) = GVAR(system) isNotEqualTo SYS_NONE;

GVAR(patient) = objNull;
GVAR(keepPatient) = false;

GVAR(pfh) = -1;

GVAR(mistSent) = createHashMap;

ADDON = true;
