#include "script_component.hpp"
/*
 * Author: YonV
 * DROP MARK on a list host (HOST_LIST: the ATAK phones' MARKS, the BMS
 * handheld's big screen), FUNC(quickPanel) hands over to it there. Every part
 * of the tablet's DROP MARK, on the same state and the same code, laid out
 * for the 16:7 screen - wide and short - in two columns, meant to need no
 * scroll at the default text size (not checked in game), the map left of it
 * (user, 2026-12-24: "it needs to be
 * similar to the drop marker app", "redesign the window to fit ... not just
 * cram them in"); and the label box asked for on the ATAK ("on the bottom,
 * there should be a window to type in"). One text size.
 *
 *     top line    what to do next: PICK A MARK, THEN PRESS THE MAP; the
 *                 armed mark; or, from DROP HERE, the point's grid
 *     left        the player's eight marks (settings mark1 to mark8), a row
 *                 each as on the tablet: the icon in its colour, the side
 *                 over the name; the armed one outlined thick; then CHANGE
 *                 THESE IN SETTINGS > MARKS
 *     right       LABEL, its box (Enter drops on DROP HERE's point, else arms
 *                 the mark picked last); ON LAYER, the layer drop-down
 *                 (FUNC(layerPick)); FROM ME - EMPTY IS AT MY FEET: the
 *                 DIRECTION and DISTANCE boxes side by side, the compass
 *                 points and the distances (a press puts its value in the box,
 *                 again clears it), DROP <SIDE> <MARK> from me; with DROP
 *                 HERE's point, DROP HERE
 *
 * From the MARKS app a pick arms the mark, again disarms it: the next press on
 * the map drops it there with the label (FUNC(quickClick)). From DROP HERE
 * (uiNamespace QGVAR(quickAt): the radial's point, FUNC(radialItems)) a pick
 * picks the mark; DROP HERE or Enter in the label box drops it on that point
 * with the label (FUNC(quickHere)) and the panel closes. With less room than
 * both columns need, they stand one under the other and the pane scrolls.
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
 * [_body, _w, _h] call tacbft_draw_fnc_quickList
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
([] call FUNC(quickState)) params ["_last", "_channel"];
private _armed = uiNamespace getVariable [QGVAR(quickArmed), 0];
private _at = uiNamespace getVariable [QGVAR(quickAt), []];
if !(_at isEqualType [] && {count _at >= 2}) then {_at = []};
private _here = _at isNotEqualTo [];

([] call EFUNC(tacpad,theme)) params ["", "_ink", "_accent", "_line"];
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _fontH = [] call EFUNC(tacpad,fontH);
private _textH = [TEXT_BODY] call EFUNC(tacpad,textH);
private _rowH = LIST_ROW_ONE;
private _markH = LIST_ROW_TWO;
private _padX = LIST_PAD_X;
private _gapX = LIST_GAP_PX * pixelW;
private _gapY = LIST_GAP_Y;
private _lineH = LIST_HEAD_K * _textH;
private _colGap = LIST_COLUMN_GAP * _padX;
private _cx = _padX;
private _cw = _w - 2 * _padX;
private _rowY = 0;

private _fnc_head = {
    params ["_name"];
    _rowY = _rowY + ([_body, [_cx - _padX, _rowY, _cw + 2 * _padX], _name] call EFUNC(tacpad,listHead));
};
// Buttons as wide as their words, as many to a row as fit; a press puts the
// value in the box, again clears it (the tablet's compass and distance rows).
// THE PICKS IN EVEN ROWS, every button as wide as the row shares out, at
// most QUICK_PICKS_ROW_MAX a row (user, 2026-12-24: "the north, south, east,
// west. They're kind of squished up, hard to read"): sized to their measured
// words they broke under themselves.
private _fnc_picks = {
    params ["_picks", "_key"];
    private _now = trim (([] call FUNC(barState)) getOrDefault [_key, ""]);
    private _wordW = 0;
    {_wordW = _wordW max ((_x # 0) getTextWidth [FONT_LABEL_BOLD, _fontH])} forEach _picks;
    private _fit = floor ((_cw + _gapX) / (_wordW * QUICK_PICKS_SLACK + 2 * _padX + _gapX)) max 1;
    private _rows = ceil (count _picks / (_fit min QUICK_PICKS_ROW_MAX));
    private _perRow = ceil (count _picks / _rows);
    private _cellW = (_cw - (_perRow - 1) * _gapX) / _perRow;
    {
        _x params ["_word", "_value"];
        private _x0 = _cx + (_forEachIndex mod _perRow) * (_cellW + _gapX);
        private _y0 = _rowY + (floor (_forEachIndex / _perRow)) * (_rowH + _gapY);
        [_body, [_x0, _y0, _cellW, _rowH], _word, _now isNotEqualTo "" && {(round parseNumber _now) isEqualTo _value}, {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(quick), ["", 0]]) params ["_key", "_value"];
            private _state = [] call FUNC(barState);
            private _picked = str _value;
            _state set [_key, [_picked, ""] select ((trim (_state getOrDefault [_key, ""])) isEqualTo _picked)];
            [] call FUNC(barRedraw);
        }, [_key, _value]] call FUNC(panelButton);
    } forEach _picks;
    _rowY = _rowY + _rows * (_rowH + _gapY);
};

// ---- WHAT TO DO NEXT, the whole width -------------------------------------------------
([[_last, _armed] select (_armed > 0)] call FUNC(quickMark)) params ["_nextSide", "_nextName"];
private _say = switch (true) do {
    case _here: {[format [QUICK_LIST_AT, mapGridPosition _at], _ink]};
    case (_armed > 0): {[format [QUICK_LIST_ARMED, trim format ["%1 %2", _nextSide, _nextName]], _ink]};
    default {[QUICK_HINT, _dim]};
};
[_body, [_padX, _rowY, _w - 2 * _padX, _lineH], _say # 0, _say # 1, TEXT_BODY, _here || _armed > 0, "left", false, "", true] call EFUNC(tacpad,drawText);
_rowY = _rowY + _lineH;
private _top = _rowY;

// The marks' column: as wide as the widest side or name, with the icon.
private _marks = [];
for "_i" from 1 to QUICK_MARKS do {_marks pushBack ([_i] call FUNC(quickMark))};
private _iconH = LIST_ICON_K * _markH;
private _iconW = _iconH * pixelW / pixelH;
private _nameW = 0;
{
    _nameW = _nameW max ((_x # 0) getTextWidth [FONT_LABEL, _fontH]) max ((_x # 1) getTextWidth [FONT_LABEL_BOLD, _fontH]);
} forEach _marks;
private _marksW = _iconW + _nameW + 3 * _padX;
private _two = (_w - 2 * _padX) >= _marksW + _colGap + LIST_COLUMN_EM * LIST_EM;

// ---- THE EIGHT MARKS ---------------------------------------------------------------
private _fnc_marks = {
    {
        _x params ["_side", "_name", "_colourId", "_class"];
        private _mark = _forEachIndex + 1;
        private _picked = [_mark isEqualTo _armed, _mark isEqualTo _last] select _here;
        private _rect = [_cx, _rowY, _cw, _markH];
        [_body, _rect, [_line, _ink] select _picked, [RULE_THIN, RULE_THICK] select _picked] call EFUNC(tacpad,drawFrame);
        [_body, [_cx + _padX, _rowY + (_markH - _iconH) / 2, _iconH], getText (configFile >> "CfgMarkers" >> _class >> "icon"), [_colourId, _class] call FUNC(colourOf)] call EFUNC(tacpad,drawIcon);
        private _wordX = _cx + 2 * _padX + _iconW;
        private _wordW = _cx + _cw - _padX - _wordX;
        private _textY = _rowY + (_markH - 2 * _textH) / 2;
        if (_side isEqualTo "") then {
            [_body, [_wordX, _rowY, _wordW, _markH], _name, _ink, TEXT_BODY, true, "left", false, "", true] call EFUNC(tacpad,drawText);
        } else {
            [_body, [_wordX, _textY, _wordW, _textH], _side, _ink, TEXT_BODY, false, "left", false, "", true] call EFUNC(tacpad,drawText);
            [_body, [_wordX, _textY + _textH, _wordW, _textH], _name, _ink, TEXT_BODY, true, "left", false, "", true] call EFUNC(tacpad,drawText);
        };
        private _hit = [_body, _rect, {
            params ["_ctrl"];
            private _mark = _ctrl getVariable [QGVAR(quick), 1];
            ["mark", _mark] call FUNC(quickState);
            // From DROP HERE the point is known: the pick waits for DROP HERE.
            if ((uiNamespace getVariable [QGVAR(quickAt), []]) isEqualTo []) then {
                uiNamespace setVariable [QGVAR(quickArmed), [_mark, 0] select ((uiNamespace getVariable [QGVAR(quickArmed), 0]) isEqualTo _mark)];
            };
            [] call FUNC(barRedraw);
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(quick), _mark];
        _hit ctrlSetTooltip trim format ["%1 %2", _side, _name];
        _rowY = _rowY + _markH + _gapY;
    } forEach _marks;
    // The note wraps word by word to the column: one size, never cut (test 2026-12-24).
    private _noteLines = [];
    private _noteLine = "";
    {
        private _try = trim format ["%1 %2", _noteLine, _x];
        if (_noteLine isNotEqualTo "" && {(_try getTextWidth [FONT_LABEL, _fontH]) > _cw - 2 * _padX}) then {
            _noteLines pushBack _noteLine;
            _noteLine = _x;
        } else {
            _noteLine = _try;
        };
    } forEach (QUICK_SET splitString " ");
    _noteLines pushBack _noteLine;
    {
        [_body, [_cx, _rowY, _cw, _lineH], _x, _dim, TEXT_BODY, false, "left", false, "", false] call EFUNC(tacpad,drawText);
        _rowY = _rowY + _lineH;
    } forEach _noteLines;
};

// ---- THE LABEL, THE LAYER, FROM ME, THE DROPS ------------------------------------------
private _fnc_rest = {
    [QUICK_HEAD_TEXT] call _fnc_head;
    [_body, [_cx, _rowY, _cw, _rowH], QUICK_KEY_TEXT, QUICK_HINT_TEXT, TEXT_MAX, {
        if ((uiNamespace getVariable [QGVAR(quickAt), []]) isNotEqualTo []) exitWith {[] call FUNC(quickHere)};
        uiNamespace setVariable [QGVAR(quickArmed), ([] call FUNC(quickState)) # 0];
        [] call FUNC(barRedraw);
    }] call FUNC(barEdit);
    _rowY = _rowY + _rowH + _gapY;

    [QUICK_ON_LAYER] call _fnc_head;
    _rowY = _rowY + ([_body, [_cx, _rowY, _cw, _rowH], _channel, {
        ["channel", _this # 0] call FUNC(quickState);
    }, QGVAR(quickLayerOpen)] call FUNC(layerPick)) + _gapY;

    [QUICK_FROM_ME] call _fnc_head;
    private _half = (_cw - _gapX) / 2;
    [_body, [_cx, _rowY, _half, _lineH], QUICK_LABEL_DIR, _dim, TEXT_BODY, false, "left", false, "", true] call EFUNC(tacpad,drawText);
    [_body, [_cx + _half + _gapX, _rowY, _half, _lineH], QUICK_LABEL_DISTANCE, _dim, TEXT_BODY, false, "left", false, "", true] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _lineH;
    [_body, [_cx, _rowY, _half, _rowH], QUICK_KEY_DIR, QUICK_HINT_DIR, QUICK_DIR_DIGITS] call FUNC(barEdit);
    [_body, [_cx + _half + _gapX, _rowY, _half, _rowH], QUICK_KEY_DISTANCE, QUICK_HINT_DISTANCE, QUICK_DISTANCE_DIGITS] call FUNC(barEdit);
    _rowY = _rowY + _rowH + _gapY;
    [QUICK_DIRECTIONS, QUICK_KEY_DIR] call _fnc_picks;
    [QUICK_DISTANCES apply {[format [QUICK_DISTANCE_WORD, _x], _x]}, QUICK_KEY_DISTANCE] call _fnc_picks;
    // The mark picked last, named, from where you stand.
    ([_last] call FUNC(quickMark)) params ["_side", "_name"];
    [_body, [_cx, _rowY, _cw, _rowH], trim format ["DROP %1 %2", _side, _name], false, {
        private _state = [] call FUNC(barState);
        private _me = call CBA_fnc_currentUnit;
        private _typed = _state getOrDefault [QUICK_KEY_DIR, ""];
        private _dir = [parseNumber _typed, getDir vehicle _me] select ((trim _typed) isEqualTo "");
        [_me getPos [(parseNumber (_state getOrDefault [QUICK_KEY_DISTANCE, ""])) max 0, _dir], ([] call FUNC(quickState)) # 0, _state getOrDefault [QUICK_KEY_TEXT, ""]] call FUNC(quickDrop);
        _state set [QUICK_KEY_TEXT, ""];
        uiNamespace setVariable [QGVAR(quickArmed), 0];
        [] call FUNC(barRedraw);
    }] call FUNC(panelButton);
    _rowY = _rowY + _rowH + _gapY;
    if (_here) then {
        [_body, [_cx, _rowY, _cw, _rowH], QUICK_LIST_DROP, true, {
            [{[] call FUNC(quickHere)}, []] call CBA_fnc_execNextFrame;
        }] call FUNC(panelButton);
        _rowY = _rowY + _rowH + _gapY;
    };
};

private _bottom = 0;
if (_two) then {
    _cw = _marksW;
    [] call _fnc_marks;
    _bottom = _rowY;
    _cx = _padX + _marksW + _colGap;
    _cw = _w - _padX - _cx;
    _rowY = _top;
    [] call _fnc_rest;
    _bottom = _bottom max _rowY;
} else {
    [] call _fnc_marks;
    [] call _fnc_rest;
    _bottom = _rowY;
};
_bottom + _gapY
