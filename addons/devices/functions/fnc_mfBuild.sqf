#include "script_component.hpp"
/*
 * Author: YonV
 * Builds everything that floats over the tablet's map, after the shell's panels
 * so it lies on top: the crosshair, the large tablets' zoom, the open tool's pane and the hint
 * card. Called again on a scheme or type size change (FUNC(tabletTick)).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_devices_fnc_mfBuild
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])}) exitWith {};

[_display] call FUNC(mfTop);
[_display] call FUNC(mfLayer);
[_display, _display getVariable [QGVAR(mfFlyout), ""]] call FUNC(mfFlyout);
[_display] call FUNC(tipShow);
