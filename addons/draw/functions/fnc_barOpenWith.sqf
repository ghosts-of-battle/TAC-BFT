#include "script_component.hpp"
/*
 * Author: YonV
 * Opens the bar on an item from the radial menu (docs/new/PLAN_ATAK_STYLE.md
 * steps 2 and 17): EDIT and CONTROL on a drawing, ADD MEASURE HERE on a point
 * (a new marker there, not yet placed: CONTROL at the bar's top, then PLACE).
 * When the bar is not up, QGVAR(barWanted) asks the host for it - MAP FIRST
 * opens its DRAW flyout (tacbft_devices) - and the item is loaded a frame
 * later, with the bar there.
 *
 * Arguments:
 * 0: Item, as placed, or a new one with id "" <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_item] call tacbft_draw_fnc_barOpenWith
 *
 * Public: No
 */

params [["_item", createHashMap, [createHashMap]]];

if (count _item == 0) exitWith {};
if !([] call FUNC(barActive)) then {[QGVAR(barWanted), []] call CBA_fnc_localEvent};
[{
    if !([] call FUNC(barActive)) exitWith {};
    [_this] call FUNC(barLoad);
    [] call FUNC(barRedraw);
}, _item] call CBA_fnc_execNextFrame;
