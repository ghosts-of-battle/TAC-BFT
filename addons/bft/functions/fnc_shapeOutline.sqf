#include "script_component.hpp"
/*
 * Author: YonV
 * The outline of a shape, in world [x, y] points (DESIGN_C2_APP.md "Data
 * shapes"). For area-like shapes it is closed: the last point joins the first,
 * which is not repeated.
 *
 * - corridor: points = the centre line, size = width m. The right edge from
 *   the first point to the last, then the left edge back; corners mitred,
 *   reaching out at most MEASURE_MITER_LIMIT half widths.
 * - rectangle: points#0 = the centre, size = [a, b, angle]: a and b half the
 *   width and half the height in metres, angle in degrees clockwise from
 *   north (the order drawRectangle takes them in).
 * - circle: points#0 = the centre, size = radius m.
 * - ellipse: points#0 = the centre, size = [a, b, angle] as the rectangle,
 *   a and b the radii.
 * - area: the points.
 * - line, free, arrow: the points (open).
 * - point, label: [points#0].
 *
 * Circles and ellipses are MEASURE_CIRCLE_SEGMENTS points.
 *
 * Arguments:
 * 0: Shape <STRING>
 * 1: Points [[x, y], ...] <ARRAY>
 * 2: Size <NUMBER, ARRAY>
 *
 * Return Value:
 * Points [[x, y], ...] <ARRAY>
 *
 * Example:
 * ["circle", [[1000, 2000]], 300] call tacbft_bft_fnc_shapeOutline
 *
 * Public: Yes
 */

params [["_shape", "", [""]], ["_points", [], [[]]], ["_size", 0, [0, []]]];

if (_points isEqualTo []) exitWith {[]};
(_points select 0) params [["_cx", 0, [0]], ["_cy", 0, [0]]];
private _sizes = [[_size, _size, 0], _size] select (_size isEqualType []);
_sizes params [["_a", 0, [0]], ["_b", 0, [0]], ["_angle", 0, [0]]];

// Local [x, y] round the centre, turned clockwise by the angle, to world.
private _cos = cos _angle;
private _sin = sin _angle;
private _fnc_world = {
    params ["_lx", "_ly"];
    [_cx + _lx * _cos + _ly * _sin, _cy - _lx * _sin + _ly * _cos]
};

switch (_shape) do {
    case SHAPE_CIRCLE: {
        private _out = [];
        for "_i" from 0 to (MEASURE_CIRCLE_SEGMENTS - 1) do {
            private _t = FULL_TURN * _i / MEASURE_CIRCLE_SEGMENTS;
            _out pushBack [_cx + _a * sin _t, _cy + _a * cos _t];
        };
        _out
    };
    case SHAPE_ELLIPSE: {
        private _out = [];
        for "_i" from 0 to (MEASURE_CIRCLE_SEGMENTS - 1) do {
            private _t = FULL_TURN * _i / MEASURE_CIRCLE_SEGMENTS;
            _out pushBack ([_a * cos _t, _b * sin _t] call _fnc_world);
        };
        _out
    };
    case SHAPE_RECTANGLE: {
        [[-_a, -_b], [_a, -_b], [_a, _b], [-_a, _b]] apply {_x call _fnc_world}
    };
    case SHAPE_CORRIDOR: {
        // Drop repeated points: a zero-length segment has no direction.
        private _line = [];
        {
            if (_line isEqualTo [] || {
                private _last = _line select -1;
                (abs ((_x select 0) - (_last select 0)) + abs ((_x select 1) - (_last select 1))) > MEASURE_EPSILON
            }) then {_line pushBack _x};
        } forEach _points;
        private _n = count _line;
        private _right = [];
        private _left = [];
        if (_n < 2) then {_n = 0};
        private _half = _a * HALF;
        // The right-hand normal of each segment.
        private _normals = [];
        for "_i" from 0 to (_n - 2) do {
            private _p = _line select _i;
            private _q = _line select (_i + 1);
            private _dx = (_q select 0) - (_p select 0);
            private _dy = (_q select 1) - (_p select 1);
            private _len = sqrt (_dx * _dx + _dy * _dy);
            _normals pushBack [_dy / _len, -_dx / _len];
        };
        for "_i" from 0 to (_n - 1) do {
            private _p = _line select _i;
            private _in = _normals select ((_i - 1) max 0);
            private _out = _normals select (_i min (_n - 2));
            private _sum = [(_in select 0) + (_out select 0), (_in select 1) + (_out select 1)];
            private _len = sqrt (((_sum select 0) ^ 2) + ((_sum select 1) ^ 2));
            // A full turn back has no corner; use the outgoing normal.
            private _normal = _out;
            if (_len > MEASURE_EPSILON) then {_normal = [(_sum select 0) / _len, (_sum select 1) / _len]};
            private _dot = ((_normal select 0) * (_out select 0)) + ((_normal select 1) * (_out select 1));
            private _reach = _half / (_dot max (1 / MEASURE_MITER_LIMIT));
            private _ox = (_normal select 0) * _reach;
            private _oy = (_normal select 1) * _reach;
            _right pushBack [(_p select 0) + _ox, (_p select 1) + _oy];
            _left pushBack [(_p select 0) - _ox, (_p select 1) - _oy];
        };
        reverse _left;
        _right + _left
    };
    case SHAPE_POINT: {[[_cx, _cy]]};
    case SHAPE_LABEL: {[[_cx, _cy]]};
    default {
        _points apply {[_x select 0, _x select 1]}
    };
}
