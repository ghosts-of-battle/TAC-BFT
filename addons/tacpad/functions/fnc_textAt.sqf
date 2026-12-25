#include "script_component.hpp"
/*
 * Author: YonV
 * Sets a FUNC(drawText) line at another font height and centres the text
 * itself - not its box - on a height on the screen (user, 2026-12-24, the
 * ATAK: "The header and the battery percent are not in line with the rest of
 * the icons"). Later FUNC(retext) calls keep the height.
 *
 * Arguments:
 * 0: The line <CONTROL>
 * 1: Font height <NUMBER>
 * 2: Centre height, -1 for the line's own centre <NUMBER> (optional, default -1)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_ctrl, 0.02] call tacbft_tacpad_fnc_textAt
 *
 * Public: No
 */

params [["_ctrl", controlNull, [controlNull]], ["_fontH", 0, [0]], ["_mid", -1, [0]]];

if (isNull _ctrl || _fontH <= 0) exitWith {};
(ctrlPosition _ctrl) params ["_x", "_y", "_w", "_h"];
if (_mid < 0) then {_mid = _y + _h / 2};
private _said = _ctrl getVariable [QGVAR(said), [""]];
_ctrl ctrlSetFontHeight _fontH;
// Measured on a digit, the line's own text after.
_ctrl setVariable [QGVAR(markup), ""];
([_ctrl, TEXT_AT_SAMPLE] + (_said select [1])) call FUNC(retext);
private _textH = ctrlTextHeight _ctrl;
_ctrl setVariable [QGVAR(markup), ""];
([_ctrl] + _said) call FUNC(retext);
_ctrl ctrlSetPosition [_x, _mid - _textH / 2, _w, _textH];
_ctrl ctrlCommit 0;
