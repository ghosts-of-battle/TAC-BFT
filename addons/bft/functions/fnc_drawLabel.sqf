#include "script_component.hpp"
/*
 * Author: YonV
 * One map label of the BFT (user, 2026-12-24: "cleaner, crisper"): the one
 * text size (tacbft_tacpad_fnc_fontH), one font, a thin dark outline, and a
 * faint dark strip behind it so it reads on any map - satellite, forest, or a
 * map mod's colours. Beside an icon it starts half the icon's width off the
 * point, on the side its alignment names, as drawIcon's own label did.
 *
 * Not checked in game: the strip's width, estimated from the letters, against
 * the drawn text, and drawIcon's text size in the same units as a control's
 * font height.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Where, world position <ARRAY>
 * 2: Text <STRING>
 * 3: Colour RGBA <ARRAY>
 * 4: Alignment: "right" (after the point), "left" (before it) or "center" <STRING> (optional, default "right")
 * 5: The icon's size beside it, px; 0 for none <NUMBER> (optional, default 0)
 * 6: The dark strip behind the text <BOOL> (optional, default true)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _pos, "1-1", _colour, "right", 24] call tacbft_bft_fnc_drawLabel
 *
 * Public: No
 */

params ["_map", "_pos", ["_text", "", [""]], "_colour", ["_align", "right", [""]], ["_iconPx", 0, [0]], ["_strip", true, [true]]];

if (_text isEqualTo "") exitWith {};

// Never under LABEL_SIZE_MIN (user, 2026-12-24, the vehicle tablet: "the font
// is so small I can't read it"): the shell's size shrinks with a tablet's fill.
private _size = if (isNil QEFUNC(tacpad,fontH)) then {LABEL_SIZE_ALONE} else {([] call EFUNC(tacpad,fontH)) max LABEL_SIZE_MIN};
// The text's width, estimated from its letters: a condensed letter is about
// LABEL_CHAR_K of the text height, turned from height units into width units.
private _toX = pixelW / pixelH;
private _w = ((count _text) * LABEL_CHAR_K + 2 * LABEL_PAD_K) * _size * _toX;
private _h = _size * LABEL_STRIP_K;
private _gap = (_iconPx / 2) * pixelW;

(_map ctrlMapWorldToScreen _pos) params ["_sx", "_sy"];
private _left = switch (_align) do {
    case "left": {_sx - _gap - _w};
    case "center": {_sx - _w / 2};
    default {_sx + _gap};
};
private _a = _map ctrlMapScreenToWorld [_left, _sy - _h / 2];
private _b = _map ctrlMapScreenToWorld [_left + _w, _sy + _h / 2];
private _centre = [((_a select 0) + (_b select 0)) / 2, ((_a select 1) + (_b select 1)) / 2];
private _back = +LABEL_BACK_RGBA;
_back set [3, (_back select 3) * (_colour param [3, 1])];
if (_strip) then {_map drawRectangle [_centre, abs ((_b select 0) - (_a select 0)) / 2, abs ((_b select 1) - (_a select 1)) / 2, 0, _back, LABEL_FILL]};

_map drawIcon [TRACK_BLANK, _colour, _map ctrlMapScreenToWorld [_left + _w / 2, _sy], 0, 0, 0, _text, LABEL_OUTLINE, _size, LABEL_FONT, "center"];
