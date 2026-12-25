#include "script_component.hpp"
/*
 * Author: YonV
 * Hangs the panel's draw and press on the host's map, once per map. Both do
 * nothing unless the panel is the open app.
 *
 * Arguments:
 * 0: The host display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_adminpanel_fnc_mapHooks
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

private _map = _display displayCtrl IDC_HOST_MAP;
if (isNull _map || {_map getVariable [QGVAR(hooked), false]}) exitWith {};
_map setVariable [QGVAR(hooked), true];
_map ctrlAddEventHandler ["Draw", {_this call FUNC(mapDraw)}];
_map ctrlAddEventHandler ["MouseButtonClick", {_this call FUNC(mapClick)}];
