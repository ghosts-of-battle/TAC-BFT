#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the map while NAV's pane is up: what is under it can be dragged
 * (user, 2026-12-13: "add ability to shape the line") - a point of the route,
 * or the line itself, which bends at a new point there. Nothing moves until
 * the mouse does (FUNC(navMove)), so a plain press is still a press.
 *
 * Arguments:
 * Map MouseButtonDown: [control, button, x, y] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonDown", {_this call tacbft_draw_fnc_navDown}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my"];

uiNamespace setVariable [QGVAR(navDragged), false];
GVAR(navGrab) = [];
if (_button isNotEqualTo MOUSE_LEFT || {!((ctrlParent _map) getVariable [QGVAR(navUp), false])} || {GVAR(navRoute) isEqualTo []}) exitWith {};

private _press = _map ctrlMapScreenToWorld [_mx, _my];
_press = [_press # 0, _press # 1];
private _reach = HIT_PX * ([_map] call FUNC(mapScale));
private _points = GVAR(navRoute) apply {[_x] call FUNC(rbPos)};

private _at = _points findIf {_x isNotEqualTo [] && {_x distance2D _press <= _reach}};
if (_at > -1) exitWith {GVAR(navGrab) = [_at, false, _press]};

private _from = getPosASL (call CBA_fnc_currentUnit);
_from = [_from # 0, _from # 1];
{
    if (_x isEqualTo []) then {continue};
    private _leg = _x vectorDiff _from;
    private _length = vectorMagnitude _leg;
    if (_length > 0) then {
        // The press along the leg and beside it.
        private _rel = _press vectorDiff _from;
        private _along = ((_rel vectorDotProduct _leg) / _length) max 0 min _length;
        if ((_from vectorAdd (_leg vectorMultiply (_along / _length))) distance2D _press <= _reach) exitWith {
            GVAR(navGrab) = [_forEachIndex, true, _press];
        };
    };
    if (GVAR(navGrab) isNotEqualTo []) exitWith {};
    _from = _x;
} forEach _points;
