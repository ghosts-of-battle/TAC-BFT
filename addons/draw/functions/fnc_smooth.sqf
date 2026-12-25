#include "script_component.hpp"
/*
 * Author: YonV
 * A smooth path through points (Catmull-Rom, the ends held), for the axis
 * band (TODO_BFT_DRAW_BAR.md "For Code" 6).
 *
 * Arguments:
 * 0: Points [[x, y], ...] <ARRAY>
 * 1: Steps between two points <NUMBER> (optional, default AXIS_STEPS)
 *
 * Return Value:
 * Points <ARRAY>
 *
 * Example:
 * [_points] call tacbft_draw_fnc_smooth
 *
 * Public: No
 */

params [["_points", [], [[]]], ["_steps", AXIS_STEPS, [0]]];

private _n = count _points;
if (_n < 3) exitWith {+_points};
private _out = [];
for "_i" from 0 to (_n - 2) do {
    private _p0 = _points select ((_i - 1) max 0);
    private _p1 = _points select _i;
    private _p2 = _points select (_i + 1);
    private _p3 = _points select ((_i + 2) min (_n - 1));
    for "_s" from 0 to (_steps - 1) do {
        private _t = _s / _steps;
        private _t2 = _t * _t;
        private _t3 = _t2 * _t;
        _out pushBack ([0, 1] apply {
            0.5 * ((2 * (_p1 # _x)) + (-(_p0 # _x) + (_p2 # _x)) * _t
                + (2 * (_p0 # _x) - 5 * (_p1 # _x) + 4 * (_p2 # _x) - (_p3 # _x)) * _t2
                + (-(_p0 # _x) + 3 * (_p1 # _x) - 3 * (_p2 # _x) + (_p3 # _x)) * _t3)
        });
    };
};
_out pushBack +(_points select (_n - 1));
_out
