#include "script_component.hpp"
/*
 * Author: YonV
 * Places a control on the watch screen in the mockup's units: the screen's
 * bounding square is -100..100 on both axes (DESIGN_WATCH_MOCKUPS.html), so
 * the shapes and text sit where the mockup draws them at any size setting.
 *
 * Arguments:
 * 0: Control <CONTROL>
 * 1: Box [x, y, w, h] in screen units <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_ctrl, [-5, -100, 10, 9]] call tacbft_wrist_fnc_place
 *
 * Public: No
 */

params [["_ctrl", controlNull, [controlNull]], ["_box", [0, 0, 0, 0], [[]], 4]];

if (isNull _ctrl) exitWith {};

GVAR(geom) params ["_cx", "_cy", "_uw", "_uh"];
_box params ["_x", "_y", "_w", "_h"];
_ctrl ctrlSetPosition [_cx + _x * _uw, _cy + _y * _uh, _w * _uw, _h * _uh];
_ctrl ctrlCommit 0;
