#include "script_component.hpp"
/*
 * Author: YonV
 * A button of the map tools' panes (DROP MARK, RANGE LINE, MAP TOOLS): its
 * frame, filled when it is on; an icon at its left; its word, and over it a
 * second one when there are two. On a list host (HOST_LIST) a row: outlined,
 * thick when on, its words on one line in the ink, the icon in its colour.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Rectangle [x, y, w, h] <ARRAY>
 * 2: Word <STRING>
 * 3: On <BOOL>
 * 4: What a press does; the button's value is its QGVAR(quick) <CODE>
 * 5: Value <ANY> (optional, default "")
 * 6: Icon <STRING> (optional, default "": none, and the word is centred)
 * 7: Colour RGBA <ARRAY> (optional, default []: the ink)
 * 8: The word over it <STRING> (optional, default "")
 * 9: Icon's colour RGBA, [] for its own <ARRAY> (optional, default: the word's)
 *
 * Return Value:
 * The button <CONTROL>
 *
 * Example:
 * [_body, _rect, "CLEAR", false, {[] call tacbft_maptools_fnc_clear}] call tacbft_draw_fnc_panelButton
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [], [[]], 4], ["_word", "", [""]], ["_on", false, [false]], ["_code", {}, [{}]], ["_value", ""], ["_icon", "", [""]], ["_colour", [], [[]]], ["_over", "", [""]], "_iconColour"];

_rect params ["_bx", "_by", "_bw", "_bh"];
([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
private _solid = [_ground # 0, _ground # 1, _ground # 2, 1];
if (_colour isEqualTo []) then {_colour = _ink};
// A LIST HOST's row (HOST_LIST): never filled - a thin outline, the one that
// is on a thick one (layout A outlines the picked row); a word over the word
// goes in front of it on the one line.
private _list = HOST_LIST;
private _glyph = [[_colour, _solid] select _on, _ink] select _list;
if (_list) then {
    [_body, _rect, _solid] call EFUNC(tacpad,drawFill);
    [_body, _rect, [["line"] call EFUNC(tacpad,theme), _ink] select _on, [RULE_THIN, RULE_THICK] select _on] call EFUNC(tacpad,drawFrame);
    if (_over isNotEqualTo "") then {
        _word = trim format ["%1 %2", _over, _word];
        _over = "";
    };
} else {
    [_body, _rect, [_solid, _colour] select _on] call EFUNC(tacpad,drawFill);
    [_body, _rect, _colour, RULE_THICK] call EFUNC(tacpad,drawFrame);
};

private _wordX = _bx;
private _align = "center";
if (_icon isNotEqualTo "") then {
    private _iconH = QUICK_ICON_K * _bh;
    private _iconW = _iconH * pixelW / pixelH;
    private _inset = (_bh - _iconH) / 2;
    private _insetX = _inset * pixelW / pixelH;
    if (isNil "_iconColour") then {_iconColour = [_glyph, _colour] select _list};
    [_body, [_bx + _insetX, _by + _inset, _iconH], _icon, _iconColour] call EFUNC(tacpad,drawIcon);
    _wordX = _bx + _iconW + _insetX;
    _align = "left";
};
private _wordW = _bx + _bw - _wordX;
if (_over isEqualTo "") then {
    [_body, [_wordX, _by, _wordW, _bh], _word, _glyph, QUICK_TEXT, true, _align] call EFUNC(tacpad,drawText);
} else {
    [_body, [_wordX, _by, _wordW, _bh / 2], _over, _glyph, QUICK_TEXT, false, _align] call EFUNC(tacpad,drawText);
    [_body, [_wordX, _by + _bh / 2, _wordW, _bh / 2], _word, _glyph, QUICK_TEXT, true, _align] call EFUNC(tacpad,drawText);
};

private _btn = [_body, _rect, _code] call EFUNC(tacpad,drawHit);
_btn setVariable [QGVAR(quick), _value];
_btn
