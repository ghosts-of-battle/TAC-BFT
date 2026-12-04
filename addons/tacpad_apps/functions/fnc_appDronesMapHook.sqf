#include "script_component.hpp"
/*
 * Author: YonV
 * Hangs the DRONES board's MAP tab on the host's map control - the drone layer
 * (FUNC(appDronesMapDraw), Draw) and its clicks (FUNC(appDronesMapClick),
 * MouseButtonDown). Once per control: the flag lives on the control, so a host
 * display that is rebuilt gets them again. Both do nothing unless DRONES is
 * the open app on its MAP tab.
 *
 * Arguments:
 * 0: The host's map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display displayCtrl IDC_HOST_MAP] call tacbft_tacpad_apps_fnc_appDronesMapHook
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map || {_map getVariable [QGVAR(dronesMapHung), false]}) exitWith {};
_map setVariable [QGVAR(dronesMapHung), true];

_map ctrlAddEventHandler ["Draw", {_this call FUNC(appDronesMapDraw)}];
_map ctrlAddEventHandler ["MouseButtonDown", {_this call FUNC(appDronesMapClick)}];
