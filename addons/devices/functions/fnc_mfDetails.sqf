#include "script_component.hpp"
/*
 * Author: YonV
 * MAP FIRST's details drawer (docs/new/PLAN_ATAK_STYLE.md step 9): one drawer
 * for the one thing selected - a unit, a mark, a measure. On the map's left,
 * under the crosshair: its title and X, every line the target provider gave
 * (its "details", else its "lines"), then its actions - the radial menu's,
 * DETAILS aside. An action runs and the drawer closes. The selection is ringed
 * on the map (FUNC(mfSelectDraw)). An empty context closes it.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: Context, from tacbft_tacpad_fnc_radialContext <HASHMAP> (optional, default close)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, _context] call tacbft_devices_fnc_mfDetails
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_context", createHashMap, [createHashMap]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])}) exitWith {};
private _floats = _display getVariable [QGVAR(mfFloats), createHashMap];
ctrlDelete ((_floats getOrDefault ["details", [controlNull]]) # 0);
_floats deleteAt "details";
_display setVariable [QGVAR(mfSelected), _context];
// The walking devices' NAV page reads what was selected last (FUNC(navPageView), step 18).
GVAR(navSelected) = [];
if (count _context > 0 && {!isNil QEFUNC(draw,radialEnd)}) then {
    GVAR(navSelected) = [_context getOrDefault ["title", ""], [_context] call EFUNC(draw,radialEnd)];
};
if (count _context == 0) exitWith {};

([_display] call FUNC(mfUnit)) params ["_uw", "_uh"];
private _rows = _display getVariable [QGVAR(rows), createHashMap];
(_rows getOrDefault ["map", [0, 0, 0, 0]]) params ["_mx", "_my", "", "_mh"];
private _cursorH = (_rows getOrDefault ["cursor", [0, 0, 0, 0]]) # 3;
// Under the compass and CENTRE ON ME (FUNC(mfTop)).
private _top = (MF_EDGE_U + MF_GAP_U) * _uh + (_display getVariable [QGVAR(mfTopH), MF_CENTRE_U * _uh]);
private _bottom = _mh - _cursorH - MF_EDGE_U * _uh;
private _w = MF_DRAWER_W_U * _uw;
private _rowH = MF_DRAWER_ROW_U * _uh;
private _pad = MF_GAP_U * _uw;
private _maxH = _bottom - _top;

private _lines = (_context getOrDefault ["details", _context getOrDefault ["lines", []]]) select {_x isEqualType ""};
private _items = ([_context] call EFUNC(tacpad,radialItems)) select {(_x # 0) isNotEqualTo MF_RADIAL_DETAILS};
private _h = (_rowH * (1 + count _lines + count _items) + 2 * _pad) min _maxH;
private _body = [_display, "details", [_mx + MF_EDGE_U * _uw, _my + _top, _w, _h]] call FUNC(mfFloat);

private _ground = +(["ground"] call EFUNC(tacpad,theme));
_ground set [3, 1];
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
[_body, [0, 0, _w, _h], _ground] call EFUNC(tacpad,drawFill);
[_body, [0, 0, _w, _h], _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);

// The title, and X.
private _xW = _rowH * pixelW / pixelH;
[_body, [_pad, _pad, _w - 3 * _pad - _xW, _rowH], toUpper (_context getOrDefault ["title", ""]), _ink, TEXT_TITLE, true, "left", false, "", true] call EFUNC(tacpad,drawText);
private _close = [_w - _pad - _xW, _pad, _xW, _rowH];
[_body, _close, MF_DRAWER_CLOSE, _ink, MF_TEXT, true, "center"] call EFUNC(tacpad,drawText);
[_body, _close, {[{[_this] call FUNC(mfDetails)}, ctrlParent (_this select 0)] call CBA_fnc_execNextFrame}] call EFUNC(tacpad,drawHit);

private _rowY = _pad + _rowH;
{
    if (_rowY + _rowH > _h) then {break};
    [_body, [_pad, _rowY, _w - 2 * _pad, _rowH], _x, _dim, MF_TEXT, false, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _rowH;
} forEach _lines;

// The actions, as rows.
{
    _x params ["_label", "_code", "_enabled", "_danger"];
    if (_rowY + _rowH > _h) then {break};
    private _rect = [_pad, _rowY, _w - 2 * _pad, _rowH];
    private _edge = [[_dim, _ink] select _enabled, _accent] select (_danger && _enabled);
    [_body, _rect, _edge, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_body, _rect, _label, _edge, MF_TEXT, true, "center", true, "", true] call EFUNC(tacpad,drawText);
    if (_enabled) then {
        private _btn = [_body, _rect, {
            params ["_ctrl"];
            [{
                params ["_display", "_code", "_context"];
                [_display] call FUNC(mfDetails);
                [_context] call _code;
            }, [ctrlParent _ctrl, _ctrl getVariable QGVAR(mfCode), _ctrl getVariable QGVAR(mfContext)]] call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _btn setVariable [QGVAR(mfCode), _code];
        _btn setVariable [QGVAR(mfContext), _context];
    };
    _rowY = _rowY + _rowH;
} forEach _items;
