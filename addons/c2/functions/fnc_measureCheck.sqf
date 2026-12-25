#include "script_component.hpp"
/*
 * Author: YonV
 * Checks and tidies a measure or a plain drawing, from a client's request
 * (FUNC(srvMeasureSave)) or an order's document (FUNC(srvOrderLoad)). It
 * answers the parts that are the drawing's own; id, side, by, source and
 * created are the caller's.
 *
 *   type      a CfgTacbftMeasures class (tacbft_bft_fnc_measureType), "" for a
 *             plain drawing
 *   shape     one the type allows; a drawing any of SHAPES_DRAWING
 *   points    [[x, y], ...]: a line, an arrow, a corridor two or more, an
 *             area three or more, every other shape one (its centre)
 *   size      corridor width, circle radius (m); rectangle and ellipse
 *             [a, b, angle]; 0 for the rest
 *   name      trimmed, upper case, at most NAME_MAX; a measure and a label
 *             must have one
 *   owner     [squad|platoon|shared, name]; a type on an air layer defaults
 *             to shared
 *   alt       [floor, ceiling] m, floor below ceiling, or []: required when
 *             the type's alt says so, dropped when it says none
 *   board     0, or its order number 1-BOARD_COLUMNS, for a board type
 *   icon      a point's CfgMarkers icon, else "" (its type's pointIcon)
 *   a drawing colour [r, g, b, a], dash 0/1, audience squad|platoon|side
 *
 * Arguments:
 * 0: The drawing as sent <HASHMAP>
 *
 * Return Value:
 * 0: The measure, empty when refused <HASHMAP>
 * 1: Why not, "" when it passed <STRING>
 *
 * Example:
 * ([_data] call tacbft_c2_fnc_measureCheck) params ["_measure", "_why"]
 *
 * Public: No
 */

params [["_data", createHashMap, [createHashMap]]];

private _fnc_number = {_this isEqualType 0 && {finite _this}};

private _type = _data getOrDefault ["type", ""];
private _shape = _data getOrDefault ["shape", ""];
private _name = _data getOrDefault ["name", ""];
private _points = _data getOrDefault ["points", []];
private _size = _data getOrDefault ["size", 0];
private _alt = _data getOrDefault ["alt", []];
private _board = _data getOrDefault ["board", 0];
private _owner = _data getOrDefault ["owner", []];
if !(_type isEqualType "" && _shape isEqualType "" && _name isEqualType "" && _points isEqualType [] && _alt isEqualType [] && _owner isEqualType []) exitWith {
    [createHashMap, "the drawing is not readable"]
};
_shape = toLower _shape;
_name = toUpper trim _name;
if (count _name > NAME_MAX) then {_name = _name select [0, NAME_MAX]};

// --- the type, or a plain drawing ------------------------------------------
private _props = createHashMap;
if (_type isNotEqualTo "") then {
    _props = [_type] call EFUNC(bft,measureType);
};
if (_type isNotEqualTo "" && {_props isEqualTo createHashMap}) exitWith {[createHashMap, format ["no measure type %1", _type]]};
private _allowed = [SHAPES_DRAWING, _props getOrDefault ["shapes", []]] select (_type isNotEqualTo "");
if !(_shape in _allowed) exitWith {[createHashMap, format ["a %1 cannot be a %2", [_props getOrDefault ["displayname", _type], "drawing"] select (_type isEqualTo ""), _shape]]};
if (_name isEqualTo "" && {_type isNotEqualTo "" || _shape isEqualTo SHAPE_LABEL}) exitWith {[createHashMap, "it needs a name"]};

