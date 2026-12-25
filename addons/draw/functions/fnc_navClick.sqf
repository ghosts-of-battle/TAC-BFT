#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the map while NAV's ADD POINTS is on (FUNC(navPanel)): the point,
 * or the unit of the track pressed, goes on the end of the route. Not the
 * release of a drag (FUNC(navMove)).
 *
 * Arguments (MouseButtonClick event):
 * 0: The map <CONTROL>
 * 1: Button <NUMBER>
 * 2: x <NUMBER>
 * 3: y <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonClick", {_this call tacbft_draw_fnc_navClick}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my"];

if (!(uiNamespace getVariable [QGVAR(navArm), false]) || _button isNotEqualTo MOUSE_LEFT || {!((ctrlParent _map) getVariable [QGVAR(navUp), false])}) exitWith {};
if (uiNamespace getVariable [QGVAR(navDragged), false] || {[] call EFUNC(tacpad,radialBusy)}) exitWith {};
[[_map, [_mx, _my]] call FUNC(rbEnd)] call FUNC(navAdd);
