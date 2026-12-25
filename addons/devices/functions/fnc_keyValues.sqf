#include "script_component.hpp"
/*
 * Author: YonV
 * What a device's app keys open, F1 first, as the player set them in SETTINGS >
 * KEYS: the tablets' F1-F8, the phone's F1-F4 or the side devices' F1-F4.
 *
 * Arguments:
 * 0: Walking-view slot (GVAR(overlayUp)), -1 for the tablet <NUMBER> (optional, default -1)
 *
 * Return Value:
 * App ids, or TOOL_KEY_PREFIX and a map tool's id <ARRAY> of <STRING>
 *
 * Example:
 * [0] call tacbft_devices_fnc_keyValues
 *
 * Public: No
 */

params [["_slot", -1, [0]]];

if (_slot < 0) exitWith {KEYS_TABLET};
private _class = [(GVAR(overlayUp) param [_slot, [""]]) # 0] call FUNC(deviceClass);
if (_class isEqualTo DEVICE_CLASS_PORTRAIT) exitWith {KEYS_SIDE};
KEYS_PHONE
