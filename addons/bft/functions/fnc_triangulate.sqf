#include "script_component.hpp"
/*
 * Author: YonV
 * Cuts a simple polygon into triangles for drawTriangle (ear clipping), so an
 * area can be filled: drawPolygon only outlines (wiki). Works for concave
 * polygons of either winding. A polygon that crosses itself is cut until no
 * ear is left; the rest stays unfilled.
 *
 * Arguments:
 * 0: Polygon [[x, y], ...] <ARRAY>
 *
 * Return Value:
 * Vertices, three per triangle [[x, y], ...] <ARRAY>
 *
 * Example:
 * [[[0, 0], [100, 0], [100, 100], [0, 100]]] call tacbft_bft_fnc_triangulate
 *
 * Public: No
 */

params [["_polygon", [], [[]]]];

private _count = count _polygon;
if (_count < 3) exitWith {[]};

private _fnc_cross = {
    params ["_p", "_q", "_r"];
    ((_q select 0) - (_p select 0)) * ((_r select 1) - (_q select 1)) - ((_q select 1) - (_p select 1)) * ((_r select 0) - (_q select 0))
};

// Winding by the signed area: positive is anticlockwise.
private _area = 0;
for "_i" from 0 to (_count - 1) do {
    private _p = _polygon select _i;
    private _q = _polygon select ((_i + 1) % _count);
    _area = _area + (_p select 0) * (_q select 1) - (_q select 0) * (_p select 1);
};
private _sign = [-1, 1] select (_area > 0);

private _left = [];
for "_i" from 0 to (_count - 1) do {_left pushBack _i};
private _out = [];
private _cut = true;
while {_cut && {count _left > 3}} do {
    _cut = false;
    private _n = count _left;
    for "_k" from 0 to (_n - 1) do {
        private _a = _polygon select (_left select ((_k + _n - 1) % _n));
        private _b = _polygon select (_left select _k);
        private _c = _polygon select (_left select ((_k + 1) % _n));
        // Convex corner in the polygon's winding?
        if (([_a, _b, _c] call _fnc_cross) * _sign <= 0) then {continue};
        // No other corner inside the triangle.
        private _inside = false;
        {
            private _p = _polygon select _x;
            if (_p in [_a, _b, _c]) then {continue};
            if (
                ([_a, _b, _p] call _fnc_cross) * _sign >= 0
                && {([_b, _c, _p] call _fnc_cross) * _sign >= 0}
                && {([_c, _a, _p] call _fnc_cross) * _sign >= 0}
            ) exitWith {_inside = true};
        } forEach _left;
        if (_inside) then {continue};
        _out append [_a, _b, _c];
        _left deleteAt _k;
        _cut = true;
        break;
    };
};
if (count _left isEqualTo 3) then {
    _out append (_left apply {_polygon select _x});
};
_out
