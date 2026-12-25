#include "script_component.hpp"
/*
 * Author: YonV
 * Distance in metres from a point to the segment A-B, in 2D.
 *
 * Arguments:
 * 0: Point [x, y] <ARRAY>
 * 1: A [x, y] <ARRAY>
 * 2: B [x, y] <ARRAY>
 *
 * Return Value:
 * Distance m <NUMBER>
 *
 * Example:
 * [[5, 5], [0, 0], [10, 0]] call tacbft_bft_fnc_segmentDistance
 *
 * Public: No
 */

params [["_p", [0, 0], [[]]], ["_a", [0, 0], [[]]], ["_b", [0, 0], [[]]]];

private _ax = _a select 0;
private _ay = _a select 1;
private _dx = (_b select 0) - _ax;
private _dy = (_b select 1) - _ay;
private _px = (_p select 0) - _ax;
private _py = (_p select 1) - _ay;
private _len2 = _dx * _dx + _dy * _dy;
private _t = 0;
if (_len2 > MEASURE_EPSILON) then {
    _t = (((_px * _dx) + (_py * _dy)) / _len2) max 0 min 1;
};
sqrt (((_px - _t * _dx) ^ 2) + ((_py - _t * _dy) ^ 2))
