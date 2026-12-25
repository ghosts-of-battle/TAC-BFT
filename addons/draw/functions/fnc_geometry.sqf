#include "script_component.hpp"
/*
 * Author: YonV
 * The worked-out shape of an axis or a task graphic (FUNC(axisShape),
 * FUNC(taskParts)), kept per item until the item changes: built on place or
 * edit, not every frame.
 *
 * Arguments:
 * 0: Item <HASHMAP>
 *
 * Return Value:
 * Axis: [triangles, outline, middle]; task: parts; [] for other kinds <ARRAY>
 *
 * Example:
 * [_item] call tacbft_draw_fnc_geometry
 *
 * Public: No
 */

params [["_item", createHashMap, [createHashMap]]];

private _kind = _item getOrDefault ["kind", ""];
if !(_kind in [KIND_AXIS, KIND_TASK]) exitWith {[]};
private _key = str [_item getOrDefault ["id", ""], _item get "points", _item getOrDefault ["width", ""], _item getOrDefault ["colourKey", ""], _item getOrDefault ["task", ""]];
private _cached = GVAR(geomCache) getOrDefault [_key, []];
if (_cached isNotEqualTo []) exitWith {_cached};
if (count GVAR(geomCache) > 500) then {GVAR(geomCache) = createHashMap};
private _points = _item get "points";
private _shape = if (_kind isEqualTo KIND_AXIS) then {
    [_points, (AXIS_WIDTHS) getOrDefault [_item getOrDefault ["width", SIZE_DEFAULT], (AXIS_WIDTHS) get SIZE_DEFAULT]] call FUNC(axisShape)
} else {
    [_item get "task", _points # 0, _points param [1, _points # 0], (_item getOrDefault ["colourKey", ""]) isEqualTo "opfor"] call FUNC(taskParts)
};
GVAR(geomCache) set [_key, _shape];
_shape
