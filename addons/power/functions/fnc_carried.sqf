#include "script_component.hpp"
/*
 * Author: YonV
 * The device items with a battery the player carries: the GPS slot, the
 * uniform, the vest or the backpack. Each class once.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Device classes <ARRAY>
 *
 * Example:
 * private _carried = [] call tacbft_power_fnc_carried
 *
 * Public: No
 */

if (isNull player) exitWith {[]};
private _all = (assignedItems player) + (items player);
GVAR(classes) select {_x in _all}
