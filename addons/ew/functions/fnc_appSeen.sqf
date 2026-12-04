#include "script_component.hpp"
/*
 * Author: YonV
 * Client: what a TAC//EW draw is OF - his slice, the tab, the map layer
 * switch, the live alerts OVERVIEW lists and the stepped air picture RADAR
 * shows (FUNC(radarKey)) - so FUNC(app)'s loop redraws only on a change. One
 * function, so the draw and the loop build the key the same way.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The key <STRING>
 *
 * Example:
 * [] call tacbft_ew_fnc_appSeen
 *
 * Public: No
 */

str [
    GVAR(mine), GVAR(tab), GVAR(mapLayer),
    (missionNamespace getVariable [QEGVAR(common,alerts), []]) select {(_x param [4, 0]) > CBA_missionTime},
    [] call FUNC(radarKey)
]
