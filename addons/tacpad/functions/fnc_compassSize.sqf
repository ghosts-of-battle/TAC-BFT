#include "script_component.hpp"
/*
 * Author: YonV
 * The north arrow's size (FUNC(compass)): a square COMPASS_TEXT_K text lines
 * tall.
 *
 * Arguments:
 * 0: Line height, -1 for the one text size <NUMBER> (optional, default -1)
 *
 * Return Value:
 * [width, height] in UI units <ARRAY>
 *
 * Example:
 * ([] call tacbft_tacpad_fnc_compassSize) params ["_w", "_h"]
 *
 * Public: No
 */

params [["_lineH", -1, [0]]];

if (_lineH <= 0) then {_lineH = [TEXT_BODY] call FUNC(textH)};
private _h = COMPASS_TEXT_K * _lineH;
[_h * pixelW / pixelH, _h]
