#include "script_component.hpp"
/*
 * Author: YonV
 * A double-click on the bar's map: on one's own item it loads into the bar to
 * be changed (FUNC(barLoad)); elsewhere it is MARKER's press. Handled here so
 * the MARK card does not open over the bar.
 *
 * Arguments:
 * Map MouseButtonDblClick: [control, button, x, y, shift, ctrl, alt] <ARRAY>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonDblClick", {_this call tacbft_draw_fnc_dblClick}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my"];

if (_button isNotEqualTo MOUSE_LEFT || !([] call FUNC(barActive))) exitWith {false};
private _item = [_map, [_mx, _my]] call FUNC(hit);
if (count _item > 0) exitWith {
    ([] call FUNC(barState)) set ["drag", false];
    [_item] call FUNC(barLoad);
    true
};
true
