#include "script_component.hpp"
/*
 * Author: YonV
 * Sets the words and colour of a line FUNC(drawText) made, in place: the same
 * type role, face, tracking and escaping, so a line updated on a tick reads
 * exactly as it did when it was drawn. FUNC(drawText) sets its text through
 * this, so there is one way a line is written.
 *
 * THE BOX DOES NOT MOVE. The control keeps the position and font height it was
 * drawn with - those come from the size, which a live screen keeps in its
 * change key - so only what it says and its colour change. A line already
 * saying this is left alone.
 *
 * Arguments:
 * 0: The line <CONTROL>
 * 1: Text <STRING>
 * 2: RGBA <ARRAY>
 * 3: The line's type role; all are one size (FUNC(textSize)) <NUMBER> (optional, default 1)
 * 4: Bold <BOOL> (optional, default false)
 * 5: Alignment - "left", "right" or "center" <STRING> (optional, default "left")
 * 6: Track the letters (TRACK_MAX_CHARS or fewer), and uppercase them <BOOL> (optional, default false)
 * 7: Font - "" for the label face, FONT_MONO for numbers <STRING> (optional, default "")
 * 8: Fit - a line wider than its box is set smaller until it fits <BOOL> (optional, default true)
 *
 * Return Value:
 * Changed <BOOL>
 *
 * Example:
 * [_ctrl, "12:04", _ink, TEXT_TITLE, true] call tacbft_tacpad_fnc_retext
 *
 * Public: No
 */

params [
    ["_ctrl", controlNull, [controlNull]],
    ["_text", "", [""]],
    ["_color", [0, 0, 0, 1], [[]]],
    ["_size", 1, [0]],
    ["_bold", false, [false]],
    ["_align", "left", [""]],
    ["_tracked", false, [false]],
    ["_font", "", [""]],
    ["_fit", true, [false]]
];

if (isNull _ctrl) exitWith {false};
// What was asked, for a button's own text colour (FUNC(drawHit)).
_ctrl setVariable [QGVAR(said), [_text, _color, _size, _bold, _align, _tracked, _font, _fit]];

// THE TWO TYPE ROLES (notes, 2026-10-30): words in the sans, numbers in the
// monospace; bold picks the bold cut of either.
private _face = switch (true) do {
    case (_font isEqualTo FONT_MONO): {[FONT_MONO, FONT_MONO_BOLD] select _bold};
    case (_font isNotEqualTo ""): {_font};
    default {[FONT_LABEL, FONT_LABEL_BOLD] select _bold};
};

// The one text size (FUNC(textSize)).
_size = [_size] call FUNC(textSize);

// Tracked is uppercase; only a short label is also spaced out (tablet review
// 2026-11-01, 2.3: "B A N S H E E 1 - 1 V A N I L L A" was a name drawn as a
// kicker). A longer line keeps its capitals and loses the spaces.
private _fontH = ctrlFontHeight _ctrl;
private _wide = (ctrlPosition _ctrl) select 2;
private _boxW = ((_wide - TEXT_SIDES) max (_wide * TEXT_FIT_BOX_K)) * TEXT_FIT_SPARE;
if (_tracked) then {
    _text = toUpper _text;
    if (count _text <= TRACK_MAX_CHARS) then {
        private _spaced = _text splitString "" joinString " ";
        // A fitted label that is too wide spaced out loses the spaces first.
        if (!_fit || {(_spaced getTextWidth [_face, _fontH * _size]) <= _boxW}) then {
            _text = _spaced;
        };
    };
};

// FITTED TO ITS BOX (user, 2026-12-04: "text overflowing to under the bottom of
// the tile, compress to fix"; 2026-12-13: "wraped text hidden"): the box is one
// line high, so whatever wraps is not seen. A label or a value that is too wide
// is set smaller by the ratio, never below TEXT_FIT_MIN_K; a sentence keeps the
// one text size. What is still too wide ends in TEXT_FIT_CUT.
if (_fit) then {
    private _textW = _text getTextWidth [_face, _fontH * _size];
    if (_textW <= _boxW || _boxW <= 0) exitWith {};
    private _k = (_boxW / _textW) max ([TEXT_FIT_MIN_K, 1] select (count _text > TEXT_FIT_LABEL_CHARS));
    _size = _size * _k;
    if (_textW * _k <= _boxW * TEXT_FIT_ROUND) exitWith {};
    _text = _text select [0, ceil (count _text * _boxW / (_textW * _k)) + 1];
    while {_text isNotEqualTo "" && {((_text + TEXT_FIT_CUT) getTextWidth [_face, _fontH * _size]) > _boxW}} do {
        _text = _text select [0, count _text - 1];
    };
    _text = _text + TEXT_FIT_CUT;
};

// After the tracking, so the spacing is applied to the glyphs the caller wrote
// rather than to the innards of an escape sequence.
_text = [_text] call FUNC(xmlSafe);

private _markup = format [
    "<t font='%1' size='%2' align='%3' color='%4'>%5</t>",
    _face,
    _size,
    _align,
    _color call BIS_fnc_colorRGBAtoHTML,
    _text
];
if (_markup isEqualTo (_ctrl getVariable [QGVAR(markup), ""])) exitWith {false};

_ctrl setVariable [QGVAR(markup), _markup];
_ctrl ctrlSetStructuredText parseText _markup;
true
