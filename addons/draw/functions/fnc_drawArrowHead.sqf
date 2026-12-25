#include "script_component.hpp"
/*
 * Author: YonV
 * An arrow head on the last point of a path, ARROW_PX long at the current
 * zoom, ARROW_DEG either side.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Points [[x, y], ...] <ARRAY>
 * 2: RGBA <ARRAY>
 * 3: Width px <NUMBER>
 * 4: Metres per pixel <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _points, _rgba, 2, _mpp] call tacbft_draw_fnc_drawArrowHead
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_points", [], [[]]], ["_rgba", [1, 1, 1, 1], [[]]], ["_px", 2, [0]], ["_mpp", 1, [0]]];

if (count _points < 2) exitWith {};
private _tip = _points select -1;
private _from = _points select -2;
private _dir = ((_tip # 0) - (_from # 0)) atan2 ((_tip # 1) - (_from # 1));
private _len = (ARROW_PX + _px) * _mpp;
private _left = [(_tip # 0) - _len * sin (_dir - ARROW_DEG), (_tip # 1) - _len * cos (_dir - ARROW_DEG)];
private _right = [(_tip # 0) - _len * sin (_dir + ARROW_DEG), (_tip # 1) - _len * cos (_dir + ARROW_DEG)];
[_map, [_left, _tip, _right], _rgba, _px, false, false, _mpp] call FUNC(drawPath);
