#include "script_component.hpp"
/*
 * Author: YonV
 * Opens a tool's pane on the tablet's map, at its right edge, or closes it
 * with "". ONE WINDOW AT A TIME (user, 2026-12-13: "changing apps should close
 * the open apps"): opening one closes the open app and any other tool, and the closing tool's close code
 * runs (DRAW's takes the draw bar down). The pane is as tall as what is in it.
 * Called again with the same id it redraws in place.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: Tool id, "" to close <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, "draw"] call tacbft_devices_fnc_mfFlyout
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])}) exitWith {};
private _was = _display getVariable [QGVAR(mfFlyout), ""];
if (_was isNotEqualTo "" && _was isNotEqualTo _id) then {
    [_display] call ((GVAR(mfTools) getOrDefault [_was, ["", 0, {}, {}, 0, {}]]) param [5, {}]);
};
if (_id isNotEqualTo "" && _was isNotEqualTo _id && {(uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo ""}) then {
    [] call EFUNC(tacpad,appClose);
};
_display setVariable [QGVAR(mfFlyout), _id];

private _floats = _display getVariable [QGVAR(mfFloats), createHashMap];
ctrlDelete ((_floats getOrDefault ["flyout", [controlNull]]) # 0);
_floats deleteAt "flyout";
if (_id isEqualTo "") exitWith {};

([_display] call FUNC(mfUnit)) params ["_uw", "_uh"];
private _rows = _display getVariable [QGVAR(rows), createHashMap];
(_rows getOrDefault ["map", [0, 0, 0, 0]]) params ["_mx", "_my", "_mw", "_mh"];
private _cursorH = (_rows getOrDefault ["cursor", [0, 0, 0, 0]]) # 3;

// Every list scrolls when it is taller than the map, DRAW too (user,
// 2026-12-24: its rows had been packed to the map's height until their words
// overlapped).
(GVAR(mfTools) getOrDefault [_id, ["", 0, {}, {}, MF_FLY_W_U]]) params ["", "", "", "_draw", ["_flyW", MF_FLY_W_U], "", ["_twoW", 0]];
private _h = _mh - _cursorH - 2 * MF_GAP_U * _uh;
private _y0 = _my + MF_GAP_U * _uh;
private _ground = +(["ground"] call EFUNC(tacpad,theme));
_ground set [3, 1];
private _w = 0;
private _body = controlNull;
private _fill = controlNull;
private _used = 0;
// Drawn at its width; taller than the map and the tool has a two-column
// width (DRAW's MARKER; user, 2026-12-24: "fit all on one goddamn screen"),
// drawn again that wide, in two columns.
{
    _x params ["_flyNow", "_two"];
    if (_two && {_used <= _h || _twoW <= _flyW}) then {continue};
    private _floatsNow = _display getVariable [QGVAR(mfFloats), createHashMap];
    ctrlDelete ((_floatsNow getOrDefault ["flyout", [controlNull]]) # 0);
    _floatsNow deleteAt "flyout";
    _w = (_flyNow * _uw) min (_mw - 2 * MF_GAP_U * _uw);
    private _x0 = (_mx + _mw - MF_GAP_U * _uw - _w) max _mx;
    _body = [_display, "flyout", [_x0, _y0, _w, _h], true] call FUNC(mfFloat);
    _fill = [_body, [0, 0, _w, _h], _ground] call EFUNC(tacpad,drawFill);
    // Room for the scroll bar, so it never lies over a word.
    private _inW = _w - ([] call EFUNC(tacpad,scrollW));
    _used = [_body, _inW, _h, _two] call _draw;
    if (isNil "_used" || {!(_used isEqualType 0)} || {_used < 0}) then {_used = _h};
} forEach [[_flyW, false], [_twoW, true]];
// The ground under all of it - in a body that scrolls, the part past the
// bottom too.
_fill ctrlSetPositionH (_used max _h);
_fill ctrlCommit 0;
_used = _used min _h;
// As tall as what is in it.
private _group = ((_display getVariable [QGVAR(mfFloats), createHashMap]) getOrDefault ["flyout", [controlNull]]) # 0;
{
    _x ctrlSetPositionH _used;
    _x ctrlCommit 0;
} forEach [_group, _body];
if (_used < _h) then {
    _fill ctrlSetPositionH _used;
    _fill ctrlCommit 0;
};
[_body, [0, 0, _w, _used], ["ink"] call EFUNC(tacpad,theme), RULE_THIN] call EFUNC(tacpad,drawFrame);

// AN X IN THE TOP RIGHT, on the pane's group so it stays put when the list
// scrolls (user, 2026-12-24: "the layers needs ... a close button. A lot of
// these windows, like contact, all of them like need a little X up in the
// upper right hand corner to close").
private _xH = MF_FLY_ROW_U * _uh;
private _xW = _xH * pixelW / pixelH;
private _close = [_w - _xW, 0, _xW, _xH];
[_group, _close, _ground] call EFUNC(tacpad,drawFill);
[_group, _close, MF_DRAWER_CLOSE, ["ink"] call EFUNC(tacpad,theme), MF_TEXT, true, "center"] call EFUNC(tacpad,drawText);
[_group, _close, {[{[_this, ""] call FUNC(mfFlyout)}, ctrlParent (_this select 0)] call CBA_fnc_execNextFrame}] call EFUNC(tacpad,drawHit);
