#include "script_component.hpp"
/*
 * Author: YonV
 * NAV's pane (docs/new/PLAN_ATAK_STYLE.md step 8; user, 2026-12-13: "add ability
 * to shape the line and to add additional points"). ADD POINTS: each press on
 * the map or a unit adds a point, until it is pressed again. While the pane is
 * up a point of the route can be dragged, and so can the line, which bends
 * there (FUNC(navDown)). Under it the route: each point with its leg's range
 * and bearing and an X that takes it out, then the whole length. Other addons
 * can add a button that takes the route somewhere else (GVAR(navSends)).
 * On a list host (HOST_LIST) rows the list's height and only the line that
 * says what to do now.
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
 * [_body, _w, _h] call tacbft_draw_fnc_navPanel
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
(ctrlParent _body) setVariable [QGVAR(navUp), true];
private _arm = uiNamespace getVariable [QGVAR(navArm), false];
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _rowH = PANE_ROW(_w);
private _gapX = PANE_GAP_X(_w);
private _gapY = PANE_GAP_Y(_w);
private _labelH = PANE_LABEL_H(_rowH);
private _list = HOST_LIST;
private _half = (_w - 3 * _gapX) / 2;
private _rowY = _gapY;

private _fnc_line = {
    params ["_text", "_colour"];
    [_body, [_gapX, _rowY, _w - 2 * _gapX, _labelH], _text, _colour, TEXT_LABEL] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _labelH;
};

// On a list host (HOST_LIST) only the line that says what to do now.
if (!_list || _arm) then {[[NAV_HINT_IDLE, NAV_HINT_ARM] select _arm, [_dim, _ink] select _arm] call _fnc_line};
if (!_list && {GVAR(navRoute) isNotEqualTo []}) then {
    {[_x, _dim] call _fnc_line} forEach NAV_HINT_SHAPE;
};
_rowY = _rowY + _gapY;

[_body, [_gapX, _rowY, _half, _rowH], "ADD POINTS", _arm, {
    uiNamespace setVariable [QGVAR(navArm), !(uiNamespace getVariable [QGVAR(navArm), false])];
    [] call FUNC(barRedraw);
}] call FUNC(panelButton);
[_body, [2 * _gapX + _half, _rowY, _half, _rowH], "CLEAR", false, {
    uiNamespace setVariable [QGVAR(navArm), false];
    [[]] call FUNC(navStore);
}] call FUNC(panelButton);
_rowY = _rowY + _rowH + _gapY;
if (GVAR(navRoute) isNotEqualTo []) then {
    {
        _x params ["_label", "_shown", "_press"];
        if !([] call _shown) then {continue};
        [_body, [_gapX, _rowY, _w - 2 * _gapX, _rowH], _label, false, _press] call FUNC(panelButton);
        _rowY = _rowY + _rowH + _gapY;
    } forEach GVAR(navSends);
};

// The route, the point you go to first.
private _from = getPosASL (call CBA_fnc_currentUnit);
_from = [_from # 0, _from # 1];
private _length = 0;
private _xW = _rowH * pixelW / pixelH;
{
    private _at = [_x] call FUNC(rbPos);
    if (_at isEqualTo []) then {continue};
    private _name = if (_x isEqualType objNull) then {name _x} else {mapGridPosition _at};
    _length = _length + (_from distance2D _at);
    [_body, [_gapX, _rowY, _w - 3 * _gapX - _xW, _labelH], format ["%1  %2", _forEachIndex + 1, _name], _ink, TEXT_LABEL, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_gapX, _rowY + _labelH, _w - 3 * _gapX - _xW, _labelH], [_from, _at] call FUNC(rbText), _dim, TEXT_LABEL, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_w - _gapX - _xW, _rowY + _labelH - _rowH / 2, _xW, _rowH], "X", false, {
        private _route = +GVAR(navRoute);
        _route deleteAt ((_this select 0) getVariable QGVAR(quick));
        [_route] call FUNC(navStore);
    }, _forEachIndex] call FUNC(panelButton);
    _rowY = _rowY + 2 * _labelH + _gapY;
    _from = _at;
} forEach GVAR(navRoute);
if (count GVAR(navRoute) > 1) then {
    [format [NAV_TOTAL, [format ["%1 M", round _length], format ["%1 KM", (round (_length / 100)) / 10]] select (_length >= RB_KM)], _ink] call _fnc_line;
};

_rowY + _gapY
