#include "script_component.hpp"
/*
 * Author: YonV
 * RANGE CARD (docs/new/DESIGN_OS.md 7.0, O35): the small-arms range card of
 * the weapon in hand, on ACE's own solver (FUNC(card)):
 *
 *     WEAPON NAME
 *     AMMO   ZERO 300 M   MV 880 M/S   15 C
 *     RANGE M   ELEV MIL   WIND 4 M/S   LEAD 1 M/S
 *
 * The body scrolls (Up / Down).
 *
 * Arguments:
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["rangecard", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
([_display, APP_TITLE, APP_W, APP_H, true] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

([] call EFUNC(tacpad,theme)) params ["", "_ink", "_accent"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
(ctrlPosition _body) params ["", "", "_w"];
_w = _w - ([] call EFUNC(tacpad,scrollW));
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = ([TEXT_BODY] call EFUNC(tacpad,textH)) + 2 * _padY;
private _y = _padY;

private _card = [player] call FUNC(card);
if (_card isEqualTo []) exitWith {
    [_body, [_pad, _y, _w - 2 * _pad, _rowH], NO_WEAPON, _muted, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
};
_card params ["_gun", "_rows"];

[_body, [_pad, _y, _w - 2 * _pad, _rowH], toUpper (_gun get "name"), _ink, TEXT_TITLE, true, "left", false, "", true] call EFUNC(tacpad,drawText);
_y = _y + _rowH;
[_body, [_pad, _y, _w - 2 * _pad, _rowH], format [INFO_FORMAT, _gun get "ammo", round (_gun get "zero"), round (_gun get "mv"), CARD_TEMPERATURE],
    _muted, TEXT_LABEL, false, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
_y = _y + _rowH + _padY;

private _colW = (_w - 2 * _pad) / count COLUMNS;
{
    [_body, [_pad + _forEachIndex * _colW, _y, _colW, _rowH], _x, _muted, TEXT_LABEL, true, "right", true] call EFUNC(tacpad,drawText);
} forEach COLUMNS;
_y = _y + _rowH;
if (_rows isEqualTo []) exitWith {
    [_body, [_pad, _y, _w - 2 * _pad, _rowH], NO_ROWS, _muted, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
};
{
    _x params ["_range", "_elevation", "_windage", "_lead"];
    private _rowY = _y + _forEachIndex * _rowH;
    {
        [_body, [_pad + _forEachIndex * _colW, _rowY, _colW, _rowH], _x, [_ink, _accent] select (_forEachIndex isEqualTo 0), TEXT_BODY, false, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
    } forEach [str _range, _elevation, _windage, _lead];
} forEach _rows;
