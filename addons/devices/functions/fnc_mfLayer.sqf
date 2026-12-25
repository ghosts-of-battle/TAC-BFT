#include "script_component.hpp"
/*
 * Author: YonV
 * The layer drop-down on MAP FIRST's map (tacbft_draw_fnc_layerDrop; user,
 * 2026-12-24, on the vehicle tablet: "There needs to be a drop down on screen
 * to pick your layer"): right of the crosshair (FUNC(mfTop)), at its top.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_devices_fnc_mfLayer
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])} || {isNil QEFUNC(draw,layerDrop)}) exitWith {};
([_display] call FUNC(mfUnit)) params ["_uw", "_uh"];
((_display getVariable [QGVAR(rows), createHashMap]) getOrDefault ["map", [0, 0, 0, 0]]) params ["_mx", "_my"];
[_display, [_mx + (2 * MF_EDGE_U + MF_CENTRE_U) * _uw + (_display getVariable [QGVAR(mfCompassW), 0]), _my + MF_EDGE_U * _uh]] call EFUNC(draw,layerDrop);
