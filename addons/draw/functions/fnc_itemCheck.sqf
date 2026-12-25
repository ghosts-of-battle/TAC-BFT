#include "script_component.hpp"
/*
 * Author: YonV
 * Checks and tidies an item as sent (the server's FUNC(srvItemSave), and MY
 * MAP's own save). It answers the parts that are the drawing's own; id, side,
 * by, edited and measure are the caller's.
 *
 *   kind      one of KINDS
 *   channel   one of FUNC(channels)
 *   points    [[x, y], ...]: a marker one, a line or free hand two or more,
 *             a square two (opposite corners), a circle two (centre, edge),
 *             an axis 2 to 6, a task graphic two
 *   colour    [r, g, b, a]; colourKey the bar's pick
 *   width     S, M or L; dashed, fill true/false
 *   icon      a CfgMarkers class (marker); size S, M or L; dir degrees
 *   tag       "" or a measure type that fits the tool (CfgTacbftMeasures
 *             draw[]), lines and shapes only
 *   text      trimmed, at most TEXT_MAX
 *   info      the marker's information (Metis Marker's shape)
 *   axis      one of AXES (axis); task a CfgTacbftTaskShapes class (task)
 *   alt       [floor, ceiling] m or []
 *   locked    true/false
 *
 * Arguments:
 * 0: The item as sent <HASHMAP>
 *
 * Return Value:
 * 0: The item, empty when refused <HASHMAP>
 * 1: Why not, "" when it passed <STRING>
 *
 * Example:
 * ([_data] call tacbft_draw_fnc_itemCheck) params ["_item", "_why"]
 *
 * Public: No
 */

params [["_data", createHashMap, [createHashMap]]];

private _fnc_no = {
    params ["_why"];
    [createHashMap, _why]
};
private _kind = _data getOrDefault ["kind", ""];
if !(_kind isEqualType "" && {_kind in KINDS}) exitWith {["not a drawing"] call _fnc_no};
private _channel = _data getOrDefault ["channel", ""];
if !(_channel isEqualType "" && {([_channel] call FUNC(channel)) isNotEqualTo []}) exitWith {["no such channel"] call _fnc_no};

private _points = _data getOrDefault ["points", []];
if !(_points isEqualType []) exitWith {["no points"] call _fnc_no};
_points = (_points select {_x isEqualType [] && {count _x >= 2} && {(_x # 0) isEqualType 0} && {(_x # 1) isEqualType 0}}) apply {[_x # 0, _x # 1]};
private _need = switch (_kind) do {
    case KIND_MARKER: {[1, 1]};
    case KIND_LINE;
    case KIND_FREE: {[LINE_POINTS_MIN, POINTS_MAX]};
    case KIND_AXIS: {[AXIS_POINTS_MIN, AXIS_POINTS_MAX]};
    default {[2, 2]};
};
if (count _points < (_need # 0)) exitWith {["not drawn yet"] call _fnc_no};
_points resize ((count _points) min (_need # 1));

private _colour = _data getOrDefault ["colour", []];
if !(_colour isEqualType [] && {count _colour isEqualTo 4} && {_colour isEqualTypeAll 0}) then {
    _colour = (STD_COLOURS # 0) # 3;
};
private _key = _data getOrDefault ["colourKey", COLOUR_DEFAULT];
private _width = _data getOrDefault ["width", SIZE_DEFAULT];
if !(_width isEqualType "" && {_width in ["S", "M", "L"]}) then {_width = SIZE_DEFAULT};
private _size = _data getOrDefault ["size", SIZE_DEFAULT];
if !(_size isEqualType "" && {_size in ["S", "M", "L"]}) then {_size = SIZE_DEFAULT};
private _dir = _data getOrDefault ["dir", 0];
if !(_dir isEqualType 0) then {_dir = 0};
private _text = _data getOrDefault ["text", ""];
if !(_text isEqualType "") then {_text = ""};
_text = (trim _text) select [0, TEXT_MAX];
private _bool = {
    params ["_name"];
    private _v = _data getOrDefault [_name, false];
    _v isEqualTo true
};

private _item = createHashMapFromArray [
    ["kind", _kind],
    ["channel", _channel],
    ["points", _points],
    ["colour", _colour],
    ["colourKey", [COLOUR_DEFAULT, _key] select (_key isEqualType "")],
    ["width", _width],
    ["dashed", ["dashed"] call _bool],
    ["fill", ["fill"] call _bool],
    ["fillPct", [0, _data getOrDefault ["fillPct", 0]] select ((_data getOrDefault ["fillPct", 0]) in FILLS)],
    ["size", _size],
    ["dir", _dir mod DEG_TURN],
    ["text", _text],
    ["locked", ["locked"] call _bool],
    ["tag", ""],
    ["alt", []]
];

switch (_kind) do {
    case KIND_MARKER: {
        private _icon = _data getOrDefault ["icon", ""];
        if !(_icon isEqualType "" && {isClass (configFile >> "CfgMarkers" >> _icon)}) exitWith {_item = createHashMap};
        _item set ["icon", _icon];
        private _info = _data getOrDefault ["info", []];
        _item set ["info", [[], _info] select (_info isEqualType [])];
    };
    case KIND_AXIS: {
        private _axis = _data getOrDefault ["axis", ""];
        if ((AXES findIf {(_x # 0) isEqualTo _axis}) < 0) exitWith {_item = createHashMap};
        _item set ["axis", _axis];
    };
    case KIND_TASK: {
        private _task = _data getOrDefault ["task", ""];
        if !(_task isEqualType "" && {_task in ([] call FUNC(tasks))}) exitWith {_item = createHashMap};
        _item set ["task", _task];
    };
};
if (count _item isEqualTo 0) exitWith {["not a known symbol"] call _fnc_no};

// The control (DESIGN_OS.md 7.2): a measure type the tool fits. A marker named
// after a control carries it by itself (user, 2026-12-13).
private _tag = _data getOrDefault ["tag", ""];
if (_kind isEqualTo KIND_MARKER && _tag isEqualTo "") then {_tag = [_item get "icon"] call EFUNC(bft,markerControl)};
if (_kind in KINDS_TAGGED && _tag isEqualType "" && _tag isNotEqualTo "") then {
    private _type = [_tag] call EFUNC(bft,measureType);
    private _tool = createHashMapFromArray [[KIND_MARKER, TOOL_MARKER], [KIND_LINE, TOOL_LINE], [KIND_FREE, TOOL_FREE], [KIND_RECT, TOOL_SQUARE], [KIND_CIRCLE, TOOL_CIRCLE]] get _kind;
    if (_tool in (_type getOrDefault ["draw", []])) then {
        _item set ["tag", _tag];
        private _alt = _data getOrDefault ["alt", []];
        if (_alt isEqualType [] && {count _alt isEqualTo 2} && {_alt isEqualTypeAll 0} && {(_alt # 0) < (_alt # 1)}) then {
            _item set ["alt", _alt];
        };
    };
};
[_item, ""]
