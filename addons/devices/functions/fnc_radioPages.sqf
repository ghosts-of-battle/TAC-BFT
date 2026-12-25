#include "script_component.hpp"
/*
 * Author: YonV
 * How many pages the walking view's radio rows have: the longest row's chips,
 * RADIO_OVERLAY_CHIPS a page (FUNC(netChannels)).
 *
 * Arguments:
 * 0: The rows, FUNC(netChannels)'s; read when left out <ARRAY> (optional)
 *
 * Return Value:
 * Pages, 0 with no radio rows <NUMBER>
 *
 * Example:
 * [] call tacbft_devices_fnc_radioPages
 *
 * Public: No
 */

params [["_rows", nil, [[]]]];

if (isNil "_rows") then {_rows = [] call FUNC(netChannels)};
private _most = 0;
{_most = _most max count (_x # 2)} forEach _rows;
ceil (_most / RADIO_OVERLAY_CHIPS)
