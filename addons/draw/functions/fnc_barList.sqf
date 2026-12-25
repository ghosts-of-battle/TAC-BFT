#include "script_component.hpp"
/*
 * Author: YonV
 * The draw card on a list host (HOST_LIST: the ATAK phones' DRAW, the BMS
 * handheld's big screen), FUNC(bar) hands over to it there. Every part the
 * tablet's card has, on the same state and the same handlers (FUNC(barCells),
 * FUNC(barSet), FUNC(barEdit), FUNC(layerPick), FUNC(barPlace), FUNC(undo)),
 * laid out for the 16:7 screen: wide and short, so side by side, meant to
 * need little or no scroll at the default text size (not checked in game),
 * the map left of it (user, 2026-12-24: "It needs to be similar in
 * functionality to the big tablet", "redesign the window to fit the new
 * format of the screen ... not just cram them in", "what you've been doing is
 * just taking shit away"). One text size; the picked cell outlined.
 *
 *     top row     the tools LINE SQUARE CIRCLE FREE MARKER as icons and the
 *                 picked tool's name; MARK or EDIT and the grid at the right
 *     MARKER      left: the tabs BAR_LIST_TAB_COLS across (one a row ran the
 *                 card off the screen, user 2026-12-24), under them the picked
 *                 icon's name, an air control's altitude band, the tab's
 *                 icons (a unit in the side's shape); under those DRAW ON
 *                 LAYER, NAME OR NUMBER (Enter places), PLACE CANCEL UNDO
 *                 REDO. Right: SIDE AND COLOUR (the sides labelled, the
 *                 colours as squares), then ICON SIZE with DESTROYED, UNIT
 *                 SIZE, DIRECTION three across like a compass - or, on a task
 *                 tab, WIDTH
 *     LINE, FREE, left: CONTROL (its drop-down, an air control's altitude
 *     SQUARE,     band), how to draw it or a circle's radius, WIDTH / STYLE or
 *     CIRCLE      FILL / STYLE, then the layer, the text box and the actions.
 *                 Right: SIDE AND COLOUR
 *
 * With less room than both columns need, the parts stand one under the other
 * in the tablet's order and the pane scrolls.
 *
 * Arguments:
 * 0: Body to draw into <CONTROL>
 * 1: Width <NUMBER>
 * 2: Height <NUMBER>
 *
 * Return Value:
 * Height used, for the host's scroll <NUMBER>
 *
 * Example:
 * [_body, _w, _h] call tacbft_draw_fnc_barList
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
private _display = ctrlParent _body;
private _state = [] call FUNC(barState);
(([] call FUNC(catalog))) params ["_tabs", "_colours"];

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent"];
private _solid = [_ground # 0, _ground # 1, _ground # 2, 1];
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _fontH = [] call EFUNC(tacpad,fontH);
private _rowH = LIST_ROW_ONE;
private _lineH = LIST_HEAD_K * ([TEXT_BODY] call EFUNC(tacpad,textH));
private _padX = LIST_PAD_X;
private _gapX = LIST_GAP_PX * pixelW;
private _gapY = LIST_GAP_Y;
private _gap = [_gapX, _gapY];
private _colGap = LIST_COLUMN_GAP * _padX;
// A square cell the row's height.
private _square = _rowH * pixelW / pixelH;
private _tool = _state get "tool";
private _marker = _tool isEqualTo TOOL_MARKER;
// The column being drawn: its left, its width, and the next row's top.
private _cx = _padX;
private _cw = _w - 2 * _padX;
private _rowY = 0;

// A section header (tacbft_tacpad_fnc_listHead).
private _fnc_head = {
    params ["_name"];
    _rowY = _rowY + ([_body, [_cx - _padX, _rowY, _cw + 2 * _padX], _name] call EFUNC(tacpad,listHead));
};
// A line of words, wrapped at the column's width, never set smaller.
private _fnc_lines = {
    params ["_text", "_colour"];
    private _lines = [];
    private _now = "";
    {
        private _try = [_x, _now + " " + _x] select (_now isNotEqualTo "");
        if (_now isNotEqualTo "" && {(_try getTextWidth [FONT_LABEL, _fontH]) > _cw}) then {
            _lines pushBack _now;
            _now = _x;
        } else {
            _now = _try;
        };
    } forEach (_text splitString " ");
    if (_now isNotEqualTo "") then {_lines pushBack _now};
    {
        [_body, [_cx, _rowY, _cw, _lineH], _x, _colour, TEXT_BODY, false, "left", false, "", false] call EFUNC(tacpad,drawText);
        _rowY = _rowY + _lineH;
    } forEach _lines;
};
// Square cells, as many to a row as fit: [label, icon, swatch, value, tip, ...] each (FUNC(barCells)).
private _fnc_squares = {
    params ["_cells", "_picked", "_key", ["_size", _square]];
    if (_cells isEqualTo []) exitWith {};
    private _cols = (floor ((_cw + _gapX) / (_size + _gapX))) max 1 min (count _cells);
    private _cellH = _size * pixelH / pixelW + _gapY;
    private _rows = [_body, [_cx, _rowY, _cols * (_size + _gapX), _cellH], _cells, _picked, _key, _cols, false, _gap] call FUNC(barCells);
    _rowY = _rowY + _rows * _cellH;
};
// Word cells, each as wide as its word and some (a one-letter S, M, L sized to
// its measured letter showed an empty sliver, user 2026-12-24), as many to a
// row as fit.
private _fnc_flow = {
    params ["_cells", "_picked", "_key"];
    if (_cells isEqualTo []) exitWith {};
    private _x0 = _cx;
    private _y0 = _rowY;
    {
        private _cellW = ((((_x # 0) getTextWidth [FONT_LABEL_BOLD, _fontH]) * BAR_FLOW_SLACK + 2 * _padX) max (BAR_FLOW_MIN_EM * LIST_EM)) min _cw;
        if (_x0 > _cx && {_x0 + _cellW > _cx + _cw}) then {
            _x0 = _cx;
            _y0 = _y0 + _rowH + _gapY;
        };
        [_body, [_x0, _y0, _cellW + _gapX, _rowH + _gapY], [_x], _picked, _key, 1, false, _gap] call FUNC(barCells);
        _x0 = _x0 + _cellW + _gapX;
    } forEach _cells;
    _rowY = _y0 + _rowH + _gapY;
};
// Word cells in a fixed grid (DIRECTION's compass).
private _fnc_grid = {
    params ["_cells", "_picked", "_key", "_cols"];
    private _rows = [_body, [_cx, _rowY, _cw + _gapX, _rowH + _gapY], _cells, _picked, _key, _cols, false, _gap] call FUNC(barCells);
    _rowY = _rowY + _rows * (_rowH + _gapY);
};
// An air control's altitude band: floor and ceiling, in metres.
private _fnc_altitude = {
    params ["_control"];
    if ((([_control] call EFUNC(bft,measureType)) getOrDefault ["alt", 0]) <= 0) exitWith {};
    private _half = (_cw - _gapX) / 2;
    [_body, [_cx, _rowY, _half, _rowH], "altFloor", "FLOOR M", ALT_DIGITS] call FUNC(barEdit);
    [_body, [_cx + _half + _gapX, _rowY, _half, _rowH], "altCeil", "CEILING M", ALT_DIGITS] call FUNC(barEdit);
    _rowY = _rowY + _rowH + _gapY;
};

// ---- THE TOP ROW: the tools and the picked one's name; MARK / EDIT and the grid -------
private _toolsW = count TOOLS_DRAW * (_square + _gapX);
[_body, [_padX, _rowY, _toolsW, _rowH + _gapY], TOOLS_DRAW apply {["", (BAR_DRAW_ICONS) get _x, [], _x, _x]}, _tool, "tool", count TOOLS_DRAW, false, _gap] call FUNC(barCells);
private _restX = _padX + _toolsW + _padX;
private _restW = (_w - _padX - _restX) max 0;
[_body, [_restX, _rowY, _restW, _rowH], _tool, _ink, TEXT_BODY, true, "left", false, "", false] call EFUNC(tacpad,drawText);
private _edit = _state get "edit";
private _first = (_state get "points") param [0, _state getOrDefault ["cursor", []]];
private _where = [["MARK", "EDIT"] select (_edit isNotEqualTo ""), ""];
if (count _first >= 2) then {_where set [1, mapGridPosition [_first # 0, _first # 1, 0]]};
[_body, [_restX, _rowY, _restW, _rowH], trim format ["%1  %2", _where # 0, _where # 1], _ink, TEXT_BODY, true, "right", false, FONT_MONO, false] call EFUNC(tacpad,drawText);
_rowY = _rowY + _rowH + _gapY;
private _top = _rowY;

// The layer he was on was turned off since.
private _choices = [] call FUNC(layerChoices);
private _channelIds = (_choices select {_x # 3}) apply {_x # 0};
if !((_state get "channel") in _channelIds) then {
    _state set ["channel", [CHANNEL_MINE, CHANNEL_DEFAULT] select (CHANNEL_DEFAULT in _channelIds)];
};

// The tab, what is picked on it.
private _tabId = _state get "tab";
if ((_tabs findIf {(_x # 0) isEqualTo _tabId}) < 0) then {
    _tabId = TAB_FIRST;
    if ((_tabs findIf {(_x # 0) isEqualTo _tabId}) < 0) then {_tabId = (_tabs # 0) # 0};
    _state set ["tab", _tabId];
};
(_tabs param [_tabs findIf {(_x # 0) isEqualTo _tabId}, []]) params ["", "", "", ["_entries", []]];
private _graphic = _tabId in TABS_GRAPHIC;
private _pick = switch (true) do {
    case ((_state get "axis") isNotEqualTo ""): {PICK_AXIS + (_state get "axis")};
    case ((_state get "task") isNotEqualTo ""): {PICK_TASK + (_state get "task")};
    case ((_state get "unit") isNotEqualTo ""): {PICK_UNIT + (_state get "unit")};
    default {_state get "icon"};
};
private _tabCells = _tabs apply {[_x # 1, "", [], _x # 0, _x # 2]};

// The columns: the tabs as wide as their longest word, the icons
// BAR_LIST_ICON_COLS across, the settings the rest.
private _railW = 0;
{_railW = _railW max ((_x # 0) getTextWidth [FONT_LABEL_BOLD, _fontH])} forEach _tabCells;
_railW = _railW + 2 * _padX + _gapX;
private _picksW = BAR_LIST_ICON_COLS * (_square + _gapX);
private _leftW = _railW + _colGap + _picksW;
private _two = (_w - 2 * _padX) >= _leftW + _colGap + LIST_COLUMN_EM * LIST_EM;

// ---- THE PARTS --------------------------------------------------------------------
// The tabs: one a row beside the icons, or words in a row.
private _fnc_tabs = {
    if (_two) exitWith {
        private _rows = [_body, [_cx, _rowY, _cw, _rowH + _gapY], _tabCells, _tabId, "tab", 1, false, _gap] call FUNC(barCells);
        _rowY = _rowY + _rows * (_rowH + _gapY);
    };
    [_tabCells, _tabId, "tab"] call _fnc_flow;
};
// CONTROL: a drop-down of the control types the tool can carry, and the
// picked one's altitude band. On a marker it shows the control the icon
// carries by itself until another is picked (user, 2026-12-24: "where is the
// choice to make a control measure of the icon"); NONE takes it off.
private _fnc_control = {
    params [["_own", "", [""]]];
    ["CONTROL"] call _fnc_head;
    private _controls = [_tool] call FUNC(controls);
    private _picked = _state get "tag";
    if (_picked isEqualTo "") then {_picked = _own};
    private _combo = _display ctrlCreate ["RscCombo", -1, _body];
    _combo ctrlSetPosition [_cx, _rowY, _cw, _rowH];
    _combo ctrlSetFontHeight _fontH;
    _combo ctrlCommit 0;
    {
        _x params ["_value", "_label", "_meaning"];
        private _row = _combo lbAdd _label;
        _combo lbSetData [_row, _value];
        if (_meaning isNotEqualTo "") then {_combo lbSetTooltip [_row, _meaning]};
    } forEach _controls;
    // Selected before the handler is added, so this is not taken for a pick.
    _combo lbSetCurSel ((_controls findIf {(_x # 0) isEqualTo _picked}) max 0);
    _combo ctrlAddEventHandler ["LBSelChanged", {
        params ["_ctrl", "_index"];
        // A frame later: the pick redraws the card, this drop-down with it.
        [{
            if (_this isNotEqualTo (([] call FUNC(barState)) get "tag")) then {["tag", _this] call FUNC(barSet)};
        }, _ctrl lbData _index] call CBA_fnc_execNextFrame;
    }];
    _rowY = _rowY + _rowH + _gapY;
    [_picked] call _fnc_altitude;
};
// The picked icon's name, the control it carries, the tab's icons.
private _fnc_picks = {
    private _pickName = (_entries param [_entries findIf {(_x # 0) == _pick}, []]) param [2, ""];
    [_body, [_cx, _rowY, _cw, _lineH], [_pickName, BAR_LIST_PICK] select (_pickName isEqualTo ""), [_ink, _dim] select (_pickName isEqualTo ""), TEXT_BODY, _pickName isNotEqualTo "", "left", false, "", true] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _lineH;
    if (!_graphic) then {
        [[_state get "icon"] call EFUNC(bft,markerControl)] call _fnc_control;
    };
    private _side = _state get "side";
    [_entries apply {
        _x params ["_value", "_icon", "_name", "_own"];
        // A unit in its side's shape.
        if (_value find PICK_UNIT isEqualTo 0) then {
            _icon = getText (configFile >> "CfgMarkers" >> ([_value select [count PICK_UNIT], _side] call FUNC(unitIcon)) >> "icon");
        };
        ["", _icon, [], _value, _name, _own]
    }, _pick, "pick"] call _fnc_squares;
};
// A line or shape: CONTROL, its altitude band, how to draw it, WIDTH or FILL and STYLE.
private _fnc_shape = {
    [] call _fnc_control;
    // How to draw it, or the circle's radius once it is drawn.
    private _how = switch (true) do {
        case (_state get "done"): {
            (_state get "points") params [["_centre", []], ["_edge", []]];
            [format ["RADIUS %1 M", round (_centre distance2D _edge)], ""] select (_tool isNotEqualTo TOOL_CIRCLE || {_centre isEqualTo []} || {_edge isEqualTo []})
        };
        case (_tool isEqualTo TOOL_LINE): {"PRESS POINTS ON THE MAP - RIGHT PRESS ENDS"};
        case (_tool isEqualTo TOOL_SQUARE): {"PRESS ONE CORNER, THEN THE OTHER"};
        case (_tool isEqualTo TOOL_CIRCLE): {"PRESS THE CENTRE, THEN THE EDGE"};
        default {"HOLD AND DRAG - RELEASE ENDS"};
    };
    if (_how isNotEqualTo "") then {[_how, [_dim, _ink] select (_state get "done")] call _fnc_lines};
    private _dashed = _state get "dashed";
    private _styles = [
        ["SOLID", "", [], false, "Solid: present", false, "dashed", !_dashed],
        ["DASHED", "", [], true, "Dashed: planned", false, "dashed", _dashed]
    ];
    if (_tool in [TOOL_SQUARE, TOOL_CIRCLE]) then {
        ["FILL / STYLE"] call _fnc_head;
        [((FILLS) apply {[(str _x) + "%", "", [], _x, "Fill"]}) + _styles, _state get "fillPct", "fillPct"] call _fnc_flow;
    } else {
        ["WIDTH / STYLE"] call _fnc_head;
        [((SIZES) apply {[_x # 0, "", [], _x # 0, "Width"]}) + _styles, _state get "width", "width"] call _fnc_flow;
    };
};
// SIDE AND COLOUR: the sides labelled, then the colours as squares.
private _fnc_colour = {
    ["SIDE AND COLOUR"] call _fnc_head;
    private _picked = _state get "colour";
    [(_colours select [0, count STD_COLOURS]) apply {
        _x params ["_key", "_name", "_rgba"];
        [_name, "", _rgba, _key, _name]
    }, _picked, "colour"] call _fnc_flow;
    [(_colours select [count STD_COLOURS]) apply {
        _x params ["_key", "_name", "_rgba"];
        ["", "", _rgba, _key, _name]
    }, _picked, "colour", BAR_LIST_SWATCH_K * _square] call _fnc_squares;
};
// A mark's size: WIDTH on a task tab; else ICON SIZE with DESTROYED, UNIT SIZE, DIRECTION.
private _fnc_size = {
    if (_graphic) exitWith {
        ["WIDTH"] call _fnc_head;
        [(SIZES) apply {[_x # 0, "", [], _x # 0, "Width"]}, _state get "width", "width"] call _fnc_flow;
    };
    ["ICON SIZE"] call _fnc_head;
    private _destroyed = (_state get "condition") isEqualTo CONDITION_DESTROYED;
    [((SIZES) apply {[_x # 0, "", [], _x # 0, "Icon size"]}) + [
        ["DESTROYED", "", [], [CONDITION_DESTROYED, 0] select _destroyed, "Destroyed", false, "condition", _destroyed]
    ], _state get "size", "size"] call _fnc_flow;
    ["UNIT SIZE"] call _fnc_head;
    [UNIT_SIZES apply {[_x # 1, "", [], _x # 0, _x # 1]}, _state get "echelon", "echelon"] call _fnc_flow;
    ["DIRECTION"] call _fnc_head;
    private _moving = _state get "dirArrow";
    private _dir = _state get "dir";
    [MOVE_DIRECTIONS apply {
        _x params ["_label", "_deg"];
        if (_deg < 0) then {
            [_label, "", [], false, "Stationary", false, "dirArrow", !_moving]
        } else {
            [_label, "", [], _deg, "Moving " + _label, false, "dir", _moving && _dir isEqualTo _deg]
        }
    }, -1, "", MOVE_COLS] call _fnc_grid;
};
// No DRAW ON LAYER: it draws on the layer picked in the map's LAYER drop-down
// (FUNC(layerDrop); user, 2026-12-24: "what you pick in that top corner
// should be what you do").
// NAME OR NUMBER: typed over the one a control would be given; Enter places.
private _fnc_text = {
    [_body, [_cx, _rowY, _cw, _rowH], "text", BAR_TEXT_HINT, TEXT_MAX, true] call FUNC(barEdit);
    _rowY = _rowY + _rowH + _gapY;
};
// PLACE CANCEL UNDO REDO: one row, or two when the words do not fit.
private _fnc_actions = {
    private _actions = [["PLACE", "place", true], ["CANCEL", "cancel", true], ["UNDO", "undo", GVAR(undo) isNotEqualTo [] && {!GVAR(undoWait)}], ["REDO", "redo", GVAR(redo) isNotEqualTo [] && {!GVAR(undoWait)}]];
    private _wordW = 0;
    {_wordW = _wordW max ((_x # 0) getTextWidth [FONT_LABEL_BOLD, _fontH])} forEach _actions;
    private _cols = [count _actions, 2] select ((_cw + _gapX) / count _actions - _gapX < _wordW + 2 * _padX);
    private _cellW = (_cw + _gapX) / _cols;
    {
        _x params ["_label", "_act", "_live"];
        private _rect = [_cx + (_forEachIndex mod _cols) * _cellW, _rowY + floor (_forEachIndex / _cols) * (_rowH + _gapY), _cellW - _gapX, _rowH];
        private _primary = _act isEqualTo "place";
        if (_primary) then {
            [_body, _rect, _accent] call EFUNC(tacpad,drawFill);
        } else {
            [_body, _rect, [_dim, _ink] select _live, RULE_THIN] call EFUNC(tacpad,drawFrame);
        };
        [_body, _rect, _label, [[_dim, _ink] select _live, _solid] select _primary, TEXT_BODY, true, "center", false, "", false] call EFUNC(tacpad,drawText);
        if (_live) then {
            private _hit = [_body, _rect, {
                params ["_ctrl"];
                [{
                    params ["_act"];
                    switch (_act) do {
                        case "place": {[] call FUNC(barPlace)};
                        case "cancel": {[] call FUNC(barCancel)};
                        default {[_act isEqualTo "redo"] call FUNC(undo)};
                    };
                }, [_ctrl getVariable [QGVAR(act), ""]]] call CBA_fnc_execNextFrame;
            }] call EFUNC(tacpad,drawHit);
            _hit setVariable [QGVAR(act), _act];
        };
    } forEach _actions;
    _rowY = _rowY + ceil (count _actions / _cols) * (_rowH + _gapY);
};

// ---- THE LAYOUT -----------------------------------------------------------------------
private _bottom = 0;
if (_two) then {
    private _x0 = _padX;
    if (_marker) then {
        _cx = _x0;
        _cw = _leftW;
        _rowY = _top;
        [_tabCells, _tabId, "tab", BAR_LIST_TAB_COLS] call _fnc_grid;
        [] call _fnc_picks;
    } else {
        _cx = _x0;
        _cw = _leftW;
        _rowY = _top;
        [] call _fnc_shape;
    };
    _cx = _x0;
    _cw = _leftW;
    [] call _fnc_text;
    [] call _fnc_actions;
    _bottom = _rowY;
    _cx = _x0 + _leftW + _colGap;
    _cw = _w - _padX - _cx;
    _rowY = _top;
    [] call _fnc_colour;
    if (_marker) then {[] call _fnc_size};
    _bottom = _bottom max _rowY;
} else {
    if (_marker) then {
        [] call _fnc_tabs;
        [] call _fnc_picks;
        [] call _fnc_colour;
        [] call _fnc_size;
    } else {
        [] call _fnc_shape;
        [] call _fnc_colour;
    };
    [] call _fnc_text;
    [] call _fnc_actions;
    _bottom = _rowY;
};
_bottom + _gapY
