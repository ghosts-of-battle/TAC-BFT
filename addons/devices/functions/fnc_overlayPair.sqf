#include "script_component.hpp"
/*
 * Author: YonV
 * Two flight panels up as one device (BMS Flight Panels (Left) / (Right);
 * user, 2026-12-24: "the non-primary one is a map, and the one with the F keys
 * is an app"): the panel with the F keys (FUNC(overlayKeysEdge)) shows the
 * apps, the other the map. The radio rows split between them
 * (FUNC(pairRadioRows)); the keys are FUNC(sideKey)'s.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [app panel's slot, map panel's slot], [] when not two panels up <ARRAY>
 *
 * Example:
 * ([] call tacbft_devices_fnc_overlayPair) params ["_app", "_map"]
 *
 * Public: No
 */

if (count GVAR(overlayUp) < OVERLAY_SLOTS) exitWith {[]};
if ((GVAR(overlayUp) findIf {([_x # 0] call FUNC(deviceClass)) isNotEqualTo DEVICE_CLASS_PORTRAIT}) >= 0) exitWith {[]};
private _keys = [] call FUNC(overlayKeysEdge);
private _app = GVAR(overlayUp) findIf {(_x # 1) isEqualTo _keys};
private _map = GVAR(overlayUp) findIf {(_x # 1) isNotEqualTo _keys};
if (_app < 0 || _map < 0) exitWith {[]};
[_app, _map]
