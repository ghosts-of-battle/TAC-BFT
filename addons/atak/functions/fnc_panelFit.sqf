#include "script_component.hpp"
/*
 * Author: YonV
 * A list panel (PANE_NARROW: MARKS, DRAW, LAYERS, CONTACTS) only as tall as
 * what is drawn in it (user, 2026-12-24, on the S20 screenshot: "way to wide
 * poor use of space"): the body cut to the height its rows took, the panel
 * to its header and that body - the map shows under it. Taller than the pane,
 * it keeps the pane's height and scrolls. On a panel's portrait screen the
 * pane keeps its foot (FUNC(paneRect)).
 *
 * Arguments:
 * 0: The full screen <DISPLAY>
 * 1: Panel id <STRING>
 * 2: Height its body took <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, "marks", _used] call tacbft_atak_fnc_panelFit
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]], ["_used", -1, [0]]];

if (isNull _display || _used < 0 || {!(_id in ((PANE_NARROW) apply {_x # 0}))}) exitWith {};
private _group = _display getVariable [QGVAR(panelGroup), controlNull];
private _body = _display getVariable [QGVAR(panelBody), controlNull];
if (isNull _group || isNull _body) exitWith {};
(_display getVariable [QGVAR(panelRect), ctrlPosition _group]) params ["_px", "_py", "_pw", "_ph"];
private _head = _display getVariable [QGVAR(panelHead), 0];
private _bodyH = _used min (_ph - _head) max 0;
_body ctrlSetPositionH _bodyH;
_body ctrlCommit 0;
private _h = _head + _bodyH;
_group ctrlSetPosition [_px, [_py, _py + _ph - _h] select GVAR(bmsPortrait), _pw, _h];
_group ctrlCommit 0;
