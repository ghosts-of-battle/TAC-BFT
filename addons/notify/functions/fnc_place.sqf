#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Function: tacbft_notify_fnc_place

Description:
    Puts one slot's three controls - panel, colour bar and text - on a given row
    and sizes its type. Both FUNC(show) and FUNC(tick) need this: one to place a
    new notification, the other to slide the survivors down when a gap opens.
    Having it in one place is what stops the two drifting apart.

    Nothing is committed here. The caller decides whether the move is instant
    (a new notification appearing) or animated (the stack closing up).

Parameters:
    _display : DISPLAY - the notification layer.
    _slot    : NUMBER  - which pre-built slot.
    _row     : NUMBER  - 0-based position in the stack.
    _lines   : NUMBER  - its height in font heights (FUNC(layout)).
    _above   : ARRAY   - the rows above's heights (FUNC(layout)).

Returns:
    ARRAY - the three control handles, in paint order; empty when the row
    does not fit the carried device's screen.

Author:
    TAC-BFT
---------------------------------------------------------------------------- */
params ["_display", "_slot", "_row", ["_lines", ROW_LINES], ["_above", []]];

private _pos = [_row, _lines, _above] call FUNC(layout);
// A row past the bottom of the carried device's screen is not moved (FUNC(layout)).
if (_pos isEqualTo []) exitWith {[]};
_pos params ["_x", "_y", "_w", "_h", "_fh"];

private _panel = _display displayCtrl IDC_SLOT(_slot);
private _bar   = _display displayCtrl IDC_BAR(_slot);
private _txt   = _display displayCtrl IDC_TEXT(_slot);

// The bar and the insets are proportional to the type as well, so the whole row
// scales as one piece rather than a big label in a thin frame.
private _barW = _fh * 0.22;
private _insetX = _fh * 0.4;
private _insetY = _fh * TEXT_INSET_Y;

_panel ctrlSetPosition [_x, _y, _w, _h];
_bar   ctrlSetPosition [_x, _y, _barW, _h];
_txt   ctrlSetPosition [
    _x + _barW + _insetX, _y + _insetY,
    _w - _barW - _insetX * 2, _h - _insetY * 2
];
_txt ctrlSetFontHeight _fh;

[_panel, _bar, _txt]
