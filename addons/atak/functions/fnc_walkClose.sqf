#include "script_component.hpp"
/*
 * Author: YonV
 * Cuts the ATAK's walking view, and takes its notification place back the
 * one time it goes (the devices' tick publishes its own when its view comes up).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_atak_fnc_walkClose
 *
 * Public: No
 */

if (isNull (uiNamespace getVariable [QGVAR(walkDisplay), displayNull])) exitWith {};
WALK_LAYER cutText ["", "PLAIN"];
WALK_TOP_LAYER cutText ["", "PLAIN"];
uiNamespace setVariable [QGVAR(walkTopDisplay), displayNull];
uiNamespace setVariable [QGVAR(walkDisplay), displayNull];
GVAR(walkKey) = "";
if (isNull (uiNamespace getVariable [QGVAR(screen), displayNull])) then {
    missionNamespace setVariable [QEGVAR(devices,notifyRect), []];
};
