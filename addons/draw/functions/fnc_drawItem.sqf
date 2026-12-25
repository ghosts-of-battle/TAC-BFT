#include "script_component.hpp"
/*
 * Author: YonV
 * Draws one item on a map control, every frame (DESIGN_BFT_UI.md section 14).
 *
 *     marker   the icon and its information (FUNC(drawMarker))
 *     line     through the points, S M L wide, solid or dashed
 *     free     the same
 *     rect     the square between two corners, filled when FILL is on
 *     circle   centre and edge, filled when FILL is on
 *     axis     the band, filled AXIS_FILL in its colour, the name along it
 *     task     the graphic's parts, its letter on it
 *
 * An item whose control made a C2 measure is drawn by C2 (the BFT's
 * measures layer), so it is skipped here while that measure stands.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Item <HASHMAP>
 * 2: Alpha <NUMBER> (optional, default 1)
 * 3: Metres per pixel <NUMBER> (optional, worked out)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _item] call tacbft_draw_fnc_drawItem
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_item", createHashMap, [createHashMap]], ["_alpha", 1, [0]], ["_mpp", -1, [0]]];

private _kind = _item getOrDefault ["kind", ""];
private _points = _item getOrDefault ["points", []];
if (_points isEqualTo []) exitWith {};
// C2 draws a linked item as its measure (FUNC(measureOf)).
if (([_item] call FUNC(measureOf)) isNotEqualTo "") exitWith {};
if (_mpp < 0) then {_mpp = [_map] call FUNC(mapScale)};

private _rgba = +(_item getOrDefault ["colour", [1, 1, 1, 1]]);
_rgba set [3, (_rgba # 3) * _alpha];
// FILL / STYLE: 25 or 50 percent; an item from before the choice has FILL_ALPHA.
private _fillPct = _item getOrDefault ["fillPct", 0];
private _fillRgba = [_rgba # 0, _rgba # 1, _rgba # 2, ([FILL_ALPHA, _fillPct / PERCENT] select (_fillPct > 0)) * _alpha];
private _px = (LINE_WIDTHS) getOrDefault [_item getOrDefault ["width", SIZE_DEFAULT], 4];
private _dashed = _item getOrDefault ["dashed", false];
private _text = _item getOrDefault ["text", ""];

switch (_kind) do {
    case KIND_MARKER: {[_map, _item, _alpha, _mpp] call FUNC(drawMarker)};
    case KIND_LINE;
    case KIND_FREE: {
        [_map, _points, _rgba, _px, _dashed, false, _mpp] call FUNC(drawPath);
        [_map, _points select (floor (count _points / 2)), _text, _rgba] call FUNC(drawText);
    };
    case KIND_RECT: {
        (_points # 0) params ["_x1", "_y1"];
        (_points param [1, _points # 0]) params ["_x2", "_y2"];
        private _corners = [[_x1, _y1], [_x2, _y1], [_x2, _y2], [_x1, _y2]];
        if (_item getOrDefault ["fill", false]) then {
            _map drawTriangle [[_corners # 0, _corners # 1, _corners # 2, _corners # 0, _corners # 2, _corners # 3], _fillRgba, FILL_TEX];
        };
        [_map, _corners, _rgba, _px, _dashed, true, _mpp] call FUNC(drawPath);
        [_map, [(_x1 + _x2) / 2, (_y1 + _y2) / 2], _text, _rgba] call FUNC(drawText);
    };
    case KIND_CIRCLE: {
        private _centre = _points # 0;
        private _r = _centre distance2D (_points param [1, _centre]);
        private _ring = [];
        for "_i" from 0 to (CIRCLE_STEPS - 1) do {
            private _deg = _i * DEG_TURN / CIRCLE_STEPS;
            _ring pushBack [(_centre # 0) + _r * sin _deg, (_centre # 1) + _r * cos _deg];
        };
        if (_item getOrDefault ["fill", false]) then {
            private _fan = [];
            {_fan append [_centre, _x, _ring # ((_forEachIndex + 1) mod CIRCLE_STEPS)]} forEach _ring;
            _map drawTriangle [_fan, _fillRgba, FILL_TEX];
        };
        [_map, _ring, _rgba, _px, _dashed, true, _mpp] call FUNC(drawPath);
        [_map, _centre, _text, _rgba] call FUNC(drawText);
    };
    case KIND_AXIS: {
        ([_item] call FUNC(geometry)) params [["_triangles", []], ["_outline", []], ["_mid", _points # 0]];
        private _axis = AXES param [AXES findIf {(_x # 0) isEqualTo (_item getOrDefault ["axis", ""])}, []];
        if (_triangles isNotEqualTo []) then {
            _map drawTriangle [_triangles, [_rgba # 0, _rgba # 1, _rgba # 2, AXIS_FILL * _alpha], FILL_TEX];
        };
        [_map, _outline, _rgba, 2, _dashed || {_axis param [3, false]}, true, _mpp] call FUNC(drawPath);
        [_map, _mid, _text, _rgba] call FUNC(drawText);
    };
    case KIND_TASK: {
        private _w = ((LINE_WIDTHS) getOrDefault [_item getOrDefault ["width", SIZE_DEFAULT], 4]) min 4;
        {
            _x params ["_what", "_a", "_b"];
            switch (_what) do {
                case "t": {[_map, _b, _a, _rgba, TEXT_PX * 1.2] call FUNC(drawText)};
                case "d": {[_map, _a, _rgba, _w, true, false, _mpp] call FUNC(drawPath)};
                case "z": {[_map, _a, _rgba, _w, _dashed, true, _mpp] call FUNC(drawPath)};
                case "a": {
                    [_map, _a, _rgba, _w, _dashed, false, _mpp] call FUNC(drawPath);
                    [_map, _a, _rgba, _w, _mpp] call FUNC(drawArrowHead);
                };
                default {[_map, _a, _rgba, _w, _dashed, false, _mpp] call FUNC(drawPath)};
            };
        } forEach ([_item] call FUNC(geometry));
        [_map, _points select -1, _text, _rgba, TEXT_PX, "left"] call FUNC(drawText);
    };
};
