#include "script_component.hpp"
/*
 * Author: YonV
 * THE BFT BAR (TAC-BFT docs/TODO_BFT_DRAW_BAR.md, DESIGN_BFT_UI.md section
 * 14): drawn by tacbft_devices_fnc_mfFlyout into the tablet's DRAW flyout. Laid out as the
 * mockups draw it (docs/images/bft_draw_bar.svg, bft_bar_marker.svg,
 * bft_bar_line.svg, bft_bar_square.svg, bft_bar_axis.svg) - every height a
 * share of the bar's width, as the mockup has it (BAR_K_*). Top to bottom:
 *
 *     header      MARK (EDIT when an item is loaded) and the grid
 *     DRAW        icon cells: LINE SQUARE CIRCLE FREE MARKER
 *     MARKER      the tabs, what the mark is for, three across; the picked
 *                 icon's name and the tab's icons, all on one page - a marker
 *                 named after a control carries it by itself, with its altitude
 *                 band when it has one; on an icon tab SIDE AND COLOUR (a side
 *                 gives a unit its shape), ICON SIZE with DESTROYED, UNIT SIZE,
 *                 DIRECTION; on the task tabs the colour and WIDTH
 *     LINE, FREE  CONTROL (the shape's own), COLOUR, WIDTH / STYLE: S M L SOLID
 *                 DASHED
 *     SQUARE,     CONTROL (the shape's own), COLOUR, FILL / STYLE: 0% 25% 50%
 *     CIRCLE      SOLID DASHED; CIRCLE adds its radius
 *     LAYER       over the colour: what layer it goes on (a channel, or MY MAP),
 *                 a drop-down with the LAYERS pane's names (FUNC(layerPick);
 *                 user, 2026-12-20: "needs to match layers"); one he may not
 *                 draw on or has off is dim
 *     then        NAME OR NUMBER, PLACE and CANCEL
 *
 * The map tools are their own pane (FUNC(toolsPanel)).
 *
 * ON A LIST HOST (HOST_LIST: the ATAK's pane, a handheld's enlarged view;
 * user, 2026-12-24: "the draw app should actually open the draw app") the card
 * is FUNC(barList)'s, every part of this one laid out for the 16:7 screen; it returns the whole
 * height it takes, for the host's scroll.
 *
 * Arguments:
 * 0: Body to draw into <CONTROL>
 * 1: Width <NUMBER>
 * 2: Height <NUMBER>
 * 3: [stretch, icon columns] for the second pass, and two columns: the
 *    tablet's flyout drawn twice as wide when one column is taller than the
 *    map <ARRAY> (optional, default [])
 *
 * Return Value:
 * Height used <NUMBER>
 *
 * Example:
 * [_body, _w, _h] call tacbft_draw_fnc_bar
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]], ["_fit", [], [[]]]];

if (isNull _body || _w <= 0) exitWith {0};
private _display = ctrlParent _body;
_display setVariable [QGVAR(barUp), true];
// A list host's own layout (the ATAK's narrow pane).
if (HOST_LIST) exitWith {_this call FUNC(barList)};
private _state = [] call FUNC(barState);
(([] call FUNC(catalog))) params ["_tabs", "_colours"];
// THE SECOND PASS fits the card to the map's height (user, 2026-12-24: rows
// "too narrow", "use the space" under UNDO / REDO; then "the icons are too
// small to see, and it scrolls off the screen"). Room left: rows, labels and
// gaps taller by _stretch, the icon grid at the first pass's columns. Too
// tall: _stretch under 1 takes the gaps and the shares down, never a row or
// a label under its words, and the icons are fitted again.
_fit params [["_stretch", 1, [0]], ["_fitCols", 0, [0]], ["_two", false, [false]]];
private _firstPass = _stretch isEqualTo 1 && _fitCols isEqualTo 0;
// TWO COLUMNS, MARKER only (user, 2026-12-24: "I want it to fit all on one
// goddamn screen"; "don't make the icon smaller"): left the tabs and the
// icons at their size, right the colours, the sizes, the text and the buttons.
_two = _two && {(_state get "tool") isEqualTo TOOL_MARKER};
private _colWidth = [_w, _w / 2] select _two;
private _leftY = 0;
private _ownBefore = allControls _display select {ctrlParentControlsGroup _x isEqualTo _body};
private _iconsUsed = 0;
private _usedCols = 0;

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent"];
private _solid = [_ground # 0, _ground # 1, _ground # 2, 1];
private _muted = ["muted"] call EFUNC(tacpad,theme);

// The mockup's unit: its heights are shares of the bar's width, held to what the
// map's height takes, so a wider bar gives the words room and not taller rows.
private _u = (_colWidth * pixelH / pixelW) min (_h / BAR_K_HEIGHT);
private _mx = BAR_K_MARGIN * _colWidth;
private _colW = _colWidth - 2 * _mx;
private _gx = BAR_K_GAP * _colWidth;
private _gy = BAR_K_GAP * _u * _stretch;
// A height: its share of the unit, never under its words (_floor); stretched
// above that, or squeezed down to it.
private _fnc_h = {
    params ["_base", ["_floor", 0]];
    if (_stretch >= 1) then {(_base max _floor) * _stretch} else {(_base * _stretch) max _floor}
};
// Cells leave their gap on the right, so the row is one gap wider.
private _span = _colW + _gx;
private _gap = [_gx, _gy];
// NEVER SHORTER THAN THEIR WORDS: on the vehicle and flight tablets' short
// maps the shares of the height packed the rows under their text and the
// labels onto their buttons (user, 2026-12-24: "The text is kind of squished
// up. You need to stretch it out"); the card scrolls instead (FUNC(mfFlyout)).
private _textLineH = [TEXT_LABEL] call EFUNC(tacpad,textH);
private _labelH = [BAR_K_LABEL * _u, _textLineH * BAR_LABEL_MIN_K] call _fnc_h;
private _rowH = [BAR_K_ROW * _u, _textLineH * BAR_ROW_MIN_K] call _fnc_h;
private _iconCellH = [BAR_K_ICON_CELL * _u, _textLineH * BAR_ICON_MIN_K] call _fnc_h;
private _section = BAR_K_SECTION * _u * _stretch;
private _tool = _state get "tool";
private _marker = _tool isEqualTo TOOL_MARKER;
// Every word is the one text size (tacbft_tacpad_fnc_fontH).
private _labelSize = TEXT_LABEL;
private _rowSize = TEXT_LABEL;
private _bodySize = TEXT_BODY;

private _fnc_label = {
    params ["_text"];
    [_body, [_mx, _y, _colW, _labelH], _text, _muted, _labelSize, true, "left", false, "", true] call EFUNC(tacpad,drawText);
    _y = _y + _labelH;
};

// ---- the header ------------------------------------------------------------------
private _edit = _state get "edit";
private _headerH = [BAR_K_HEADER * _u, _textLineH * BAR_ROW_MIN_K] call _fnc_h;
[_body, [0, 0, _w, _headerH], _ink] call EFUNC(tacpad,drawFill);
[_body, [_mx, 0, _colW, _headerH], ["MARK", "EDIT"] select (_edit isNotEqualTo ""), _solid, _bodySize, true] call EFUNC(tacpad,drawText);
private _first = (_state get "points") param [0, _state getOrDefault ["cursor", []]];
if (count _first >= 2) then {
    [_body, [_mx, 0, _colW, _headerH], mapGridPosition [_first # 0, _first # 1, 0], _solid, _bodySize, false, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
};
private _y = _headerH + _section;

// ---- LINE, SQUARE, CIRCLE, FREE, MARKER: no DRAW over them (user, 2026-12-24:
// "don't need the word draw across the top ... kind of self-explanatory") ----
[_body, [_mx, _y, _span, _iconCellH], TOOLS_DRAW apply {[_x, (BAR_DRAW_ICONS) get _x, [], _x, _x]}, _tool, "tool", BAR_DRAW_COLS, true, _gap] call FUNC(barCells);
_y = _y + _iconCellH + _section;

private _swatchH = BAR_K_SWATCH * _u * _stretch;
private _sideH = [BAR_K_SIDE * _u, _textLineH * BAR_ROW_MIN_K] call _fnc_h;
private _fieldH = [BAR_K_FIELD * _u, _textLineH * BAR_ROW_MIN_K] call _fnc_h;
// No DRAW ON LAYER: it draws on the layer picked in the map's LAYER drop-down
// (FUNC(layerDrop); user, 2026-12-24: "what you pick in that top corner
// should be what you do").
private _choices = [] call FUNC(layerChoices);
// The layer he was on was turned off since.
private _channelIds = (_choices select {_x # 3}) apply {_x # 0};
if !((_state get "channel") in _channelIds) then {
    _state set ["channel", [CHANNEL_MINE, CHANNEL_DEFAULT] select (CHANNEL_DEFAULT in _channelIds)];
};
private _sides = _colours select [0, count STD_COLOURS];
private _swatches = _colours select [count STD_COLOURS];
private _swatchCols = count BAR_SWATCHES max 1;
private _swatchRows = ceil ((count _swatches) / _swatchCols);
private _sideCols = count _sides max 1;

// The colour block: the side colours labelled, then one row of swatches.
private _fnc_colours = {
    ["SIDE AND COLOUR"] call _fnc_label;
    private _picked = _state get "colour";
    [_body, [_mx, _y, _span, _sideH], _sides apply {
        _x params ["_key", "_name", "_rgba"];
        [_name, "", _rgba, _key, _name]
    }, _picked, "colour", _sideCols, false, _gap] call FUNC(barCells);
    _y = _y + ceil (count _sides / _sideCols) * _sideH;
    [_body, [_mx, _y, _span, _swatchH], _swatches apply {
        _x params ["_key", "_name", "_rgba"];
        ["", "", _rgba, _key, _name]
    }, _picked, "colour", _swatchCols, false, _gap] call FUNC(barCells);
    _y = _y + _swatchRows * _swatchH + _section;
};
// An air control's altitude band: floor and ceiling, in metres.
private _fnc_altitude = {
    params ["_control"];
    if ((([_control] call EFUNC(bft,measureType)) getOrDefault ["alt", 0]) <= 0) exitWith {};
    private _half = _span / 2;
    [_body, [_mx, _y, _half - _gx, _fieldH], "altFloor", "FLOOR M", ALT_DIGITS] call FUNC(barEdit);
    [_body, [_mx + _half, _y, _half - _gx, _fieldH], "altCeil", "CEILING M", ALT_DIGITS] call FUNC(barEdit);
    _y = _y + _fieldH + _gy;
};
// THE CONTROL (DESIGN_OS.md 7.2, O21-O23): a drop-down of the control types
// the line or shape can carry (FUNC(controls)), its meaning the hover; an air
// control adds its altitude band. A control makes the item a C2 measure
// (FUNC(srvC2)). On MARKER too (user, 2026-12-24: "where is the choice to
// make a control measure of the icon"): it shows the control the icon carries
// by itself (tacbft_bft_fnc_markerControl) until another is picked; NONE
// takes it off.
private _fnc_control = {
    params [["_own", "", [""]]];
    ["CONTROL"] call _fnc_label;
    private _controls = [_tool] call FUNC(controls);
    private _picked = _state get "tag";
    if (_picked isEqualTo "") then {_picked = _own};
    private _combo = _display ctrlCreate ["RscCombo", -1, _body];
    _combo ctrlSetPosition [_mx, _y, _colW, _rowH - _gy];
    _combo ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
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
        // A frame later: the pick redraws the bar, this drop-down with it.
        [{
            if (_this isNotEqualTo (([] call FUNC(barState)) get "tag")) then {["tag", _this] call FUNC(barSet)};
        }, _ctrl lbData _index] call CBA_fnc_execNextFrame;
    }];
    _y = _y + _rowH;
    [_picked] call _fnc_altitude;
};
// One row of picks.
private _fnc_row = {
    params ["_cells", "_picked", "_key"];
    private _rows = [_body, [_mx, _y, _span, _rowH], _cells, _picked, _key, count _cells, false, _gap] call FUNC(barCells);
    _y = _y + _rows * _rowH + _gy;
};

// What the foot takes - TEXT, PLACE / CANCEL - so the icon grid gets the rest.
private _footH = 2 * (_rowH + _gy);

if (_marker) then {
    private _topY = _y;
    // ---- the tabs, what the mark is for ----------------------------------------------
    private _tabId = _state get "tab";
    if ((_tabs findIf {(_x # 0) isEqualTo _tabId}) < 0) then {
        _tabId = TAB_FIRST;
        if ((_tabs findIf {(_x # 0) isEqualTo _tabId}) < 0) then {_tabId = (_tabs # 0) # 0};
        _state set ["tab", _tabId];
    };
    private _tabRows = [_body, [_mx, _y, _span, _rowH], _tabs apply {[_x # 1, "", [], _x # 0, _x # 2]}, _tabId, "tab", BAR_TAB_COLS, false, _gap] call FUNC(barCells);
    _y = _y + _tabRows * _rowH + _section;

    (_tabs param [_tabs findIf {(_x # 0) isEqualTo _tabId}, []]) params ["", "", "", ["_entries", []]];
    private _graphic = _tabId in TABS_GRAPHIC;
    // What is picked, as the tabs' entries name it.
    private _pick = switch (true) do {
        case ((_state get "axis") isNotEqualTo ""): {PICK_AXIS + (_state get "axis")};
        case ((_state get "task") isNotEqualTo ""): {PICK_TASK + (_state get "task")};
        case ((_state get "unit") isNotEqualTo ""): {PICK_UNIT + (_state get "unit")};
        default {_state get "icon"};
    };
    // Its name over the icons, when it is on this tab.
    private _pickName = (_entries param [_entries findIf {(_x # 0) == _pick}, []]) param [2, ""];
    [[_pickName, "PICK AN ICON"] select (_pickName isEqualTo "")] call _fnc_label;
    // The control the icon carries, and its altitude band.
    if (!_graphic) then {
        [[_state get "icon"] call EFUNC(bft,markerControl)] call _fnc_control;
    };

    // Below the grid: the layer, colours, then ICON SIZE with DESTROYED, UNIT SIZE
    // and DIRECTION (an icon tab) or the width (the task tabs).
    private _below = _labelH + _sideH + _swatchRows * _swatchH + 2 * _section + _labelH + _rowH + _gy + _footH;
    if (!_graphic) then {_below = _below + 3 * _labelH + _rowH + (ceil (count UNIT_SIZES / MOVE_COLS) + ceil (count MOVE_DIRECTIONS / MOVE_COLS)) * (_rowH + _gy)};

    // ---- the icons, all on one page: as few across as fit the height left --------
    if (_two) then {_below = 0};
    private _room = _h - _y - _section - _below;
    private _cols = BAR_ICON_COLS_MIN;
    // Never so many across that an icon is under BAR_ICON_MIN_K text lines.
    private _iconMin = _textLineH * BAR_ICON_MIN_K;
    while {_cols < BAR_ICON_COLS_MAX && {BAR_ICON_CELL_K * _u / (_cols + 1) >= _iconMin} && {ceil (count _entries / _cols) * BAR_ICON_CELL_K * _u / _cols > _room}} do {_cols = _cols + 1};
    if (_fitCols > 0) then {_cols = _fitCols};
    private _iconH = BAR_ICON_CELL_K * _u / _cols;
    _usedCols = _cols;
    _iconsUsed = ceil (count _entries / _cols) * _iconH;
    private _side = _state get "side";
    [_body, [_mx, _y, _span, _iconH], _entries apply {
        _x params ["_value", "_icon", "_name", "_own"];
        // A unit in its side's shape.
        if (_value find PICK_UNIT isEqualTo 0) then {
            _icon = getText (configFile >> "CfgMarkers" >> ([_value select [count PICK_UNIT], _side] call FUNC(unitIcon)) >> "icon");
        };
        ["", _icon, [], _value, _name, _own]
    }, _pick, "pick", _cols, false, _gap] call FUNC(barCells);
    _y = _y + ceil (count _entries / _cols) * _iconH + _section;
    if (_two) then {
        _leftY = _y;
        _mx = _mx + _colWidth;
        _y = _topY;
    };

    [] call _fnc_colours;

    if (_graphic) then {
        // ---- WIDTH: S M L ----------------------------------------------------------------
        ["WIDTH"] call _fnc_label;
        [(SIZES) apply {[_x # 0, "", [], _x # 0, "Width"]}, _state get "width", "width"] call _fnc_row;
        _y = _y + _section - _gy;
    } else {
        // ---- S M L: the icon's size on the map; DESTROYED ------------------------------
        ["ICON SIZE"] call _fnc_label;
        private _destroyed = (_state get "condition") isEqualTo CONDITION_DESTROYED;
        [((SIZES) apply {[_x # 0, "", [], _x # 0, "Icon size"]}) + [
            ["DESTROYED", "", [], [CONDITION_DESTROYED, 0] select _destroyed, "Destroyed", false, "condition", _destroyed]
        ], _state get "size", "size"] call _fnc_row;
        // ---- UNIT SIZE (cTab's: singular to platoon) --------------------------------------
        ["UNIT SIZE"] call _fnc_label;
        private _sizeRows = [_body, [_mx, _y, _span, _rowH], UNIT_SIZES apply {[_x # 1, "", [], _x # 0, _x # 1]}, _state get "echelon", "echelon", MOVE_COLS, false, _gap] call FUNC(barCells);
        _y = _y + _sizeRows * _rowH + _gy;
        // ---- DIRECTION: where the unit is moving, or stationary ---------------------------
        ["DIRECTION"] call _fnc_label;
        private _moving = _state get "dirArrow";
        private _dir = _state get "dir";
        private _rows = [_body, [_mx, _y, _span, _rowH], MOVE_DIRECTIONS apply {
            _x params ["_label", "_deg"];
            if (_deg < 0) then {
                [_label, "", [], false, "Stationary", false, "dirArrow", !_moving]
            } else {
                [_label, "", [], _deg, "Moving " + _label, false, "dir", _moving && _dir isEqualTo _deg]
            }
        }, -1, "", MOVE_COLS, false, _gap] call FUNC(barCells);
        _y = _y + _rows * _rowH + _section;
    };
} else {
    // ---- CONTROL, from the start (user, 2026-12-13) ----------------------------------
    [] call _fnc_control;
    if (_state get "done") then {
        if (_tool isEqualTo TOOL_CIRCLE) then {
            (_state get "points") params [["_centre", []], ["_edge", []]];
            if (_centre isNotEqualTo [] && {_edge isNotEqualTo []}) then {
                [_body, [_mx, _y, _colW, _fieldH], format ["RADIUS %1 M", round (_centre distance2D _edge)], _ink, _rowSize, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
                _y = _y + _fieldH + _gy;
            };
        };
        _y = _y + _section - _gy;
    } else {
        private _how = switch (_tool) do {
            case TOOL_LINE: {"PRESS POINTS ON THE MAP - RIGHT PRESS ENDS"};
            case TOOL_SQUARE: {"PRESS ONE CORNER, THEN THE OTHER"};
            case TOOL_CIRCLE: {"PRESS THE CENTRE, THEN THE EDGE"};
            default {"HOLD AND DRAG - RELEASE ENDS"};
        };
        [_body, [_mx, _y, _colW, _rowH], _how, _muted, _rowSize, false, "left", false, "", true] call EFUNC(tacpad,drawText);
        _y = _y + _rowH + _section;
    };

    [] call _fnc_colours;

    private _dashed = _state get "dashed";
    private _styles = [
        ["SOLID", "", [], false, "Solid: present", false, "dashed", !_dashed],
        ["DASHED", "", [], true, "Dashed: planned", false, "dashed", _dashed]
    ];
    if (_tool in [TOOL_SQUARE, TOOL_CIRCLE]) then {
        ["FILL / STYLE"] call _fnc_label;
        [((FILLS) apply {[(str _x) + "%", "", [], _x, "Fill"]}) + _styles, _state get "fillPct", "fillPct"] call _fnc_row;
    } else {
        ["WIDTH / STYLE"] call _fnc_label;
        [((SIZES) apply {[_x # 0, "", [], _x # 0, "Width"]}) + _styles, _state get "width", "width"] call _fnc_row;
    };
    _y = _y + _section - _gy;
};

// ---- NAME OR NUMBER: typed over the one a control would be given ---------------------------------
[_body, [_mx, _y, _colW, _rowH], "text", BAR_TEXT_HINT, TEXT_MAX, true] call FUNC(barEdit);
_y = _y + _rowH + _gy;

// ---- PLACE, CANCEL ------------------------------------------------------------------------------
private _bw = _span / 2;
{
    _x params ["_label", "_act"];
    private _rect = [_mx + _forEachIndex * _bw, _y, _bw - _gx, _rowH];
    private _primary = _act isEqualTo "place";
    if (_primary) then {
        [_body, _rect, _accent] call EFUNC(tacpad,drawFill);
    } else {
        [_body, _rect, _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
    };
    [_body, _rect, _label, [_ink, _solid] select _primary, _bodySize, true, "center"] call EFUNC(tacpad,drawText);
    private _hit = [_body, _rect, {
        params ["_ctrl"];
        [{
            params ["_act"];
            if (_act isEqualTo "place") then {[] call FUNC(barPlace)} else {[] call FUNC(barCancel)};
        }, [_ctrl getVariable [QGVAR(act), ""]]] call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(act), _act];
} forEach [["PLACE", "place"], ["CANCEL", "cancel"]];
_y = _y + _rowH + _gy;

// ---- UNDO, REDO: a whole shape at a time (FUNC(undo); user, 2026-12-24) -------------------------
{
    _x params ["_label", "_redo", "_done"];
    private _rect = [_mx + _forEachIndex * _bw, _y, _bw - _gx, _rowH];
    private _live = _done isNotEqualTo [] && {!GVAR(undoWait)};
    [_body, _rect, [_muted, _ink] select _live, RULE_THICK] call EFUNC(tacpad,drawFrame);
    [_body, _rect, _label, [_muted, _ink] select _live, _bodySize, true, "center"] call EFUNC(tacpad,drawText);
    if (_live) then {
        private _hit = [_body, _rect, {
            params ["_ctrl"];
            [{[_this] call FUNC(undo)}, _ctrl getVariable [QGVAR(redo), false]] call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(redo), _redo];
    };
} forEach [["UNDO", false, GVAR(undo)], ["REDO", true, GVAR(redo)]];
_y = (_y + _rowH) max _leftY;

// Room left under UNDO / REDO: drawn again stretched to fill it. Taller than
// the map: drawn again squeezed, the icons fitted again.
if (_firstPass) then {
    private _k = ((_h - _iconsUsed) / ((_y - _iconsUsed) max _textLineH)) min BAR_STRETCH_MAX max BAR_SQUEEZE_MAX;
    private _again = switch (true) do {
        case (_k > BAR_STRETCH_MIN): {[_k, _usedCols, _two]};
        case (_y > _h): {[_k, 0, _two]};
        default {[]};
    };
    if (_again isNotEqualTo []) then {
        {
            if (ctrlParentControlsGroup _x isEqualTo _body && {!(_x in _ownBefore)}) then {ctrlDelete _x};
        } forEach allControls _display;
        _y = [_body, _w, _h, _again] call FUNC(bar);
    };
};

_y
