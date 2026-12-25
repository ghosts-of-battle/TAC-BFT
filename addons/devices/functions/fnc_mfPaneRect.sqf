#include "script_component.hpp"
/*
 * Author: YonV
 * Where MAP FIRST puts an app's pane (docs/new/PLAN_ATAK_STYLE.md step 13):
 * against the map's right edge, from its top down to the readout. A SIDE pane is
 * a third of the map (MF_PANE_SIDE_U); a WIDE pane (MF_PANE_WIDE_U) leaves a
 * strip of live map on the left, the crosshair in it. The tacpad shell asks through its paneHandler
 * (tacbft_tacpad_fnc_appPaneRect).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: Pane kind, PANE_SIDE, PANE_SMALL, PANE_WIDE, PANE_MSG or PANE_COMPOSE <STRING>
 *
 * Return Value:
 * [x, y, w, h], or [] with no MAP FIRST tablet open <ARRAY>
 *
 * Example:
 * [_display, "side"] call tacbft_devices_fnc_mfPaneRect
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_kind", PANE_WIDE, [""]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])}) exitWith {[]};
([_display] call FUNC(mfUnit)) params ["_uw", "_uh"];
private _rows = _display getVariable [QGVAR(rows), createHashMap];
(_rows getOrDefault ["map", [0, 0, 0, 0]]) params ["_mx", "_my", "_mw", "_mh"];
private _cursorH = (_rows getOrDefault ["cursor", [0, 0, 0, 0]]) # 3;

private _right = _mx + _mw - MF_GAP_U * _uw;
private _w = (switch (_kind) do {
    case PANE_SIDE;
    case PANE_SMALL: {MF_PANE_SIDE_U};
    default {MF_PANE_WIDE_U};
}) * _uw;
private _top = _my + MF_GAP_U * _uh;
private _bottom = _my + _mh - _cursorH - MF_GAP_U * _uh;
// MSG TAKES THE WHOLE SCREEN, read or written (user, 2026-12-22: "it can go
// all the way to the left window border"; 2026-12-24: "Messaging app needs to
// take up the whole screen ... too squished up if it's not full screen").
if (_kind in [PANE_MSG, PANE_COMPOSE]) then {_w = _right - _mx - MF_GAP_U * _uw};
[(_right - _w) max _mx, _top, _w min (_right - _mx), _bottom - _top]
