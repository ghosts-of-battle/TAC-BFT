#include "script_component.hpp"
/*
 * Author: YonV
 * Sets which edge of the screen the one BMS Flight Panel sits against, its
 * CBA setting tacbft_devices_sideEdge, written through CBA's setter so it
 * persists as Addon Options keeps it (tacbft_tacpad_apps_fnc_setSetting); one
 * the server or mission forces is left alone. It ticks at once, so a walking
 * view that is up moves without waiting for the next tick. Two flight panels
 * take both corners: their item says where the F keys are (FUNC(overlayKeysEdge)).
 *
 * Arguments:
 * 0: Edge - "left" or "right" <STRING>
 * 1: Walking device - PANEL_DEVICE <STRING> (optional, default: the device worn)
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * ["left"] call tacbft_devices_fnc_overlaySetEdge
 *
 * Public: Yes
 */

params [["_edge", "", [""]], ["_device", "", [""]]];

if !(_edge in EDGES) exitWith {false};

if (_device isEqualTo "") then {_device = [] call FUNC(overlayDevice)};

// The handhelds and the RDC have no edge, and a forced setting is not the player's.
if (_device isNotEqualTo PANEL_DEVICE || {[QGVAR(sideEdge)] call EFUNC(tacpad_apps,settingLocked)}) exitWith {false};

if (([_device] call FUNC(overlayEdge)) isNotEqualTo _edge) then {
    // No suite rebuild: the walking view is a title layer, not the tablet.
    [QGVAR(sideEdge), _edge, false] call EFUNC(tacpad_apps,setSetting);
};

[] call FUNC(overlayTick);

true
