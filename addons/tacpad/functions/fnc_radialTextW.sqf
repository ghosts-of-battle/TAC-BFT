#include "script_component.hpp"
/*
 * Author: YonV
 * How wide a radial line's box must be for its words to stand at the one text
 * size, neither set smaller nor cut nor wrapped (user, 2026-12-24: "there's
 * some wrap text, so I don't know what it's saying"): the words measured in
 * their face, with the room FUNC(retext) keeps spare and the control's own side
 * margins. The tapped-point box (FUNC(radialOpen)) and the choices beside a
 * segment (FUNC(radialSub)) are sized by it.
 *
 * Arguments:
 * 0: Text <STRING>
 * 1: Bold <BOOL> (optional, default false)
 * 2: Font - "" for the label face, FONT_MONO for a value <STRING> (optional, default "")
 *
 * Return Value:
 * Width, screen units <NUMBER>
 *
 * Example:
 * ["GRID 0123 4567", false, FONT_MONO] call tacbft_tacpad_fnc_radialTextW
 *
 * Public: No
 */

params [["_text", "", [""]], ["_bold", false, [false]], ["_font", "", [""]]];

private _face = [[FONT_LABEL, FONT_LABEL_BOLD], [FONT_MONO, FONT_MONO_BOLD]] select (_font isEqualTo FONT_MONO) select _bold;
private _fontH = ([] call FUNC(fontH)) * ([RADIAL_TEXT] call FUNC(textSize));
(_text getTextWidth [_face, _fontH]) * TEXT_WIDTH_SLACK / TEXT_FIT_SPARE + TEXT_SIDES