// --- the points ---------------------------------------------------------------
private _clean = [];
{
    if (_x isEqualType [] && {count _x >= 2} && {(_x # 0) call _fnc_number} && {(_x # 1) call _fnc_number}) then {
        _clean pushBack [_x # 0, _x # 1];
    };
} forEach _points;
private _need = switch (true) do {
    case (_shape in SHAPES_PATH): {PATH_MIN};
    case (_shape isEqualTo SHAPE_AREA): {AREA_MIN};
    default {1};
};
if (count _clean < _need || {count _clean isNotEqualTo count _points}) exitWith {[createHashMap, format ["a %1 needs %2 point%3 or more", _shape, _need, ["s", ""] select (_need isEqualTo 1)]]};
if (count _clean > POINTS_MAX) exitWith {[createHashMap, format ["at most %1 points", POINTS_MAX]]};
if (_shape in SHAPES_CENTRE) then {_clean = [_clean # 0]};

// --- the size -------------------------------------------------------------------
private _sizeOk = switch (true) do {
    case (_shape in SHAPES_SIZED_NUMBER): {(_size call _fnc_number) && {_size > 0 && _size <= SIZE_MAX}};
    case (_shape in SHAPES_SIZED_ARRAY): {
        _size isEqualType [] && {count _size isEqualTo RECT_SIZE_COUNT} && {(_size findIf {!(_x call _fnc_number)}) < 0}
            && {(_size # 0) > 0} && {(_size # 1) > 0} && {(_size # 0) <= SIZE_MAX} && {(_size # 1) <= SIZE_MAX}
    };
    default {_size = 0; true};
};
if (!_sizeOk) exitWith {[createHashMap, format ["a %1 needs its size", _shape]]};

// --- altitude band, board number, owner -----------------------------------------
private _altMode = _props getOrDefault ["alt", ALT_NONE];
if (_alt isNotEqualTo []) then {
    if !(count _alt isEqualTo ALT_COUNT && {(_alt findIf {!(_x call _fnc_number)}) < 0} && {(_alt # 0) >= 0} && {(_alt # 0) < (_alt # 1)}) then {_alt = [-1]};
};
if (_alt isEqualTo [-1]) exitWith {[createHashMap, "the altitude band is a floor below a ceiling, in metres"]};
if (_type isEqualTo "" || _altMode isEqualTo ALT_NONE) then {_alt = []};
if (_altMode isEqualTo ALT_REQUIRED && {_alt isEqualTo []}) exitWith {[createHashMap, "it needs an altitude band"]};

if !(_board call _fnc_number) then {_board = 0};
_board = (round _board) max 0 min BOARD_COLUMNS;
if (_type isEqualTo "" || {(_props getOrDefault ["board", 0]) isEqualTo 0}) then {_board = 0};

private _air = (_props getOrDefault ["layer", LAYER_MEASURES]) in LAYERS_AIR;
_owner params [["_ownerKind", "", [""]], ["_ownerName", "", [""]]];
_ownerKind = toLower _ownerKind;
if !(_ownerKind in OWNER_KINDS) then {_ownerKind = OWNER_SHARED};
if (_air && {_owner isEqualTo []}) then {_ownerKind = OWNER_SHARED};
if (_ownerKind isEqualTo OWNER_SHARED) then {_ownerName = ""};
if (_ownerKind isNotEqualTo OWNER_SHARED && {(trim _ownerName) isEqualTo ""}) exitWith {[createHashMap, format ["a %1 owner needs its name", _ownerKind]]};

// A point may carry a CfgMarkers icon to draw it with instead of its type's
// (a marker with a control, tacbft_draw_fnc_srvC2).
private _icon = _data getOrDefault ["icon", ""];
if !(_shape isEqualTo SHAPE_POINT && _icon isEqualType "" && {isClass (configFile >> "CfgMarkers" >> _icon)}) then {_icon = ""};

private _measure = createHashMapFromArray [
    ["type", _type],
    ["name", _name],
    ["owner", [_ownerKind, trim _ownerName]],
    ["shape", _shape],
    ["points", _clean],
    ["size", _size],
    ["alt", _alt],
    ["board", _board],
    ["icon", _icon]
];

// --- a plain drawing's own style and audience ------------------------------------
if (_type isEqualTo "") then {
    private _colour = _data getOrDefault ["colour", COLOUR_INK];
    if !(_colour isEqualType [] && {count _colour isEqualTo count COLOUR_INK} && {(_colour findIf {!(_x call _fnc_number) || {_x < 0 || _x > 1}}) < 0}) then {_colour = COLOUR_INK};
    private _dash = _data getOrDefault ["dash", 0];
    private _audience = _data getOrDefault ["audience", AUDIENCE_SIDE];
    if !(_audience isEqualType "" && {_audience in AUDIENCES}) then {_audience = AUDIENCE_SIDE};
    _measure set ["colour", _colour];
    _measure set ["dash", parseNumber (_dash isEqualTo 1)];
    _measure set ["audience", _audience];
};

[_measure, ""]
