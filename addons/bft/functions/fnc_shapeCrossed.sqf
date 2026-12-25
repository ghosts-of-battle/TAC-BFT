#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a move from one point to another crosses a shape, in 2D: the line
 * itself for line, free and arrow, the outline for area-like shapes (in or
 * out), the size ring round a point (size = radius m). A label is never
 * crossed. Half open, as FUNC(segmentsCross): a move that starts on a line
 * does not count.
 *
 * Arguments:
 * 0: From [x, y] (z ignored) <ARRAY>
 * 1: To [x, y] (z ignored) <ARRAY>
 * 2: Shape <STRING>
 * 3: Points [[x, y], ...] <ARRAY>
 * 4: Size <NUMBER, ARRAY>
 *
 * Return Value:
 * Crossed <BOOL>
 *
 * Example:
 * [_last, getPosATL player, "line", _points, 0] call tacbft_bft_fnc_shapeCrossed
 *
 * Public: Yes
 */

params [["_from", [0, 0], [[]]], ["_to", [0, 0], [[]]], ["_shape", "", [""]], ["_points", [], [[]]], ["_size", 0, [0, []]]];

if (_points isEqualTo [] || {count _from < 2} || {count _to < 2}) exitWith {false};

// Round shapes: in and out differ, or the move passes through from outside.
// The ellipse is scaled to a circle of radius 1 first (the test survives it).
private _fnc_round = {
    params ["_f", "_t", "_r"];
    if (_r <= 0) exitWith {false};
    private _origin = [0, 0];
    private _inF = ((_f select 0) ^ 2) + ((_f select 1) ^ 2) <= _r * _r;
    private _inT = ((_t select 0) ^ 2) + ((_t select 1) ^ 2) <= _r * _r;
    if (_inF isNotEqualTo _inT) exitWith {true};
    !_inF && {([_origin, _f, _t] call FUNC(segmentDistance)) < _r}
};

(_points select 0) params [["_cx", 0, [0]], ["_cy", 0, [0]]];
private _sizes = [[_size, _size, 0], _size] select (_size isEqualType []);
_sizes params [["_a", 0, [0]], ["_b", 0, [0]], ["_angle", 0, [0]]];
private _fnc_local = {
    params ["_p"];
    [(_p select 0) - _cx, (_p select 1) - _cy]
};

switch (_shape) do {
    case SHAPE_CIRCLE: {[[_from] call _fnc_local, [_to] call _fnc_local, _a] call _fnc_round};
    case SHAPE_POINT: {[[_from] call _fnc_local, [_to] call _fnc_local, _a] call _fnc_round};
    case SHAPE_LABEL: {false};
    case SHAPE_ELLIPSE: {
        private _hit = false;
        if (_a > 0 && _b > 0) then {
            private _cos = cos _angle;
            private _sin = sin _angle;
            private _fnc_unit = {
                params ["_p"];
                ([_p] call _fnc_local) params ["_dx", "_dy"];
                [(_dx * _cos - _dy * _sin) / _a, (_dx * _sin + _dy * _cos) / _b]
            };
            _hit = [[_from] call _fnc_unit, [_to] call _fnc_unit, 1] call _fnc_round;
        };
        _hit
    };
    default {
        private _closed = !(_shape in SHAPES_OPEN);
        private _path = if (_closed) then {[_shape, _points, _size] call FUNC(shapeOutline)} else {_points};
        private _n = count _path;
        private _last = [_n - 2, _n - 1] select _closed;
        if (_closed && _n < 3) then {_last = -1};
        private _hit = false;
        for "_i" from 0 to _last do {
            if ([_from, _to, _path select _i, _path select ((_i + 1) % _n)] call FUNC(segmentsCross)) exitWith {_hit = true};
        };
        _hit
    };
}
