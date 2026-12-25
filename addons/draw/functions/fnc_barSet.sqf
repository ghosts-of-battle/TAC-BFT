#include "script_component.hpp"
/*
 * Author: YonV
 * One pick in the bar, and what goes with it:
 *
 *     tool      a new DRAW tool starts over: no presses, no tag
 *     pick      an entry of a tab: a marker class; a unit type (PICK_UNIT),
 *               its class the side's; an axis arrow or a task graphic
 *               (PICK_AXIS, PICK_TASK), whose presses start over
 *     colour    a colour picked by hand (an axis keeps it); a side's gives a
 *               unit that side's shape
 *     tag       a tag: its altitude band starts empty
 *     dir       a direction: it is sent with the marker (dirArrow)
 *
 * Arguments:
 * 0: Key <STRING>
 * 1: Value <ANY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["tool", "LINE"] call tacbft_draw_fnc_barSet
 *
 * Public: No
 */

params [["_key", "", [""]], "_value"];

private _state = [] call FUNC(barState);
switch (_key) do {
    case "tool": {
        _state set ["points", []];
        _state set ["done", false];
        _state set ["tag", ""];
        _state set ["axis", ""];
        _state set ["task", ""];
    };
    case "pick": {
        private _axis = "";
        private _task = "";
        switch (true) do {
            case (_value find PICK_AXIS isEqualTo 0): {
                _axis = _value select [count PICK_AXIS];
                _state set ["colourPicked", false];
            };
            case (_value find PICK_TASK isEqualTo 0): {_task = _value select [count PICK_TASK]};
            case (_value find PICK_UNIT isEqualTo 0): {
                private _unit = _value select [count PICK_UNIT];
                _state set ["unit", _unit];
                _state set ["icon", [_unit, _state get "side"] call FUNC(unitIcon)];
            };
            default {
                _state set ["unit", ""];
                _state set ["icon", _value];
            };
        };
        _state set ["axis", _axis];
        _state set ["task", _task];
        // Another icon, another control: the one it carries (FUNC(itemCheck)).
        _state set ["tag", ""];
        _state set ["alt", []];
        _state set ["altFloor", ""];
        _state set ["altCeil", ""];
        if (_axis isNotEqualTo "" || _task isNotEqualTo "") then {
            _state set ["points", []];
            _state set ["done", false];
        };
    };
    case "colour": {
        _state set ["colourPicked", true];
        if ((SIDES findIf {(_x # 0) isEqualTo _value}) >= 0) then {
            _state set ["side", _value];
            private _unit = _state get "unit";
            if (_unit isNotEqualTo "") then {_state set ["icon", [_unit, _value] call FUNC(unitIcon)]};
        };
    };
    case "fillPct": {_state set ["fill", _value > 0]};
    case "tag": {
        _state set ["alt", []];
        _state set ["altFloor", ""];
        _state set ["altCeil", ""];
    };
    // A direction picked is shown: the icon turns and the arrow draws.
    case "dir": {_state set ["dirArrow", true]};
};
if (_key isNotEqualTo "pick") then {_state set [_key, _value]};
[] call FUNC(barRedraw);
