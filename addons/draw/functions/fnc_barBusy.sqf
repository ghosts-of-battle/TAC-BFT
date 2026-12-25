#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a press on the map belongs to the bar rather than to the BFT's icon
 * menus (tacbft_bft_fnc_mapClick): a DRAW tool other than MARKER, an axis or
 * a graphic being placed, or an item being dragged.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Busy <BOOL>
 *
 * Example:
 * [] call tacbft_draw_fnc_barBusy
 *
 * Public: Yes
 */

if !([] call FUNC(barActive)) exitWith {false};
private _state = [] call FUNC(barState);
(_state get "tool") isNotEqualTo TOOL_MARKER
    || {(_state get "axis") isNotEqualTo ""}
    || {(_state get "task") isNotEqualTo ""}
    || {_state getOrDefault ["drag", false]}
