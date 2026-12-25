#include "script_component.hpp"
/*
 * Author: YonV
 * The mouse moving with a part of the nav route held (FUNC(navDown)): its point
 * follows; the line held gets a new point there first, while the route has room
 * for one. A unit's point that is dragged becomes a fixed one.
 *
 * Arguments:
 * Map MouseMoving: [control, x, y] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseMoving", {_this call tacbft_draw_fnc_navMove}]
 *
 * Public: No
 */

params ["_map", "_mx", "_my"];

if (GVAR(navGrab) isEqualTo []) exitWith {};
// The press became a held one: the radial menu has it.
if ([] call EFUNC(tacpad,radialBusy)) exitWith {GVAR(navGrab) = []};
GVAR(navGrab) params ["_index", "_isLine", "_press"];
private _at = _map ctrlMapScreenToWorld [_mx, _my];
_at = [_at # 0, _at # 1];
private _dragged = uiNamespace getVariable [QGVAR(navDragged), false];
if (!_dragged && {_at distance2D _press < NAV_DRAG_PX * ([_map] call FUNC(mapScale))}) exitWith {};

private _route = +GVAR(navRoute);
if (!_dragged && _isLine) then {
    if (count _route >= NAV_POINTS_MAX) exitWith {GVAR(navGrab) = []};
    _route insert [_index, [_at]];
    GVAR(navGrab) = [_index, false, _press];
};
if (GVAR(navGrab) isEqualTo [] || {_index >= count _route}) exitWith {GVAR(navGrab) = []};
uiNamespace setVariable [QGVAR(navDragged), true];
_route set [_index, _at];
// Without the pane's redraw, which waits for the release (FUNC(navUp)).
GVAR(navRoute) = _route;
GVAR(navTo) = _route # 0;
