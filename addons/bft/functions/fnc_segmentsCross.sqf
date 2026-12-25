#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a move from A to B crosses the segment C-D, in 2D. Half open: a move
 * that starts on the segment does not count and one that ends on it does, so
 * a man standing on a line is counted once, on the move that brought him
 * there.
 *
 * Arguments:
 * 0: A, from [x, y] <ARRAY>
 * 1: B, to [x, y] <ARRAY>
 * 2: C [x, y] <ARRAY>
 * 3: D [x, y] <ARRAY>
 *
 * Return Value:
 * Crossed <BOOL>
 *
 * Example:
 * [[0, 0], [10, 10], [0, 10], [10, 0]] call tacbft_bft_fnc_segmentsCross
 *
 * Public: No
 */

params [["_a", [0, 0], [[]]], ["_b", [0, 0], [[]]], ["_c", [0, 0], [[]]], ["_d", [0, 0], [[]]]];

private _fnc_orient = {
    params ["_p", "_q", "_r"];
    ((_q select 0) - (_p select 0)) * ((_r select 1) - (_p select 1)) - ((_q select 1) - (_p select 1)) * ((_r select 0) - (_p select 0))
};
private _d1 = [_c, _d, _a] call _fnc_orient;
if (_d1 == 0) exitWith {false};
private _d2 = [_c, _d, _b] call _fnc_orient;
private _d3 = [_a, _b, _c] call _fnc_orient;
private _d4 = [_a, _b, _d] call _fnc_orient;
(_d1 * _d2 <= 0) && {_d3 * _d4 <= 0}
