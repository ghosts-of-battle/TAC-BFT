#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK screen's design px in UI units, across and down: the design is
 * DESIGN_W px across whatever the screen's size, and a design px is the same
 * number of real pixels both ways, so a round button is round. A portrait
 * screen is DESIGN_PORTRAIT_W px across.
 *
 * Arguments:
 * 0: Screen rectangle [x, y, w, h] <ARRAY>
 *
 * Return Value:
 * [across, down] <ARRAY>
 *
 * Example:
 * ([_screenPos] call tacbft_atak_fnc_unit) params ["_ux", "_uy"]
 *
 * Public: No
 */

params [["_rect", [0, 0, 0, 0], [[]], 4]];

// A screen taller than wide (a panel's, FUNC(bmsOpen)) is the design stood on
// its end: its width is the design's height (DESIGN_PORTRAIT_W).
private _designW = [DESIGN_W, DESIGN_PORTRAIT_W] select ((_rect # 3) / pixelH > (_rect # 2) / pixelW);
private _px = ((_rect # 2) / pixelW) / _designW;
[_px * pixelW, _px * pixelH]
