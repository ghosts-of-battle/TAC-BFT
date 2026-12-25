#include "script_component.hpp"
/*
 * Author: YonV
 * The walking SQUAD page's own keys (DESIGN_OS.md 7.1 / 7.3: filters all /
 * squad / platoon; tacbft_devices_pageKeys): Shift + UP and DOWN step the filter
 * back and on, round, each hinted with the filter it goes to.
 *
 * Arguments:
 * 0: Walking-view slot (unused: one filter for both devices) <NUMBER>
 *
 * Return Value:
 * The page's keys, [[key, hint word, code], ...] <ARRAY>
 *
 * Example:
 * [0] call tacbft_app_squad_fnc_pageKeys
 *
 * Public: No
 */

private _count = count VIEW_FILTERS;
private _at = GVAR(pageFilter);
[
    [VIEW_KEY_BACK, (VIEW_FILTERS select ((_at - 1 + _count) mod _count)) # 1, {
        GVAR(pageFilter) = (GVAR(pageFilter) - 1 + count VIEW_FILTERS) mod (count VIEW_FILTERS);
    }],
    [VIEW_KEY_NEXT, (VIEW_FILTERS select ((_at + 1) mod _count)) # 1, {
        GVAR(pageFilter) = (GVAR(pageFilter) + 1) mod (count VIEW_FILTERS);
    }]
]
