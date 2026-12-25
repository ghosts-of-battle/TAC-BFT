#include "script_component.hpp"
/*
 * Author: YonV
 * What FUNC(shapeDraw) needs to draw a shape, worked out once
 * (FUNC(drawPrepare) caches it in the row on each tick): the path to stroke,
 * whether it closes, the fill triangles for drawTriangle and the label's
 * anchor.
 *
 * - path: FUNC(shapeOutline) for area-like shapes, the points for line, free
 *   and arrow, as [x, y, 0]
 * - triangles: rectangle, circle, ellipse a fan from the centre; corridor two
 *   per segment between its edges; area cut by FUNC(triangulate); none for
 *   the rest
 * - anchor: halfway along a line or a corridor's centre line, the centre of a
 *   rectangle, circle or ellipse, the mean of an area's corners, the point
 *
 * Arguments:
 * 0: Shape <STRING>
 * 1: Points [[x, y], ...] <ARRAY>
 * 2: Size <NUMBER, ARRAY>
 *
 * Return Value:
 * [path, closed, triangles, anchor] <ARRAY>
 *
 * Example:
 * ["corridor", _points, 500] call tacbft_bft_fnc_shapeGeometry
 *
 * Public: No
 */

params [["_shape", "", [""]], ["_points", [], [[]]], ["_size", 0, [0, []]]];

if (_points isEqualTo []) exitWith {[[], false, [], []]};

// Halfway along a polyline, by length.
private _fnc_middle = {
    params ["_line"];
    private _n = count _line;
    if (_n isEqualTo 1) exitWith {_line select 0};
    private _lengths = [];
    private _total = 0;
    for "_i" from 0 to (_n - 2) do {
        private _p = _line select _i;
        private _q = _line select (_i + 1);
        private _len = _p distance2D _q;
        _lengths pushBack _len;
        _total = _total + _len;
    };
    private _left = _total * HALF;
    private _at = _line select 0;
    {
        if (_left <= _x) exitWith {
            private _p = _line select _forEachIndex;
            private _q = _line select (_forEachIndex + 1);
            private _t = 0;
            if (_x > MEASURE_EPSILON) then {_t = _left / _x};
            _at = [(_p select 0) + ((_q select 0) - (_p select 0)) * _t, (_p select 1) + ((_q select 1) - (_p select 1)) * _t];
        };
        _left = _left - _x;
    } forEach _lengths;
    _at
};

private _closed = !(_shape in (SHAPES_OPEN + SHAPES_SPOT));
private _outline = [_shape, _points, _size] call FUNC(shapeOutline);
private _centre = _points select 0;
private _triangles = [];
private _anchor = _centre;

switch (true) do {
    case (_shape in SHAPES_CONVEX): {
        private _n = count _outline;
        {
            _triangles append [_centre, _x, _outline select ((_forEachIndex + 1) % _n)];
        } forEach _outline;
    };
    case (_shape isEqualTo SHAPE_CORRIDOR): {
        // The outline is the right edge out and the left edge back: the
        // corner i on the right faces the corner (count - 1 - i) on the left.
        private _n = count _outline;
        private _half = floor (_n * HALF);
        for "_i" from 0 to (_half - 2) do {
            private _r1 = _outline select _i;
            private _r2 = _outline select (_i + 1);
            private _l1 = _outline select (_n - 1 - _i);
            private _l2 = _outline select (_n - 2 - _i);
            _triangles append [_r1, _r2, _l2, _r1, _l2, _l1];
        };
        if (count _points > 1) then {_anchor = [_points] call _fnc_middle};
    };
    case (_shape isEqualTo SHAPE_AREA): {
        _triangles = [_outline] call FUNC(triangulate);
        private _sx = 0;
        private _sy = 0;
        {
            _sx = _sx + (_x select 0);
            _sy = _sy + (_x select 1);
        } forEach _outline;
        _anchor = [_sx / count _outline, _sy / count _outline];
    };
    case (_shape in SHAPES_OPEN): {
        _anchor = [_outline] call _fnc_middle;
    };
    default {};
};

[
    _outline apply {[_x select 0, _x select 1, 0]},
    _closed,
    _triangles,
    [_anchor select 0, _anchor select 1, 0]
]
