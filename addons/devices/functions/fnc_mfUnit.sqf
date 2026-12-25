#include "script_component.hpp"
/*
 * Author: YonV
 * One design unit of the open tablet's 1600 x 1000 screen, across and down,
 * in screen coordinates - the device bar spans the whole screen.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 *
 * Return Value:
 * [unit across, unit down] <ARRAY>
 *
 * Example:
 * ([_display] call tacbft_devices_fnc_mfUnit) params ["_uw", "_uh"]
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

(((_display getVariable [QGVAR(rows), createHashMap]) getOrDefault ["bar", [0, 0, TABLET_DESIGN_W, TABLET_ROW_BAR]])) params ["", "", "_w", "_h"];
[_w / TABLET_DESIGN_W, _h / TABLET_ROW_BAR]
