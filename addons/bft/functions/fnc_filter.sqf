#include "script_component.hpp"
/*
 * Author: YonV
 * One of SETTINGS > BFT's filters (DESIGN_BFT_UI.md section 11), from the
 * profile: friendly (all / squad only / none), enemy (all / none), groups (each
 * man / one icon), range (all / nearby) and maxAge (minutes, 0 any).
 *
 * Arguments:
 * 0: Filter: "friendly", "enemy", "groups", "range" or "maxAge" <STRING>
 *
 * Return Value:
 * Value <NUMBER>
 *
 * Example:
 * ["friendly"] call tacbft_bft_fnc_filter
 *
 * Public: Yes
 */

params [["_key", "", [""]]];

private _defaults = createHashMapFromArray [
    [FILTER_FRIENDLY, FRIENDLY_ALL],
    [FILTER_ENEMY, ENEMY_ALL],
    [FILTER_MAX_AGE, 0],
    [FILTER_GROUPS, GROUPS_EACH],
    [FILTER_RANGE, RANGE_ALL]
];
GVAR(filters) getOrDefault [_key, _defaults getOrDefault [_key, 0]]
