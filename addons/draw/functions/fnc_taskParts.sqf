#include "script_component.hpp"
/*
 * Author: YonV
 * A task graphic placed on the map (CfgTacbftTaskShapes): its parts from unit
 * space to the world. A line graphic runs from the first press (0, 0) to the
 * second (1, 0), y to the left, scaled by the length; an area graphic takes
 * the presses as opposite corners. Arcs come back as lines.
 *
 * Arguments:
 * 0: Task id <STRING>
 * 1: First press [x, y] <ARRAY>
 * 2: Second press [x, y] <ARRAY>
 * 3: The enemy form <BOOL> (optional, default false)
 *
 * Return Value:
 * Parts [["l"|"d"|"a"|"z", [[x, y], ...]] or ["t", text, [x, y]], ...] <ARRAY>
 *
 * Example:
 * ["seize", _a, _b] call tacbft_draw_fnc_taskParts
 *
 * Public: No
 */

params [["_task", "", [""]], ["_a", [], [[]]], ["_b", [], [[]]], ["_hostile", false, [false]]];

private _row = ([] call FUNC(tasks)) getOrDefault [_task, []];
if (_row isEqualTo [] || {count _a < 2} || {count _b < 2}) exitWith {[]};
_row params ["", "", "_kind", "_parts", "_enemy"];
if (_hostile && {_enemy isNotEqualTo []}) then {_parts = _enemy};

private _ux = (_b # 0) - (_a # 0);
private _uy = (_b # 1) - (_a # 1);
private _fnc_world = if (_kind isEqualTo TASK_AREA) then {
    {[(_a # 0) + (_this # 0) * _ux, (_a # 1) + (_this # 1) * _uy]}
} else {
    {[(_a # 0) + (_this # 0) * _ux - (_this # 1) * _uy, (_a # 1) + (_this # 0) * _uy + (_this # 1) * _ux]}
};

private _out = [];
{
    _x params [["_what", ""]];
    switch (_what) do {
        case "t": {
            _x params ["", ["_text", ""], ["_at", [0, 0]]];
            _out pushBack ["t", _text, _at call _fnc_world];
        };
        case "c": {
            _x params ["", ["_centre", [0, 0]], ["_r", 0], ["_from", 0], ["_to", DEG_TURN]];
            private _line = [];
            private _steps = (ceil (abs (_to - _from) / ARC_STEP)) max 1;
            for "_s" from 0 to _steps do {
                private _deg = _from + (_to - _from) * _s / _steps;
                _line pushBack ([(_centre # 0) + _r * cos _deg, (_centre # 1) + _r * sin _deg] call _fnc_world);
            };
            _out pushBack ["l", _line];
        };
        default {
            _x params ["", ["_points", []]];
            _out pushBack [_what, _points apply {_x call _fnc_world}];
        };
    };
} forEach _parts;
_out
