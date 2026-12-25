#include "script_component.hpp"
/*
 * Author: YonV
 * Where a pane goes on the ATAK's full screen (the owner's mock-up,
 * 2026-12-24): one pane at a time over the right of the opening, PANE_K of
 * its width, from under the app icons to the bottom, clear of the phones'
 * round corners. Every kind lands there - this addon's panels (FUNC(panel))
 * and the mod's apps, which the tacpad shell places through its paneHandler
 * (tacbft_tacpad_fnc_appPaneRect). On a panel's portrait screen the pane is
 * the opening's whole width, its lower PANE_PORTRAIT_K, under the map.
 * The ATAK's list panels (PANE_NARROW: MARKS, DRAW, LAYERS, CONTACTS; user,
 * 2026-12-24: "that's way too wide") are narrow: PANE_NARROW text heights each.
 * TAC//MSG (PANE_MSG, PANE_COMPOSE) is wide: from right of the left buttons
 * to the right corner, its three columns side by side
 * (tacbft_tacpad_fnc_readerPhone).
 *
 * Arguments:
 * 0: Pane kind - a shell pane kind, or the ATAK panel's id <STRING> (optional, default PANE_SIDE)
 *
 * Return Value:
 * [x, y, w, h], or [] with no full screen up <ARRAY>
 *
 * Example:
 * ["side"] call tacbft_atak_fnc_paneRect
 *
 * Public: No
 */

params [["_kind", PANE_SIDE, [""]]];

private _display = uiNamespace getVariable [QGVAR(screen), displayNull];
if (isNull _display) exitWith {[]};
private _rect = _display getVariable [QGVAR(rect), [0, 0, 0, 0]];
(_display getVariable [QGVAR(hole), _rect]) params ["_hx", "_hy", "_hw", "_hh"];
([_rect] call FUNC(unit)) params ["_ux", "_uy"];
(((createHashMapFromArray ATAK_CORNERS) getOrDefault [_display getVariable [QGVAR(frame), ""], [0, 0]])) params ["_sideU", "_tbU"];

// A PANEL'S SCREEN, taller than wide (FUNC(bmsOpen)): layout A, LIST across
// the opening's whole width, its lower part; the map stays live above.
if (_hh / pixelH > _hw / pixelW) exitWith {
    private _paneH = PANE_PORTRAIT_K * _hh;
    [_hx, _hy + _hh - _paneH, _hw, _paneH]
};
private _right = _hx + _hw - _sideU * _ux;
// Under the icon row; at the top on the handheld's screen, which has none (FUNC(bmsOpen)).
private _top = _hy + (_tbU + ([PANE_TOP_U, EDGE_U] select GVAR(bms))) * _uy;
private _bottom = _hy + _hh - _tbU * _uy;
private _w = PANE_K * _hw;
// TAC//MSG's three columns: from right of the left buttons (FUNC(chrome)).
if (_kind in [PANE_MSG, PANE_COMPOSE]) then {
    _w = _right - (_hx + (_sideU + EDGE_U + BTN_U + EDGE_U) * _ux);
};
// The panels laid out as a phone's list (PANE_NARROW): as wide as their rows
// need at the one text size, never wider than any pane.
private _em = (createHashMapFromArray PANE_NARROW) getOrDefault [_kind, 0];
if (_em > 0) then {
    _w = (_em * ([] call EFUNC(tacpad,fontH)) * pixelW / pixelH) min _w;
};
[_right - _w, _top, _w, (_bottom - _top) max 0]
