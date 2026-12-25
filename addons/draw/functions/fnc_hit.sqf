#include "script_component.hpp"
/*
 * Author: YonV
 * The item under a point of the map: the nearest one shown on the open
 * device within HIT_PX of a marker, a line, an outline or a graphic's part, or
 * inside a filled shape or an axis band. For the Delete key, the double
 * click and dragging (TODO_BFT_DRAW_BAR.md "For Code" 7, 8).
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Screen position [x, y] <ARRAY>
 * 2: Only items this player may change (FUNC(canEdit)) <BOOL> (optional, default true)
 *
 * Return Value:
 * Item, empty for none <HASHMAP>
 *
 * Example:
 * [_map, getMousePosition] call tacbft_draw_fnc_hit
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_screen", [], [[]]], ["_editable", true, [false]]];

if (isNull _map || {count _screen < 2}) exitWith {createHashMap};
private _mpp = [_map] call FUNC(mapScale);
private _at = _map ctrlMapScreenToWorld _screen;
private _reach = HIT_PX * _mpp;
private _class = [] call EFUNC(bft,viewClass);
private _fnc_path = {
    params ["_points", ["_closed", false]];
    private _path = +_points;
    if (_closed && {count _points > 2}) then {_path pushBack (_points # 0)};
    private _best = 1e9;
    for "_i" from 0 to (count _path - 2) do {
        _best = _best min ([_at, _path # _i, _path # (_i + 1)] call EFUNC(bft,segmentDistance));
    };
    _best
};

private _best = createHashMap;
private _bestD = _reach;
{
    if (!([_x, _class] call FUNC(shown)) || {_editable && {!([player, _x] call FUNC(canEdit))}}) then {continue};
    private _points = _x get "points";
    private _d = switch (_x get "kind") do {
        case KIND_MARKER: {((_points # 0) distance2D _at) - MARKER_PX / 2 * _mpp};
        case KIND_LINE;
        case KIND_FREE: {[_points] call _fnc_path};
        case KIND_RECT: {
            (_points # 0) params ["_x1", "_y1"];
            (_points param [1, _points # 0]) params ["_x2", "_y2"];
            private _corners = [[_x1, _y1], [_x2, _y1], [_x2, _y2], [_x1, _y2]];
            [[_corners, true] call _fnc_path, 0] select ((_x getOrDefault ["fill", false]) && {[_at # 0, _at # 1, 0] inPolygon (_corners apply {[_x # 0, _x # 1, 0]})})
        };
        case KIND_CIRCLE: {
            private _r = (_points # 0) distance2D (_points param [1, _points # 0]);
            private _from = (_points # 0) distance2D _at;
            [abs (_from - _r), 0] select ((_x getOrDefault ["fill", false]) && _from <= _r)
        };
        case KIND_AXIS: {
            private _outline = ([_x] call FUNC(geometry)) param [1, []];
            [[_outline, true] call _fnc_path, 0] select (count _outline > 2 && {[_at # 0, _at # 1, 0] inPolygon (_outline apply {[_x # 0, _x # 1, 0]})})
        };
        case KIND_TASK: {
            private _near = 1e9;
            {
                if ((_x # 0) isNotEqualTo "t") then {_near = _near min ([_x # 1, (_x # 0) isEqualTo "z"] call _fnc_path)};
            } forEach ([_x] call FUNC(geometry));
            _near
        };
        default {1e9};
    };
    if (_d <= _bestD) then {_bestD = _d; _best = _x};
} forEach ([] call FUNC(items));
_best
