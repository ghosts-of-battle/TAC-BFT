#include "script_component.hpp"
/*
 * Author: YonV
 * The nearest point of a measure's edge: the way out from inside it, the way to it
 * from outside.
 *
 * Arguments:
 * 0: Position <ARRAY>
 * 1: Measure (tacbft_c2_fnc_measureList) <HASHMAP>
 *
 * Return Value:
 * Position [x, y], [] for a measure with no points <ARRAY>
 *
 * Example:
 * [getPosATL _vehicle, _measure] call tacbft_app_airspace_fnc_edge
 *
 * Public: No
 */

params [["_pos", [0, 0], [[]]], ["_measure", createHashMap, [createHashMap]]];
_pos params ["_px", "_py"];

private _shape = _measure get "shape";
private _points = [_shape, _measure get "points", _measure get "size"] call EFUNC(bft,shapeOutline);
if (count _points < 2) exitWith {_points param [0, []]};

// A line's ends do not join.
private _sides = count _points - parseNumber (_shape in ["line", "free", "arrow"]);
private _best = [];
private _near = -1;
for "_i" from 0 to (_sides - 1) do {
    (_points select _i) params ["_ax", "_ay"];
    (_points select ((_i + 1) mod count _points)) params ["_bx", "_by"];
    private _dx = _bx - _ax;
    private _dy = _by - _ay;
    private _length = _dx * _dx + _dy * _dy;
    private _along = 0;
    if (_length > 0) then {_along = ((((_px - _ax) * _dx + (_py - _ay) * _dy) / _length) max 0) min 1};
    private _at = [_ax + _along * _dx, _ay + _along * _dy];
    private _away = _pos distance2D _at;
    if (_near < 0 || _away < _near) then {
        _near = _away;
        _best = _at;
    };
};
_best
