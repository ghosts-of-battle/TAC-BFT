#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// Where the ADMINS list stood.
GVAR(listScroll) = 0;

// SETTINGS > ADMIN > ADMINS, drawn by FUNC(page), for admins only (the
// server's admin flag).
EGVAR(tacpad_apps,settingsSections) pushBack [
    PAGE_ID_ADMINS, "ADMINS", {[]},
    {_this call FUNC(page)},
    {(player getVariable [QEGVAR(common,isAdmin), false]) isEqualTo true}
];

ADDON = true;
