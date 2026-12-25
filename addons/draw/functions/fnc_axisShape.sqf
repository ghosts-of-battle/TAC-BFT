#include "script_component.hpp"
/*
 * Author: YonV
 * An axis arrow's shape (DESIGN_BFT_UI.md section 14, AXIS; TODO "For Code"
 * 6): the points smoothed (FUNC(smooth)), a band through them offset left
 * and right, tapering from the full width to AXIS_HEAD of it where the head
 * starts, then the head - as wide as the band was at its start - to a point
 * on the last press. Built once on place or edit and kept on the item.
 *
 * Arguments:
 * 0: Points [[x, y], ...] (2 to 6) <ARRAY>
 * 1: Width m <NUMBER>
 *
 * Return Value:
 * 0: Triangles, three vertices each [[x, y], ...] <ARRAY>
 * 1: Outline, closed [[x, y], ...] <ARRAY>
 * 2: The middle of the band, for the name [x, y] <ARRAY>
 *
 * Example:
 * ([_points, 250] call tacbft_draw_fnc_axisShape) params ["_triangles", "_outline", "_mid"]
 *
 * Public: No
 */

params [["_points", [], [[]]], ["_width", 250, [0]]];

if (count _points < 2) exitWith {[[], [], [0, 0]]};
private _path = [_points] call FUNC(smooth);
private _cum = [0];
for "_i" from 1 to (count _path - 1) do {
    _cum pushBack ((_cum select -1) + ((_path # _i) distance2D (_path # (_i - 1))));
};
private _total = _cum select -1;
if (_total <= 0) exitWith {[[], [], _points # 0]};
private _headLen = (_width * 1.2) min (_total * 0.5);
private _cut = _total - _headLen;

// The band up to the cut.
private _body = [];
private _bodyCum = [];
{
    if ((_cum # _forEachIndex) < _cut) then {_body pushBack _x; _bodyCum pushBack (_cum # _forEachIndex)};
} forEach _path;
private _k = count _body;
private _next = _path # (_k min (count _path - 1));
private _prev = _body select -1;
private _span = (_cum # (_k min (count _path - 1))) - (_bodyCum select -1);
private _f = [0, (_cut - (_bodyCum select -1)) / _span] select (_span > 0);
private _cutPoint = [(_prev # 0) + ((_next # 0) - (_prev # 0)) * _f, (_prev # 1) + ((_next # 1) - (_prev # 1)) * _f];
_body pushBack _cutPoint;
_bodyCum pushBack _cut;

private _left = [];
private _right = [];
private _n = count _body;
{
    private _a = _body # ((_forEachIndex - 1) max 0);
    private _b = _body # ((_forEachIndex + 1) min (_n - 1));
    private _dx = (_b # 0) - (_a # 0);
    private _dy = (_b # 1) - (_a # 1);
    private _len = sqrt (_dx * _dx + _dy * _dy) max 0.001;
    private _half = (_width / 2) * (1 - (1 - AXIS_HEAD) * ((_bodyCum # _forEachIndex) / (_cut max 0.001)));
    _left pushBack [(_x # 0) - _dy / _len * _half, (_x # 1) + _dx / _len * _half];
    _right pushBack [(_x # 0) + _dy / _len * _half, (_x # 1) - _dx / _len * _half];
} forEach _body;

// The head: as wide as the band's start, to the last press.
private _tip = _path select -1;
private _hx = (_tip # 0) - (_cutPoint # 0);
private _hy = (_tip # 1) - (_cutPoint # 1);
private _hl = sqrt (_hx * _hx + _hy * _hy) max 0.001;
private _headL = [(_cutPoint # 0) - _hy / _hl * _width / 2, (_cutPoint # 1) + _hx / _hl * _width / 2];
private _headR = [(_cutPoint # 0) + _hy / _hl * _width / 2, (_cutPoint # 1) - _hx / _hl * _width / 2];

private _triangles = [];
for "_i" from 0 to (_n - 2) do {
    _triangles append [_left # _i, _right # _i, _left # (_i + 1), _right # _i, _right # (_i + 1), _left # (_i + 1)];
};
_triangles append [_headL, _headR, _tip];

private _back = +_right;
reverse _back;
private _outline = _left + [_headL, _tip, _headR] + _back;
private _mid = _path select (floor (count _path / 2));
[_triangles, _outline, _mid]
