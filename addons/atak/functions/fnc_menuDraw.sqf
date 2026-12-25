#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK's MENU: every app as a tile - its icon over its name - as many
 * across as the pane holds (user, 2026-12-24: "when you hit the menu ...
 * instead of a bunch of tiles like it's supposed to be. It's just a big long
 * app"); the body scrolls past the pane. The open one is outlined. A press is
 * the same as the app's own press (FUNC(press)).
 *
 * Arguments:
 * 0: The panel's body <CONTROL>
 * 1: Width <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w] call tacbft_atak_fnc_menuDraw
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]]];

if (isNull _body) exitWith {};
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
private _padX = LIST_PAD_X;
private _padY = LIST_GAP_Y;
private _iconH = _lineH * MENU_TILE_ICON_K;
private _open = GVAR(appOpen);

// A tile as wide as the longest name, as many across as fit (at least
// MENU_TILE_MIN_COLS), the spare width shared out.
private _fontH = [] call EFUNC(tacpad,fontH);
private _nameW = 0;
{_nameW = _nameW max ((_x # 1) getTextWidth [FONT_LABEL_BOLD, _fontH])} forEach APPS;
private _cols = (floor ((_w - _padX) / (_nameW + 3 * _padX))) max MENU_TILE_MIN_COLS;
private _tileW = (_w - _padX * (_cols + 1)) / _cols;
private _tileH = _padY * 3 + _iconH + _lineH;

{
    _x params ["_id", "_label", "_texture"];
    private _tx = _padX + (_forEachIndex % _cols) * (_tileW + _padX);
    private _ty = _padY + floor (_forEachIndex / _cols) * (_tileH + _padY);
    private _iconW = _iconH * pixelW / pixelH;
    [_body, [_tx, _ty, _tileW, _tileH], _line, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_body, [_tx + (_tileW - _iconW) / 2, _ty + _padY, _iconH], _texture, _ink] call EFUNC(tacpad,drawIcon);
    [_body, [_tx, _ty + 2 * _padY + _iconH, _tileW, _lineH], _label, _ink, TEXT_BODY, true, "center", false, "", true] call EFUNC(tacpad,drawText);
    if (_id isEqualTo _open) then {[_body, [_tx, _ty, _tileW, _tileH], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame)};
    private _hit = [_body, [_tx, _ty, _tileW, _tileH], {
        params ["_ctrl"];
        // Next frame: the press closes the menu, and with it this tile.
        [{_this call FUNC(press)}, [ctrlParent _ctrl, _ctrl getVariable [QGVAR(id), ""]]] call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(id), _id];
} forEach APPS;
