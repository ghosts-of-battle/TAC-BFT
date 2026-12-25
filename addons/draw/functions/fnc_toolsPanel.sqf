#include "script_component.hpp"
/*
 * Author: YonV
 * The MAP TOOLS pane (user, 2026-12-13: "move tools to its own app"):
 * tacbft_maptools' tools, two across, the running one filled; what to press on
 * the map; GO TO GRID's box; CLEAR, which takes the tools' drawings off. A
 * press on the running tool stops it (FUNC(barTool)).
 *
 * On a list host (HOST_LIST: the ATAK phones, the BMS handheld's big screen)
 * the same, laid out for the 16:7 screen in two columns (user, 2026-12-24:
 * "Map tools, totally useless"): left the tools, a row each with its icon,
 * the running one outlined thick; right what to press now, GO TO GRID's box
 * and its button, CLEAR TOOL DRAWINGS. With less room they stand one under
 * the other.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Height <NUMBER>
 *
 * Return Value:
 * Height used <NUMBER>
 *
 * Example:
 * [_body, _w, _h] call tacbft_draw_fnc_toolsPanel
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
private _display = ctrlParent _body;
private _running = missionNamespace getVariable [QEGVAR(maptools,tool), ""];
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _rowH = PANE_ROW(_w);
private _gapX = PANE_GAP_X(_w);
private _gapY = PANE_GAP_Y(_w);
private _cols = PANE_COLS;
private _inW = _w - 2 * _gapX;
private _cellW = (_w - _gapX * (_cols + 1)) / _cols;
private _rowY = _gapY;

private _fnc_press = {
    params ["_ctrl"];
    [_ctrl getVariable [QGVAR(quick), ""]] call FUNC(barTool);
    [] call FUNC(barRedraw);
};
private _tools = MAP_TOOLS;
private _how = (_tools param [_tools findIf {(_x # 1) isEqualTo _running}, ["", "", "", MAP_TOOLS_HINT]]) # 3;
private _typed = uiNamespace getVariable [QGVAR(gridTyped), ""];

// GO TO GRID's box (6, 8 or 10 figures); the typed grid is kept for a redraw.
private _fnc_gridBox = {
    params ["_rect"];
    _rect params ["_bx", "_by", "_bw", "_bh"];
    [_body, _rect, _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
    private _boxRect = [_bx + _gapX, _by, _bw - 2 * _gapX, _bh];
    private _hint = [_body, _boxRect, BAR_GRID_HINT, _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
    _hint ctrlShow (_typed isEqualTo "");
    private _box = _display ctrlCreate [QEGVAR(tacpad,input), -1, _body];
    _box ctrlSetPosition _boxRect;
    _box ctrlSetBackgroundColor [0, 0, 0, 0];
    _box ctrlSetTextColor _ink;
    _box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
    _box ctrlSetText _typed;
    _box ctrlSetTooltip "6, 8 or 10 figures";
    _box ctrlCommit 0;
    _box setVariable [QGVAR(hint), _hint];
    _box ctrlAddEventHandler ["KeyUp", {
        params ["_ctrl"];
        uiNamespace setVariable [QGVAR(gridTyped), ctrlText _ctrl];
        (_ctrl getVariable [QGVAR(hint), controlNull]) ctrlShow ((ctrlText _ctrl) isEqualTo "");
        false
    }];
};

// ---- A LIST HOST: two columns ----------------------------------------------------------
if (HOST_LIST) exitWith {
    private _fontH = [] call EFUNC(tacpad,fontH);
    private _padX = LIST_PAD_X;
    private _lineH = LIST_HEAD_K * ([TEXT_BODY] call EFUNC(tacpad,textH));
    private _colGap = LIST_COLUMN_GAP * _padX;
    private _iconW = QUICK_ICON_K * _rowH * pixelW / pixelH;
    private _toolW = 0;
    {_toolW = _toolW max ((_x # 0) getTextWidth [FONT_LABEL_BOLD, _fontH])} forEach (_tools + [[TOOLS_LIST_CLEAR]]);
    _toolW = _toolW + _iconW + 3 * _padX;
    private _two = (_w - 2 * _padX) >= _toolW + _colGap + LIST_COLUMN_EM * LIST_EM;
    private _cx = _padX;
    private _cw = [_w - 2 * _padX, _toolW] select _two;
    _rowY = 0;
    {
        _x params ["_label", "_id", "_icon"];
        [_body, [_cx, _rowY, _cw, _rowH], _label, _id isEqualTo _running, _fnc_press, _id, _icon] call FUNC(panelButton);
        _rowY = _rowY + _rowH + _gapY;
    } forEach _tools;
    private _bottom = _rowY;
    if (_two) then {
        _cx = _padX + _toolW + _colGap;
        _cw = _w - _padX - _cx;
        _rowY = 0;
    };
    // What to press now, wrapped at the column's width, never set smaller.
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
    } forEach (_how splitString " ");
    if (_now isNotEqualTo "") then {_lines pushBack _now};
    {
        [_body, [_cx, _rowY, _cw, _lineH], _x, [_ink, _dim] select (_running isEqualTo ""), TEXT_BODY, _running isNotEqualTo "", "left", false, "", false] call EFUNC(tacpad,drawText);
        _rowY = _rowY + _lineH;
    } forEach _lines;
    _rowY = _rowY + _gapY;
    [[_cx, _rowY, _cw, _rowH]] call _fnc_gridBox;
    _rowY = _rowY + _rowH + _gapY;
    [_body, [_cx, _rowY, _cw, _rowH], TOOLS_LIST_GOTO, false, _fnc_press, BAR_TOOL_GOTO, BAR_ICON(goto)] call FUNC(panelButton);
    _rowY = _rowY + _rowH + _gapY;
    [_body, [_cx, _rowY, _cw, _rowH], TOOLS_LIST_CLEAR, false, _fnc_press, BAR_TOOL_CLEAR] call FUNC(panelButton);
    _rowY = _rowY + _rowH + _gapY;
    _bottom max _rowY
};

// ---- THE TABLET ------------------------------------------------------------------------
// What to press now.
[_body, [_gapX, _rowY, _inW, _rowH], _how, [_ink, _dim] select (_running isEqualTo ""), TEXT_LABEL] call EFUNC(tacpad,drawText);
_rowY = _rowY + _rowH;

{
    _x params ["_label", "_id", "_icon"];
    private _rect = [
        _gapX + (_forEachIndex mod _cols) * (_cellW + _gapX),
        _rowY + floor (_forEachIndex / _cols) * (_rowH + _gapY),
        _cellW,
        _rowH
    ];
    [_body, _rect, _label, _id isEqualTo _running, _fnc_press, _id, _icon] call FUNC(panelButton);
} forEach _tools;
_rowY = _rowY + ceil (count _tools / _cols) * (_rowH + _gapY) + _gapY;

// GO TO GRID: the box, and its button beside it.
[[_gapX, _rowY, _cellW, _rowH]] call _fnc_gridBox;
[_body, [2 * _gapX + _cellW, _rowY, _cellW, _rowH], TOOLS_LIST_GOTO, false, _fnc_press, BAR_TOOL_GOTO, BAR_ICON(goto)] call FUNC(panelButton);
_rowY = _rowY + _rowH + _gapY;

[_body, [_gapX, _rowY, _inW, _rowH], TOOLS_LIST_CLEAR, false, _fnc_press, BAR_TOOL_CLEAR] call FUNC(panelButton);

_rowY + _rowH + _gapY
