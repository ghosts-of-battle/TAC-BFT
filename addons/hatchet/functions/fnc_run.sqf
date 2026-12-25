#include "script_component.hpp"
/*
 * Author: YonV
 * Calls one of Hatchet's functions (FN_NEEDED) by the name the loaded version has.
 *
 * Arguments:
 * 0: Its name without the prefix <STRING>
 * 1: Its arguments <ARRAY>
 *
 * Return Value:
 * What it returns, nil when it returns nothing <ANY>
 *
 * Example:
 * ["_fms_fnc_hasWaypoint", ["BFT 034127"]] call tacbft_hatchet_fnc_run
 *
 * Public: No
 */

params [["_name", "", [""]], ["_arguments", [], [[]]]];

_arguments call (missionNamespace getVariable [GVAR(prefix) + _name, {}])
