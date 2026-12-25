#include "script_component.hpp"
/*
 * Author: YonV
 * Writes one line of screen text where the mockup sets it: x, the baseline
 * and the size in the mockup's units, the font and the colour. An empty text
 * hides the line.
 *
 * Fitted (the default), the line's box ends where the screen circle does at
 * that height, so text is kept inside the screen (section 3b). Whether the
 * engine cuts text at the box edge is not checked in game.
 *
 * Arguments:
 * 0: Text control (tacbft_wrist_textC, textL or textR) <CONTROL>
 * 1: Text <STRING>
 * 2: Spec [x, baseline y, size, font, alpha, anchor] <ARRAY>
 * 3: RGB or RGBA; the spec's alpha is multiplied in <ARRAY>
 * 4: Fit the box to the screen circle (optional, default true) <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_ctrl, "15:44", [0, -8, 44, "EtelkaMonospaceProBold", 1, "C"], _ink] call tacbft_wrist_fnc_text
 *
 * Public: No
 */

params [
    ["_ctrl", controlNull, [controlNull]],
    ["_text", "", [""]],
    ["_spec", [], [[]]],
    ["_rgba", [1, 1, 1, 1], [[]]],
    ["_fit", true, [false]]
];

if (isNull _ctrl) exitWith {};
if (_text isEqualTo "" || {_spec isEqualTo []}) exitWith {_ctrl ctrlShow false};

_spec params ["_tx", "_ty", "_size", "_font", ["_alpha", 1], ["_anchor", ANCHOR_CENTRE]];
GVAR(geom) params ["", "", "", "_uh"];

// Half the circle's width at the line's edge farthest from the centre.
private _top = _ty - _size * TEXT_ASCENT;
private _far = (abs _top) max (abs (_top + _size));
private _half = [TEXT_BOX_W, sqrt (((TEXT_R ^ 2) - (_far ^ 2)) max 0)] select _fit;

private _span = switch (_anchor) do {
    case ANCHOR_LEFT: {[_tx, _tx + (TEXT_BOX_W min (_half - _tx))]};
    case ANCHOR_RIGHT: {[_tx - (TEXT_BOX_W min (_half + _tx)), _tx]};
    default {
        private _reach = (TEXT_BOX_W / 2) min (_half - abs _tx);
        [_tx - _reach, _tx + _reach]
    };
};
_span params ["_left", "_right"];

_ctrl ctrlSetText _text;
_ctrl ctrlSetFont _font;
_ctrl ctrlSetFontHeight (_size * _uh);
_ctrl ctrlSetTextColor [_rgba select 0, _rgba select 1, _rgba select 2, (_rgba param [3, 1]) * _alpha];
[_ctrl, [_left, _top, (_right - _left) max 0, _size]] call FUNC(place);
_ctrl ctrlShow true;
