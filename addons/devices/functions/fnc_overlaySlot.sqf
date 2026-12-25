#include "script_component.hpp"
/*
 * Author: YonV
 * The walking-view slot the device keys work (GVAR(overlayUp)): the one device
 * up, or of two the one with the F keys (FUNC(overlayKeysEdge)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Slot, -1 for none <NUMBER>
 *
 * Example:
 * private _slot = [] call tacbft_devices_fnc_overlaySlot
 *
 * Public: No
 */

if (GVAR(overlayUp) isEqualTo []) exitWith {-1};
if (count GVAR(overlayUp) < OVERLAY_SLOTS) exitWith {0};
private _side = [] call FUNC(overlayKeysEdge);
GVAR(overlayUp) findIf {(_x # 1) isEqualTo _side}
