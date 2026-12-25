#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a world point is inside a shape, in 2D (shapes as
 * FUNC(shapeOutline) defines them).
 *
 * - corridor: within half the width of the centre line
 * - rectangle, ellipse: inside, after turning back by the angle
 * - circle: within the radius
 * - area: inside the polygon (even-odd rule)
 * - point, label: within size m of points#0 (size = radius m; 0 never)
 * - line, free, arrow: never inside
 *
 * Arguments:
 * 0: Position [x, y] (z ignored) <ARRAY>
 * 1: Shape <STRING>
 * 2: Points [[x, y], ...] <ARRAY>
 * 3: Size <NUMBER, ARRAY>
 *
 * Return Value:
 * Inside <BOOL>
 *
 * Example:
 * [getPosATL player, "circle", [[1000, 2000]], 300] call tacbft_bft_fnc_shapeContains
 *
 * Public: Yes
 */

params [["_pos", [0, 0], [[]]], ["_shape", "", [""]], ["_points", [], [[]]], ["_size", 0, [0, []]]];

if (_points isEqualTo [] || {count _pos < 2}) exitWith {false};
_pos params ["_px", "_py"];
(_points select 0) params [["_cx", 0, [0]], ["_cy", 0, [0]]];
private _sizes = [[_size, _size, 0], _size] select (_size isEqualType []);
_sizes params [["_a", 0, [0]], ["_b", 0, [0]], ["_angle", 0, [0]]];
private _dx = _px - _cx;
private _dy = _py - _cy;
// Turned back into the shape's own axes (the inverse of FUNC(shapeOutline)'s turn).
private _lx = _dx * cos _angle - _dy * sin _angle;
private _ly = _dx * sin _angle + _dy * cos _angle;

switch (_shape) do {
    case SHAPE_CIRCLE: {(_dx * _dx + _dy * _dy) <= _a * _a};
    case SHAPE_POINT: {_a > 0 && {(_dx * _dx + _dy * _dy) <= _a * _a}};
    case SHAPE_LABEL: {_a > 0 && {(_dx * _dx + _dy * _dy) <= _a * _a}};
    case SHAPE_RECTANGLE: {abs _lx <= _a && {abs _ly <= _b}};
    case SHAPE_ELLIPSE: {
        _a > 0 && _b > 0 && {((_lx / _a) ^ 2) + ((_ly / _b) ^ 2) <= 1}
    };
    case SHAPE_CORRIDOR: {
        private _half = _a * HALF;
        private _n = count _points;
        private _in = false;
        if (_n isEqualTo 1) then {_in = ([_pos, _points select 0, _points select 0] call FUNC(segmentDistance)) <= _half};
        for "_i" from 0 to (_n - 2) do {
            if (([_pos, _points select _i, _points select (_i + 1)] call FUNC(segmentDistance)) <= _half) exitWith {_in = true};
        };
        _in
    };
    case SHAPE_AREA: {
        // Even-odd: a ray to the east crosses the edges an odd number of times.
        private _n = count _points;
        private _in = false;
        if (_n < 3) then {_n = 0};
        for "_i" from 0 to (_n - 1) do {
            private _p = _points select _i;
            private _q = _points select ((_i + 1) % _n);
            private _y1 = _p select 1;
            private _y2 = _q select 1;
            if ((_y1 > _py) isNotEqualTo (_y2 > _py)) then {
                private _x1 = _p select 0;
                private _crossX = linearConversion [_y1, _y2, _py, _x1, _q select 0];
                if (_px < _crossX) then {_in = !_in};
            };
        };
        _in
    };
    default {false};
}
