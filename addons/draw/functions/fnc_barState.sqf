#include "script_component.hpp"
/*
 * Author: YonV
 * The bar's state, kept while the tablet is open (FUNC(barReset) fills it):
 * the DRAW tool, the presses so far, the open tab, the picked icon (and its
 * unit type and side) or graphic, colour, size, width, direction, text, channel, tag, fill,
 * dashed, the marker information, and the item being changed.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * State <HASHMAP>
 *
 * Example:
 * ([] call tacbft_draw_fnc_barState) get "tool"
 *
 * Public: No
 */

private _state = uiNamespace getVariable [QGVAR(state), createHashMap];
if (count _state isEqualTo 0) then {
    _state = [] call FUNC(barReset);
};
_state
