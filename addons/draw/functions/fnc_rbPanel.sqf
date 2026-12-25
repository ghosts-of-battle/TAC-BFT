#include "script_component.hpp"
/*
 * Author: YonV
 * RANGE LINE's pane (docs/new/PLAN_ATAK_STYLE.md step 7): its three steps, the
 * one to do now lit (user, 2026-12-13: "better instructions"); NEW LINE arms
 * two presses on the map - points or units - and CLEAR takes every line down;
 * under them each line, its range and bearing now, and X to take it down.
 * On a list host (HOST_LIST) each line is two lines: its ends, then its
 * range and bearing; the three steps and what it shows as on the tablet.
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
 * [_body, _w, _h] call tacbft_draw_fnc_rbPanel
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
private _arm = uiNamespace getVariable [QGVAR(rbArm), false];
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _rowH = PANE_ROW(_w);
private _gapX = PANE_GAP_X(_w);
private _gapY = PANE_GAP_Y(_w);
private _list = HOST_LIST;
private _half = (_w - 3 * _gapX) / 2;
private _rowY = _gapY;

// The steps: waiting for NEW LINE, for the first press, for the second.
private _step = switch (true) do {
    case (_arm isEqualTo false): {0};
    case (_arm isEqualTo true): {1};
    default {2};
};
private _stepH = PANE_LABEL_H(_rowH);
{
    private _now = _forEachIndex isEqualTo _step;
    [_body, [_gapX, _rowY, _w - 2 * _gapX, _stepH], _x, [_dim, _ink] select _now, TEXT_LABEL, _now] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _stepH;
} forEach RB_STEPS;
[_body, [_gapX, _rowY, _w - 2 * _gapX, _stepH], RB_WHAT, _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
_rowY = _rowY + _stepH;
_rowY = _rowY + _gapY;

// NEW LINE (lit while armed) and CLEAR.
[_body, [_gapX, _rowY, _half, _rowH], "NEW LINE", _arm isNotEqualTo false, {
    uiNamespace setVariable [QGVAR(rbArm), (uiNamespace getVariable [QGVAR(rbArm), false]) isEqualTo false];
    [] call FUNC(barRedraw);
}] call FUNC(panelButton);
[_body, [2 * _gapX + _half, _rowY, _half, _rowH], "CLEAR ALL", false, {
    GVAR(rbLines) = [];
    uiNamespace setVariable [QGVAR(rbArm), false];
    [] call FUNC(barRedraw);
}] call FUNC(panelButton);
_rowY = _rowY + _rowH + _gapY;

// The lines, newest first.
private _lines = missionNamespace getVariable [QGVAR(rbLines), []];
private _xW = _rowH * pixelW / pixelH;
private _fnc_name = {
    params ["_end"];
    if (_end isEqualType objNull) exitWith {[name _end, RB_ME] select (_end isEqualTo (call CBA_fnc_currentUnit))};
    mapGridPosition _end
};
for "_i" from (count _lines - 1) to 0 step -1 do {
    (_lines # _i) params ["_a", "_b"];
    private _from = [_a] call FUNC(rbPos);
    private _to = [_b] call FUNC(rbPos);
    private _gone = _from isEqualTo [] || {_to isEqualTo []};
    private _itemH = _rowH;
    if (_list) then {
        // Two lines: the ends, then the range and bearing.
        private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
        _itemH = LIST_ROW_TWO;
        private _textY = _rowY + (_itemH - 2 * _lineH) / 2;
        [_body, [_gapX, _textY, _w - 3 * _gapX - _xW, _lineH], format ["%1 > %2", [_a] call _fnc_name, [_b] call _fnc_name], _ink, TEXT_BODY, true, "left", false, FONT_MONO, false] call EFUNC(tacpad,drawText);
        [_body, [_gapX, _textY + _lineH, _w - 3 * _gapX - _xW, _lineH], ["GONE", [_from, _to] call FUNC(rbText)] select !_gone, _dim, TEXT_BODY, false, "left", false, FONT_MONO, false] call EFUNC(tacpad,drawText);
    } else {
        private _text = [format ["%1 > %2  %3", [_a] call _fnc_name, [_b] call _fnc_name, [_from, _to] call FUNC(rbText)], "GONE"] select _gone;
        [_body, [_gapX, _rowY, _w - 3 * _gapX - _xW, _rowH], _text, _ink, TEXT_LABEL, false, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
    };
    private _del = [_w - _gapX - _xW, _rowY + (_itemH - _rowH) / 2, _xW, _rowH];
    [_body, _del, _dim, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_body, _del, "X", _ink, QUICK_TEXT, true, "center"] call EFUNC(tacpad,drawText);
    private _btn = [_body, _del, {
        private _lines = missionNamespace getVariable [QGVAR(rbLines), []];
        _lines deleteAt ((_this select 0) getVariable QGVAR(rbIndex));
        [] call FUNC(barRedraw);
    }] call EFUNC(tacpad,drawHit);
    _btn setVariable [QGVAR(rbIndex), _i];
    _rowY = _rowY + _itemH;
};

_rowY + _gapY
