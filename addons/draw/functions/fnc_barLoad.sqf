#include "script_component.hpp"
/*
 * Author: YonV
 * Loads a placed item into the bar to change it (a double-click on one's own
 * item; DESIGN_BFT_UI.md section 14, "Editable after placing"): every field
 * filled in - tool, points, colour, size, width, direction, text, channel,
 * tag, fill, dashed, locked, altitude band, the marker's information. PLACE
 * saves it under the same id; CANCEL leaves it as it was.
 *
 * Arguments:
 * 0: Item <HASHMAP>
 *
 * Return Value:
 * Loaded <BOOL>
 *
 * Example:
 * [_item] call tacbft_draw_fnc_barLoad
 *
 * Public: No
 */

params [["_item", createHashMap, [createHashMap]]];

if (count _item isEqualTo 0) exitWith {false};
private _state = [] call FUNC(barReset);
private _kind = _item get "kind";
private _tool = switch (_kind) do {
    case KIND_LINE: {TOOL_LINE};
    case KIND_FREE: {TOOL_FREE};
    case KIND_RECT: {TOOL_SQUARE};
    case KIND_CIRCLE: {TOOL_CIRCLE};
    default {TOOL_MARKER};
};
_state set ["tool", _tool];
_state set ["points", +(_item get "points")];
_state set ["done", true];
_state set ["edit", _item get "id"];
{
    _x params ["_from", "_to"];
    _state set [_to, _item getOrDefault [_from, _state get _to]];
} forEach [
    ["colourKey", "colour"], ["size", "size"], ["width", "width"], ["dir", "dir"], ["text", "text"],
    ["channel", "channel"], ["tag", "tag"], ["fill", "fill"], ["fillPct", "fillPct"], ["dashed", "dashed"], ["locked", "locked"]
];
_state set ["colourPicked", true];
(_item getOrDefault ["alt", []]) params [["_floor", ""], ["_ceil", ""]];
_state set ["altFloor", [str _floor, ""] select (_floor isEqualTo "")];
_state set ["altCeil", [str _ceil, ""] select (_ceil isEqualTo "")];

switch (_kind) do {
    case KIND_AXIS: {
        _state set ["axis", _item getOrDefault ["axis", ""]];
        _state set ["tab", TAB_ATTACK];
    };
    case KIND_TASK: {
        private _task = _item getOrDefault ["task", ""];
        _state set ["task", _task];
        _state set ["tab", (([] call FUNC(tasks)) getOrDefault [_task, [TAB_ATTACK]]) # 0];
    };
    case KIND_MARKER: {
        private _icon = _item getOrDefault ["icon", ICON_FALLBACK];
        _state set ["icon", _icon];
        // A unit's marker is its type on its side; the side is its colour's when
        // that is one (a type the game has not for a side stands in another's shape).
        ([_icon] call FUNC(unitOf)) params [["_unit", ""], ["_side", COLOUR_DEFAULT]];
        private _key = _state get "colour";
        if ((SIDES findIf {(_x # 0) isEqualTo _key}) >= 0) then {_side = _key};
        _state set ["unit", _unit];
        _state set ["side", _side];
        private _pick = [PICK_UNIT + _unit, _icon] select (_unit isEqualTo "");
        private _tabs = ([] call FUNC(catalog)) # 0;
        private _at = _tabs findIf {((_x # 3) findIf {(_x # 0) == _pick}) > -1};
        if (_at > -1) then {_state set ["tab", (_tabs # _at) # 0]};
        (_item getOrDefault ["info", []]) params [["_frame", [], [[]]], ["_parts", [], [[]]], ["_echelon", [], [[]]], ["_designation", "", [""]], ["_additional", "", [""]], ["_higher", "", [""]], ["_condition", 0, [0]], ["_dtg", [], [[]]], ["_direction", -1, [0]]];
        _frame params ["", ["_planned", false, [false]], ["_hq", false, [false]]];
        _parts params ["", ["_mod1", "", [""]], ["_mod2", "", [""]]];
        _state set ["mod1", _mod1];
        _state set ["mod2", _mod2];
        _echelon params [["_level", 0, [0]], ["_reinforced", false, [false]], ["_reduced", false, [false]]];
        _state set ["echelon", _level];
        _state set ["strength", (parseNumber _reinforced) + 2 * (parseNumber _reduced)];
        _state set ["designation", _designation];
        _state set ["additional", _additional];
        _state set ["higher", _higher];
        _state set ["condition", _condition];
        _state set ["planned", _planned];
        _state set ["hq", _hq];
        _state set ["dtg", _dtg param [0, ""]];
        if (_direction >= 0) then {
            _state set ["dirArrow", true];
            _state set ["dir", _direction];
        };
    };
};
[] call FUNC(barRedraw);
true
