#include "script_component.hpp"
/*
 * Author: YonV
 * Draws one shaped row on a map control, every frame (DESIGN_C2_APP.md "How
 * it draws"). The row is [shape, points, size, colour, label, type, dash,
 * fillAlpha], optionally then the altitude band [floor, ceiling] and the
 * geometry FUNC(drawPrepare) cached (FUNC(shapeGeometry); worked out here
 * when absent), then a point's own icon (SROW_ICON). A colour of [] or a
 * dash or fillAlpha of -1 takes the type's
 * (FUNC(measureType)).
 *
 * - Fills: drawTriangle with a white procedural texture, which the wiki says
 *   fills in the colour given; drawPolygon never fills (wiki), so areas,
 *   corridors, rectangles, circles and ellipses are filled from their
 *   triangles, outlined with drawPolygon (a circle with drawEllipse).
 *   Rectangles and ellipses are outlined from FUNC(shapeOutline)'s points, not
 *   drawRectangle / drawEllipse, so what is drawn is what FUNC(shapeContains)
 *   tests - which way those two commands turn their angle is not checked.
 * - Dashed: short drawLine pieces, MEASURE_DASH_PX on and MEASURE_GAP_PX off
 *   at the current zoom.
 * - Arrow: the last segment is a drawArrow (the head on the last point).
 * - Point: the row's CfgMarkers icon (a marker with a control), else the
 *   type's; the size as a ring (radius m).
 * - Label shape: its text, always shown.
 * - Landing strip (type landing_strip, two or more points): drawn like a
 *   terrain runway (FUNC(drawRunway)) from the first point to the last,
 *   numbers from that heading, size = width m; the approach cone off the
 *   first point where the view shows runways with cones.
 * - Names (+ " floor-ceiling"): at the line's middle, the area's centre or
 *   beside the point, hidden when zoomed out past the track label rule.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Shaped row <ARRAY>
 * 2: Alpha multiplier (default: 1) <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, ["circle", [[1000, 2000]], 300, [], "ROZ HAWK", "roz", -1, -1, [0, 300]]] call tacbft_bft_fnc_shapeDraw
 *
 * Public: Yes
 */

params [["_map", controlNull, [controlNull]], ["_row", [], [[]]], ["_alpha", 1, [0]]];

if (isNull _map) exitWith {};
_row params [
    ["_shape", "", [""]],
    ["_points", [], [[]]],
    ["_size", 0, [0, []]],
    ["_colour", [], [[]]],
    ["_label", "", [""]],
    ["_type", "", [""]],
    ["_dash", SROW_FROM_TYPE, [0]],
    ["_fill", SROW_FROM_TYPE, [0]],
    ["_alt", [], [[]]],
    ["_geometry", [], [[]]],
    ["_ownIcon", "", [""]]
];
if (_points isEqualTo []) exitWith {};

private _kind = [_type] call FUNC(measureType);
if (_colour isEqualTo []) then {_colour = _kind getOrDefault ["colour", MEASURE_RGBA_DEFAULT]};
if (_dash < 0) then {_dash = _kind getOrDefault ["dash", 0]};
if (_fill < 0) then {_fill = _kind getOrDefault ["fillalpha", 0]};
private _rgba = [_colour param [0, 1], _colour param [1, 1], _colour param [2, 1], (_colour param [3, 1]) * _alpha];
if ((_rgba select 3) <= 0) exitWith {};

private _named = ctrlMapScale _map <= TRACK_LABEL_MAX_SCALE;
private _text = _label;
if (count _alt >= 2 && _text isNotEqualTo "") then {
    _text = format ["%1 %2-%3", _text, round (_alt select 0), round (_alt select 1)];
};
private _radius = if (_size isEqualType []) then {_size param [0, 0]} else {_size};

// THE HAND-DRAWN STRIP: a runway, not a corridor.
if (_type isEqualTo TYPE_LANDING_STRIP && {count _points >= 2}) exitWith {
    private _p = _points select 0;
    private _q = _points select -1;
    private _dx = (_q select 0) - (_p select 0);
    private _dy = (_q select 1) - (_p select 1);
    private _heading = ((_dx atan2 _dy) + FULL_TURN) % FULL_TURN;
    private _centre = [(_p select 0) + _dx * HALF, (_p select 1) + _dy * HALF, 0];
    private _halfWidth = [RUNWAY_HALF_W, _radius * HALF] select (_radius > 0);
    private _cone = GVAR(showApproachCones) && {(GVAR(drawShow) getOrDefault [LAYER_RUNWAYS, SHOW_NO]) isEqualTo SHOW_CONE};
    private _stripText = ["", trim format ["%1  %2", [_heading] call FUNC(runwayNumbers), _text]] select _named;
    [_map, _centre, _halfWidth, sqrt (_dx * _dx + _dy * _dy), _heading, _rgba, _stripText,
        [[], [_p select 0, _p select 1, 0]] select _cone] call FUNC(drawRunway);
};

