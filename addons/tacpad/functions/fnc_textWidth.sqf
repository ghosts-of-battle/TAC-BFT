#include "script_component.hpp"
/*
 * Author: YonV
 * How wide a box FUNC(drawText) needs for a line at the one text size, so the
 * line is neither set smaller nor cut: the words measured, and the control's
 * own side margins.
 *
 * Arguments:
 * 0: Text <STRING>
 * 1: Bold <BOOL> (optional, default false)
 *
 * Return Value:
 * Width <NUMBER>
 *
 * Example:
 * ["B URGENT-SURG", true] call tacbft_tacpad_fnc_textWidth
 *
 * Public: Yes
 */

params [["_text", "", [""]], ["_bold", false, [false]]];

(_text getTextWidth [[FONT_LABEL, FONT_LABEL_BOLD] select _bold, ([] call FUNC(fontH)) * ([1] call FUNC(textSize))]) * TEXT_WIDTH_SLACK + TEXT_SIDES
