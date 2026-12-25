#include "script_component.hpp"
/*
 * Author: YonV
 * Distance in metres from a world point to a shape, in 2D: 0 inside an
 * area-like shape (FUNC(shapeContains)), else to the nearest edge or line;
 * to a point, from its size ring (size = radius m). What the views' "nearby"
 * rule measures for shaped rows.
 *
 * Arguments:
 * 0: Position [x, y] (z ignored) <ARRAY>
 * 1: Shape <STRING>
 * 2: Points [[x, y], ...] <ARRAY>
 * 3: Size <NUMBER, ARRAY>
 *
 * Return Value:
 * Distance m, -1 for no points <NUMBER>
 *
 * Example:
 * [getPosATL player, "line", _points, 0] call tacbft_bft_fnc_shapeDistance
 *
 * Public: Yes
 */

params [["_pos", [0, 0], [[]]], ["_shape", "", [""]], ["_points", [], [[]]], ["_size", 0, [0, []]]];

if (_points isEqualTo [] || {count _pos < 2}) exitWith {-1};
if ([_pos, _shape, _points, _size] call FUNC(shapeContains)) exitWith {0};

if (_shape in SHAPES_SPOT) exitWith {
    private _radius = if (_size isEqualType []) then {_size param [0, 0]} else {_size};
    private _centre = _points select 0;
    ((_pos distance2D _centre) - _radius) max 0
};

private _closed = !(_shape in SHAPES_OPEN);
private _path = if (_closed) then {[_shape, _points, _size] call FUNC(shapeOutline)} else {_points};
private _n = count _path;
if (_n isEqualTo 1) exitWith {[_pos, _path select 0, _path select 0] call FUNC(segmentDistance)};
private _last = [_n - 2, _n - 1] select _closed;
private _best = -1;
for "_i" from 0 to _last do {
    private _d = [_pos, _path select _i, _path select ((_i + 1) % _n)] call FUNC(segmentDistance);
    if (_best < 0 || _d < _best) then {_best = _d};
};
_best
