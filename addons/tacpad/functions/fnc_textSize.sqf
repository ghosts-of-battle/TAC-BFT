#include "script_component.hpp"
/*
 * Author: YonV
 * The size a type role is drawn at, against FUNC(fontH): always 1 (user,
 * 2026-12-13: "set one font size for the whole ui on all devices"). A title or
 * a value stands out by its bold cut and its place, not by its size.
 * FUNC(drawText), FUNC(retext) and FUNC(textH) all ask here, so a cell sized
 * for its text cannot disagree with the text drawn in it.
 *
 * Arguments:
 * 0: The role, TEXT_LABEL to TEXT_DISPLAY <NUMBER>
 *
 * Return Value:
 * Size to draw at <NUMBER>
 *
 * Example:
 * [TEXT_BODY] call tacbft_tacpad_fnc_textSize
 *
 * Public: Yes
 */

TEXT_ONE
