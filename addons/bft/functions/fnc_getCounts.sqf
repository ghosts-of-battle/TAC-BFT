#include "script_component.hpp"
/*
 * Author: YonV
 * The BFT tile's value: live and stale tracks (DESIGN_BFT_UI.md section 5).
 * Runways and helipads are not tracks and are not counted.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [live, stale] <ARRAY>
 *
 * Example:
 * ([] call tacbft_bft_fnc_getCounts) params ["_live", "_stale"]
 *
 * Public: Yes
 */

private _live = 0;
private _stale = 0;
{
    if (((_x select 0) select TRACK_KIND) in KINDS_TERRAIN) then {continue};
    if ((_x select 1) isEqualTo STATE_STALE) then {_stale = _stale + 1} else {_live = _live + 1};
} forEach ([] call FUNC(getTracks));
[_live, _stale]