if (_geometry isEqualTo []) then {_geometry = [_shape, _points, _size] call FUNC(shapeGeometry)};
_geometry params [["_path", [], [[]]], ["_closed", false, [false]], ["_triangles", [], [[]]], ["_anchor", [], [[]]]];
if (_anchor isEqualTo []) exitWith {};

// POINTS AND LABELS.
if (_shape isEqualTo SHAPE_LABEL) exitWith {
    [_map, _anchor, _label, _rgba, "center"] call FUNC(drawLabel);
};
if (_shape isEqualTo SHAPE_POINT) exitWith {
    private _class = [_ownIcon, _kind getOrDefault ["pointicon", ""]] select (_ownIcon isEqualTo "");
    if (_class isEqualTo "") then {_class = MEASURE_POINT_ICON};
    private _icon = GVAR(measureIcons) getOrDefault [_class, ""];
    if (_icon isEqualTo "") then {
        _icon = getText (configFile >> "CfgMarkers" >> _class >> "icon");
        GVAR(measureIcons) set [_class, _icon];
    };
    // Smaller with the map zoomed out (tacbft_common_fnc_markScale).
    private _px = TRACK_SIZE * ([_map] call EFUNC(common,markScale));
    _map drawIcon [_icon, _rgba, _anchor, _px, _px, 0, "", 0];
    if (_named) then {[_map, _anchor, _text, _rgba, "right", _px] call FUNC(drawLabel)};
    if (_radius > 0) then {
        _map drawEllipse [_anchor, _radius, _radius, 0, _rgba, ""];
    };
};

// FILL: areas only, from the triangles.
if (_fill > 0 && {count _triangles >= 3}) then {
    _map drawTriangle [_triangles, [_rgba select 0, _rgba select 1, _rgba select 2, _fill * _alpha], MEASURE_FILL];
};

// STROKE.
private _n = count _path;
private _arrow = _shape isEqualTo SHAPE_ARROW && _n >= 2;
// The segments drawn as lines: all of a closed path, an open one but the
// arrow's last.
private _segments = [];
private _lastSegment = [_n - 2, _n - 1] select _closed;
if (_arrow) then {_lastSegment = _n - 3};
for "_i" from 0 to _lastSegment do {
    _segments pushBack [_path select _i, _path select ((_i + 1) % _n)];
};

// A dash's length in metres at this zoom; 0 draws solid.
private _on = 0;
if (_dash > 0) then {
    (_map ctrlMapScreenToWorld [0, 0]) params ["_x0", "_y0"];
    (_map ctrlMapScreenToWorld [MEASURE_DASH_PX * pixelW, 0]) params ["_x1", "_y1"];
    _on = sqrt (((_x1 - _x0) ^ 2) + ((_y1 - _y0) ^ 2));
};
if (_on > MEASURE_EPSILON) then {
    private _off = _on * MEASURE_GAP_PX / MEASURE_DASH_PX;
    {
        _x params ["_p", "_q"];
        private _dx = (_q select 0) - (_p select 0);
        private _dy = (_q select 1) - (_p select 1);
        private _len = sqrt (_dx * _dx + _dy * _dy);
        if (_len <= MEASURE_EPSILON) then {continue};
        private _period = (_on + _off) max (_len / MEASURE_DASH_MAX);
        private _piece = _period * _on / (_on + _off);
        private _ux = _dx / _len;
        private _uy = _dy / _len;
        for "_t" from 0 to _len step _period do {
            private _end = (_t + _piece) min _len;
            _map drawLine [
                [(_p select 0) + _ux * _t, (_p select 1) + _uy * _t, 0],
                [(_p select 0) + _ux * _end, (_p select 1) + _uy * _end, 0],
                _rgba
            ];
        };
    } forEach _segments;
} else {
    switch (true) do {
        case (_shape isEqualTo SHAPE_CIRCLE): {
            _map drawEllipse [_anchor, _radius, _radius, 0, _rgba, ""];
        };
        case (_closed && _n >= 3): {
            _map drawPolygon [_path, _rgba];
        };
        default {
            {_map drawLine [_x select 0, _x select 1, _rgba]} forEach _segments;
        };
    };
};
if (_arrow) then {
    _map drawArrow [_path select (_n - 2), _path select (_n - 1), _rgba];
};

if (_named && _text isNotEqualTo "") then {
    [_map, _anchor, _text, _rgba, "center"] call FUNC(drawLabel);
};
