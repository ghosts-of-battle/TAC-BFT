#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Function: tacbft_notify_fnc_layout

Description:
    Screen rectangle for a stack row, honouring the corner, width and text size
    settings. Row 0 is always the one nearest the chosen corner; on a bottom
    corner the stack therefore grows upward.

    ON THE CARRIED DEVICE (user, 2026-12-24: "put the notification system on
    whatever device they have"). While the walking view of a phone or a side
    device is up, the stack stands inside that device's screen, from its top
    down, the screen's width less an inset; a row that would pass the
    screen's bottom is not given (FUNC(show) queues it). The devices addon
    publishes the screen as tacbft_devices_notifyRect; with none up, the
    corner as before.

    Row height comes from the font height rather than the other way round, so
    turning the text up makes the notification taller instead of squeezing two
    lines into a box that was sized for smaller type.

Parameters:
    _row   : NUMBER - 0-based position in the stack.
    _lines : NUMBER - its height in font heights (default ROW_LINES); a card
             is as tall as its text (FUNC(show); user, 2026-12-24: "the
             message doesn't fit in the card. It cut the text off").
    _above : ARRAY  - the rows above's heights in font heights (default: the
             stack's, GVAR(slots)).

Returns:
    ARRAY - [x, y, w, h, fontHeight]; empty when the row does not fit the
    device's screen

Author:
    TAC-BFT
---------------------------------------------------------------------------- */
params ["_row", ["_lines", ROW_LINES], ["_above", []]];

private _fh = FONT_BASE * GVAR(fontSize) * safeZoneH;
private _w = GVAR(width) * safeZoneW;
private _h = _fh * _lines;
private _gap = _fh * ROW_GAP;
if (_above isEqualTo [] && _row > 0) then {_above = (GVAR(slots) select [0, _row]) apply {_x param [2, ROW_LINES]}};
private _offset = 0;
{_offset = _offset + _x * _fh + _gap} forEach _above;
private _pad = 0.02 * safeZoneW;

private _rect = missionNamespace getVariable [QEGVAR(devices,notifyRect), []];
if (_rect isEqualTypeArray [0, 0, 0, 0]) exitWith {
    _rect params ["_sx", "_sy", "_sw", "_sh"];
    private _inset = _fh * DEVICE_INSET;
    private _y = _sy + _inset + _offset;
    if (_row > 0 && {_y + _h > _sy + _sh}) exitWith {[]};
    [_sx + _inset, _y, _sw - _inset * 2, _h, _fh]
};

private _corner = GVAR(corner);
private _left = _corner in [0, 2];
private _top = _corner in [0, 1];

private _x = if (_left) then { safeZoneX + _pad } else { safeZoneX + safeZoneW - _pad - _w };
private _y = if (_top) then {
    safeZoneY + 0.08 * safeZoneH + _offset
} else {
    safeZoneY + safeZoneH - 0.08 * safeZoneH - _h - _offset
};

[_x, _y, _w, _h, _fh]
