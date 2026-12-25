#include "script_component.hpp"
/*
 * Author: YonV
 * What a DROP MARK button can be (the settings mark1 to mark8): every unit type
 * on every side, then the points (QUICK_POINTS).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * 0: Values <ARRAY of STRING>
 * 1: Names <ARRAY of STRING>
 *
 * Example:
 * ([] call tacbft_draw_fnc_quickChoices) params ["_values", "_names"]
 *
 * Public: No
 */

private _values = [];
private _names = [];
{
    _x params ["_side", "_sideName"];
    {
        _values pushBack format ["%1:%2", _side, _x # 0];
        _names pushBack format ["%1 %2", _sideName, _x # 1];
    } forEach UNIT_TYPES;
} forEach SIDES;
{
    _values pushBack format ["%1:%2", QUICK_POINT, _x # 0];
    _names pushBack (_x # 1);
} forEach QUICK_POINTS;
[_values, _names]
