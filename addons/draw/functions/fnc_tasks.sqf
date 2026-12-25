#include "script_component.hpp"
/*
 * Author: YonV
 * The task graphics (CfgTacbftTaskShapes), read once.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * id -> [tab, name, kind, parts, hostile parts] <HASHMAP>
 *
 * Example:
 * ([] call tacbft_draw_fnc_tasks) get "seize"
 *
 * Public: No
 */

if (!isNil QGVAR(taskCache)) exitWith {GVAR(taskCache)};

GVAR(taskCache) = createHashMap;
{
    GVAR(taskCache) set [configName _x, [
        getText (_x >> "tab"),
        getText (_x >> "name"),
        getText (_x >> "kind"),
        getArray (_x >> "parts"),
        getArray (_x >> "hostile")
    ]];
} forEach ("true" configClasses (configFile >> CFG_TASKS));
GVAR(taskCache)
