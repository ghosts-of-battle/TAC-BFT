#include "script_component.hpp"
/*
 * Author: YonV
 * Where a range and bearing end is now (step 7): a unit's position, live, or
 * the point. A unit gone leaves [].
 *
 * Arguments:
 * 0: End: a unit or a point <OBJECT, ARRAY>
 *
 * Return Value:
 * [x, y], or [] <ARRAY>
 *
 * Example:
 * [_end] call tacbft_draw_fnc_rbPos
 *
 * Public: No
 */

params [["_end", [], [objNull, []]]];

if (_end isEqualType objNull) exitWith {
    if (isNull _end) exitWith {[]};
    private _at = getPosASL _end;
    [_at # 0, _at # 1]
};
_end select [0, 2]
