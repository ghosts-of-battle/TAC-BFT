#include "script_component.hpp"
/*
 * Author: YonV
 * The item the bar holds, from its state: what PLACE sends, and what the map
 * shows while it is drawn (with the cursor as the next press).
 *
 *     MARKER      the picked icon at the press; on AXIS an axis through the
 *                 presses; on ATTACK, DEFEND or OBSTACLE the graphic between
 *                 two presses
 *     LINE, FREE  through the presses
 *     SQUARE      between two corners
 *     CIRCLE      centre and edge
 *
 * Arguments:
 * 0: With the cursor as the next press <BOOL> (optional, default false)
 *
 * Return Value:
 * Item, empty when nothing is drawn yet <HASHMAP>
 *
 * Example:
 * [true] call tacbft_draw_fnc_barItem
 *
 * Public: No
 */

params [["_withCursor", false, [false]]];

private _state = [] call FUNC(barState);
private _tool = _state get "tool";
private _kind = (TOOL_KINDS) getOrDefault [_tool, KIND_MARKER];
if (_kind isEqualTo KIND_MARKER) then {
    if ((_state get "axis") isNotEqualTo "") then {_kind = KIND_AXIS};
    if ((_state get "task") isNotEqualTo "") then {_kind = KIND_TASK};
};
private _points = +(_state get "points");
private _cursor = _state getOrDefault ["cursor", []];
private _open = _withCursor && {!(_state get "done")} && {count _cursor >= 2};
switch (_kind) do {
    case KIND_MARKER: {
        if (_points isEqualTo [] && _open) then {_points = [_cursor]};
        _points = _points select [0, 1];
    };
    case KIND_LINE;
    case KIND_AXIS: {
        if (_open && {_points isNotEqualTo []}) then {_points pushBack _cursor};
    };
    case KIND_FREE: {};
    default {
        if (_open && {count _points isEqualTo 1}) then {_points pushBack _cursor};
        _points = _points select [0, 2];
    };
};
if (_points isEqualTo []) exitWith {createHashMap};

private _colourKey = _state get "colour";
private _icon = _state get "icon";
private _axis = AXES param [AXES findIf {(_x # 0) isEqualTo (_state get "axis")}, []];
// An axis takes its arrow's colour until another is picked.
if (_kind isEqualTo KIND_AXIS && {!(_state getOrDefault ["colourPicked", false])}) then {
    _colourKey = _axis param [2, _colourKey];
};
private _info = [
    [_colourKey, _state get "planned", _state get "hq"],
    [_icon, _state getOrDefault ["mod1", ""], _state getOrDefault ["mod2", ""]],
    [_state get "echelon", (_state get "strength") in [1, 3], (_state get "strength") in [2, 3]],
    _state get "designation",
    _state get "additional",
    _state get "higher",
    _state get "condition",
    [_state getOrDefault ["dtg", ""], TIME_ZONE, false],
    [-1, _state get "dir"] select (_state get "dirArrow")
];
createHashMapFromArray [
    ["id", _state get "edit"],
    ["kind", _kind],
    ["channel", _state get "channel"],
    ["points", _points],
    ["colour", [_colourKey, _icon] call FUNC(colourOf)],
    ["colourKey", _colourKey],
    ["width", _state get "width"],
    ["dashed", _state get "dashed"],
    ["fill", _state get "fill"],
    ["fillPct", _state getOrDefault ["fillPct", 0]],
    ["icon", _icon],
    ["size", _state get "size"],
    // The icon stays upright; the direction is the arrow (info, as cTab).
    ["dir", 0],
    ["text", _state get "text"],
    ["tag", [_state get "tag", ""] select !(_kind in KINDS_TAGGED)],
    ["info", [[], _info] select (_kind isEqualTo KIND_MARKER)],
    ["axis", _state get "axis"],
    ["task", _state get "task"],
    ["alt", [_state getOrDefault ["altFloor", ""], _state getOrDefault ["altCeil", ""]] call {
        params ["_floor", "_ceil"];
        [[], [parseNumber _floor, parseNumber _ceil]] select (_floor isNotEqualTo "" && _ceil isNotEqualTo "")
    }],
    ["locked", _state get "locked"]
]
