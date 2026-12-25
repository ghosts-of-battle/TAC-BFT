#include "script_component.hpp"
/*
 * Author: YonV
 * DROP MARK's pane (docs/new/PLAN_ATAK_STYLE.md step 6; user, 2026-12-13): the
 * player's eight marks (the settings mark1 to mark8), two across; the layer it
 * goes on (FUNC(layerPick)); a direction in degrees and a distance from you,
 * each typed in its field or one of QUICK_DIRECTIONS and QUICK_DISTANCES; the
 * button that drops it there. A mark pressed is armed: the
 * next press on the map drops it there (FUNC(quickClick)); pressed again it is
 * not. The mark and the channel picked stay picked (profile).
 *
 * On a list host (HOST_LIST: the ATAK) the pane is FUNC(quickList)'s: every
 * part of this one laid out for the 16:7 screen, with DROP HERE's point and
 * the label box.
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
 * [_body, _w, _h] call tacbft_draw_fnc_quickPanel
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
// A list host's own layout (the ATAK's narrow pane).
if (HOST_LIST) exitWith {_this call FUNC(quickList)};
([] call FUNC(quickState)) params ["_last", "_channel"];
private _armed = uiNamespace getVariable [QGVAR(quickArmed), 0];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _rowH = PANE_ROW(_w);
private _gapX = PANE_GAP_X(_w);
private _gapY = PANE_GAP_Y(_w);
private _labelH = PANE_LABEL_H(_rowH);
private _rowY = _gapY;

private _fnc_label = {
    params ["_text", "_colour"];
    [_body, [_gapX, _rowY, _w - 2 * _gapX, _labelH], _text, _colour, TEXT_LABEL] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _labelH;
};
private _fnc_rect = {
    params ["_index", "_cols", "_cellH"];
    private _cellW = (_w - _gapX * (_cols + 1)) / _cols;
    [_gapX + (_index mod _cols) * (_cellW + _gapX), _rowY + floor (_index / _cols) * (_cellH + _gapY), _cellW, _cellH]
};

([[QUICK_HINT, _dim], [QUICK_ARMED, _ink]] select (_armed > 0)) call _fnc_label;

private _cols = PANE_COLS;
private _markH = QUICK_MARK_ROWS * _rowH;
for "_i" from 1 to QUICK_MARKS do {
    ([_i] call FUNC(quickMark)) params ["_side", "_name", "_colourId", "_class"];
    [
        _body,
        [_i - 1, _cols, _markH] call _fnc_rect,
        _name,
        _i isEqualTo _armed,
        {
            params ["_ctrl"];
            private _mark = _ctrl getVariable QGVAR(quick);
            ["mark", _mark] call FUNC(quickState);
            uiNamespace setVariable [QGVAR(quickArmed), [_mark, 0] select ((uiNamespace getVariable [QGVAR(quickArmed), 0]) isEqualTo _mark)];
            [] call FUNC(barRedraw);
        },
        _i,
        getText (configFile >> "CfgMarkers" >> _class >> "icon"),
        [_colourId, _class] call FUNC(colourOf),
        _side
    ] call FUNC(panelButton);
};
_rowY = _rowY + ceil (QUICK_MARKS / _cols) * (_markH + _gapY);
[QUICK_SET, _dim] call _fnc_label;

// The layer it goes on: the LAYERS pane's names in a drop-down (FUNC(layerPick);
// user, 2026-12-20: "needs to match the map layers drop down").
[QUICK_ON_LAYER, _dim] call _fnc_label;
_rowY = _rowY + ([_body, [_gapX, _rowY, _w - 2 * _gapX, _rowH], _channel, {
    ["channel", _this # 0] call FUNC(quickState);
}, QGVAR(quickLayerOpen)] call FUNC(layerPick)) + 2 * _gapY;

// From you: the direction and the distance, each a field to type in over its
// buttons (user, 2026-12-13: "add a direction like with a degree field and a
// distance"; 2026-12-20: "still needs fields to enter the direction and
// distance").
[QUICK_FROM_ME, _dim] call _fnc_label;
[QUICK_LABEL_DIR, _dim] call _fnc_label;
[_body, [_gapX, _rowY, _w - 2 * _gapX, _rowH], QUICK_KEY_DIR, QUICK_HINT_DIR, QUICK_DIR_DIGITS] call FUNC(barEdit);
_rowY = _rowY + _rowH + _gapY;
// A row of compass points into the direction field (user, 2026-12-20: "we also
// need a row for direction"); pressed again, it is cleared.
private _typedDir = trim (([] call FUNC(barState)) getOrDefault [QUICK_KEY_DIR, ""]);
private _dirCols = count QUICK_DIRECTIONS;
{
    _x params ["_word", "_deg"];
    [_body, [_forEachIndex, _dirCols, _rowH] call _fnc_rect, _word, _typedDir isNotEqualTo "" && {(round parseNumber _typedDir) isEqualTo _deg}, {
        private _state = [] call FUNC(barState);
        private _picked = str ((_this select 0) getVariable QGVAR(quick));
        _state set [QUICK_KEY_DIR, [_picked, ""] select ((trim (_state getOrDefault [QUICK_KEY_DIR, ""])) isEqualTo _picked)];
        [] call FUNC(barRedraw);
    }, _deg] call FUNC(panelButton);
} forEach QUICK_DIRECTIONS;
_rowY = _rowY + ceil (count QUICK_DIRECTIONS / _dirCols) * (_rowH + _gapY) + _gapY;
[QUICK_LABEL_DISTANCE, _dim] call _fnc_label;
[_body, [_gapX, _rowY, _w - 2 * _gapX, _rowH], QUICK_KEY_DISTANCE, QUICK_HINT_DISTANCE, QUICK_DISTANCE_DIGITS] call FUNC(barEdit);
_rowY = _rowY + _rowH + _gapY;
// The distances say they are metres (user, 2026-12-20: "put m's after the
// numbers").
private _distance = round parseNumber (([] call FUNC(barState)) getOrDefault [QUICK_KEY_DISTANCE, ""]);
private _distCols = count QUICK_DISTANCES;
{
    [_body, [_forEachIndex, _distCols, _rowH] call _fnc_rect, format [QUICK_DISTANCE_WORD, _x], _x isEqualTo _distance, {
        private _state = [] call FUNC(barState);
        private _picked = str ((_this select 0) getVariable QGVAR(quick));
        _state set [QUICK_KEY_DISTANCE, [_picked, ""] select ((_state getOrDefault [QUICK_KEY_DISTANCE, ""]) isEqualTo _picked)];
        [] call FUNC(barRedraw);
    }, _x] call FUNC(panelButton);
} forEach QUICK_DISTANCES;
_rowY = _rowY + ceil (count QUICK_DISTANCES / _distCols) * (_rowH + _gapY) + _gapY;

// The mark picked last, named.
([_last] call FUNC(quickMark)) params ["_side", "_name"];
[_body, [_gapX, _rowY, _w - 2 * _gapX, _rowH], trim format ["DROP %1 %2", _side, _name], false, {
    private _state = [] call FUNC(barState);
    private _me = call CBA_fnc_currentUnit;
    private _typed = _state getOrDefault [QUICK_KEY_DIR, ""];
    private _dir = [parseNumber _typed, getDir vehicle _me] select ((trim _typed) isEqualTo "");
    [_me getPos [(parseNumber (_state getOrDefault [QUICK_KEY_DISTANCE, ""])) max 0, _dir]] call FUNC(quickDrop);
    uiNamespace setVariable [QGVAR(quickArmed), 0];
    [] call FUNC(barRedraw);
}] call FUNC(panelButton);

_rowY + _rowH + _gapY
