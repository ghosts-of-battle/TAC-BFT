#include "script_component.hpp"
/*
 * Author: YonV
 * Picks one: the right pane turns to him, the map moves to him, and his FPS is
 * asked for.
 *
 * Arguments:
 * 0: The man, vehicle or leader picked <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_unit] call tacbft_app_adminpanel_fnc_pick
 *
 * Public: No
 */

params [["_target", objNull, [objNull]]];

if (isNull _target) exitWith {};
GVAR(target) = _target;
GVAR(fpsAsked) = -1;
uiNamespace setVariable [QGVAR(page), ""];
[getPosVisual _target] call FUNC(centre);
[] call FUNC(redraw);
