#include "script_component.hpp"
/*
 * Author: YonV
 * A line through world points with a width in screen pixels: each segment a
 * quad of two filled triangles (drawLine has no width), or plain drawLine
 * when one pixel wide. Dashed: LINE_DASH_PX on, LINE_GAP_PX off at the
 * current zoom.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Points [[x, y], ...] <ARRAY>
 * 2: RGBA <ARRAY>
 * 3: Width px <NUMBER>
 * 4: Dashed <BOOL> (optional, default false)
 * 5: Closed <BOOL> (optional, default false)
 * 6: Metres per pixel, FUNC(mapScale) <NUMBER> (optional, worked out)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _points, [0, 0.66, 0.86, 1], 4, true] call tacbft_draw_fnc_drawPath
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_points", [], [[]]], ["_rgba", [1, 1, 1, 1], [[]]], ["_px", 2, [0]], ["_dashed", false, [false]], ["_closed", false, [false]], ["_mpp", -1, [0]]];

if (count _points < 2) exitWith {};
if (_mpp < 0) then {_mpp = [_map] call FUNC(mapScale)};
private _path = +_points;
if (_closed) then {_path pushBack (_points # 0)};

// The pieces to draw: the segments, or the dashes along them.
private _pieces = [];
if (_dashed) then {
    private _on = LINE_DASH_PX * _mpp;
    private _off = LINE_GAP_PX * _mpp;
    private _carry = 0;
    private _drawing = true;
    for "_i" from 0 to (count _path - 2) do {
        private _a = _path # _i;
        private _b = _path # (_i + 1);
        private _len = _a distance2D _b;
        private _at = 0;
        while {_at < _len} do {
            private _left = [_off, _on] select _drawing;
            private _step = (_left - _carry) min (_len - _at);
            if (_drawing) then {
                _pieces pushBack [
                    [(_a # 0) + ((_b # 0) - (_a # 0)) * _at / _len, (_a # 1) + ((_b # 1) - (_a # 1)) * _at / _len],
                    [(_a # 0) + ((_b # 0) - (_a # 0)) * (_at + _step) / _len, (_a # 1) + ((_b # 1) - (_a # 1)) * (_at + _step) / _len]
                ];
            };
            _at = _at + _step;
            _carry = _carry + _step;
            if (_carry >= _left - 0.001) then {_carry = 0; _drawing = !_drawing};
        };
    };
} else {
    for "_i" from 0 to (count _path - 2) do {_pieces pushBack [_path # _i, _path # (_i + 1)]};
};

if (_px <= 1.5) exitWith {
    {_map drawLine [_x # 0, _x # 1, _rgba]} forEach _pieces;
};
private _half = _px * _mpp / 2;
private _triangles = [];
{
    _x params ["_a", "_b"];
    private _dx = (_b # 0) - (_a # 0);
    private _dy = (_b # 1) - (_a # 1);
    private _len = sqrt (_dx * _dx + _dy * _dy);
    if (_len > 0) then {
        private _nx = -_dy / _len * _half;
        private _ny = _dx / _len * _half;
        private _a1 = [(_a # 0) + _nx, (_a # 1) + _ny];
        private _a2 = [(_a # 0) - _nx, (_a # 1) - _ny];
        private _b1 = [(_b # 0) + _nx, (_b # 1) + _ny];
        private _b2 = [(_b # 0) - _nx, (_b # 1) - _ny];
        _triangles append [_a1, _a2, _b1, _a2, _b2, _b1];
    };
} forEach _pieces;
if (_triangles isNotEqualTo []) then {
    _map drawTriangle [_triangles, _rgba, FILL_TEX];
};
