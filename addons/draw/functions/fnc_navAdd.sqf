#include "script_component.hpp"
/*
 * Author: YonV
 * Adds a point to the end of the nav route (user, 2026-12-13: "add additional
 * points"); the first one starts nav. At most NAV_POINTS_MAX.
 *
 * Arguments:
 * 0: A unit, followed live, or a point [x, y] <OBJECT, ARRAY>
 *
 * Return Value:
 * Added <BOOL>
 *
 * Example:
 * [_pos] call tacbft_draw_fnc_navAdd
 *
 * Public: Yes
 */

params [["_target", [], [objNull, []]]];

if (_target isEqualTo [] || {_target isEqualTo objNull}) exitWith {false};
if (count GVAR(navRoute) >= NAV_POINTS_MAX) exitWith {
    [NAV_TITLE, format [NAV_FULL, NAV_POINTS_MAX], NOTE_WARN] call EFUNC(notify,notify);
    false
};
[GVAR(navRoute) + [_target]] call FUNC(navStore);
true
