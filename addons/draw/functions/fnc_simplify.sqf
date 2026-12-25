#include "script_component.hpp"
/*
 * Author: YonV
 * Thins a free-hand line on release (Douglas-Peucker, TODO_BFT_DRAW_BAR.md
 * "For Code" 5): a point stays when it is further than the tolerance from
 * the line its neighbours left standing make.
 *
 * Arguments:
 * 0: Points [[x, y], ...] <ARRAY>
 * 1: Tolerance m <NUMBER> (optional, default FREE_TOLERANCE)
 *
 * Return Value:
 * Points <ARRAY>
 *
 * Example:
 * [_points] call tacbft_draw_fnc_simplify
 *
 * Public: No
 */

params [["_points", [], [[]]], ["_tolerance", FREE_TOLERANCE, [0]]];

private _n = count _points;
if (_n < 3) exitWith {+_points};
private _keep = [];
_keep resize _n;
_keep = _keep apply {false};
_keep set [0, true];
_keep set [_n - 1, true];
private _stack = [[0, _n - 1]];
while {_stack isNotEqualTo []} do {
    (_stack deleteAt (count _stack - 1)) params ["_a", "_b"];
    private _far = -1;
    private _at = -1;
    for "_i" from (_a + 1) to (_b - 1) do {
        private _d = [_points # _i, _points # _a, _points # _b] call EFUNC(bft,segmentDistance);
        if (_d > _far) then {_far = _d; _at = _i};
    };
    if (_far > _tolerance) then {
        _keep set [_at, true];
        _stack pushBack [_a, _at];
        _stack pushBack [_at, _b];
    };
};
private _out = [];
{
    if (_keep # _forEachIndex) then {_out pushBack _x};
} forEach _points;
_out
