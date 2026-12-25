#include "script_component.hpp"
/*
 * Author: YonV
 * Which walking-view device the player carries, if any.
 *
 * THE ITEM IS THE SWITCH. The walking view is up while one of the devices is
 * carried (FUNC(overlayItem)) and comes down the moment it is not, so a man
 * who drops his handheld loses his map. The flight items walk as the phone or
 * as the flight panels' PANEL_DEVICE (DEVICE_ITEM_BASE); FUNC(overlayDevices)
 * reads the item for the frames.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * "phone", "rdc", PANEL_DEVICE, or "" <STRING>
 *
 * Example:
 * private _device = [] call tacbft_devices_fnc_overlayDevice
 *
 * Public: Yes
 */

(createHashMapFromArray DEVICE_ITEM_BASE) getOrDefault [[] call FUNC(overlayItem), ""]
