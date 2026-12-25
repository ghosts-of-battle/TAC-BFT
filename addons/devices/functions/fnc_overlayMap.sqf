#include "script_component.hpp"
/*
 * Author: YonV
 * The walking view's map, shown or hidden. It is the paper map in every
 * colour scheme: a dark map for the night schemes hid the terrain (user,
 * 2026-12-04) and was removed.
 *
 * Arguments:
 * 0: The walking view's display <DISPLAY>
 * 1: Shown - false while an app covers the map <BOOL> (optional, default true)
 *
 * Return Value:
 * The map <CONTROL>
 *
 * Example:
 * [_display] call tacbft_devices_fnc_overlayMap
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_shown", true, [true]]];

private _map = _display displayCtrl IDC_OVERLAY_MAP;
if (ctrlShown _map isNotEqualTo _shown) then {_map ctrlShow _shown};
_map
