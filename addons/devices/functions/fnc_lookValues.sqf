#include "script_component.hpp"
/*
 * Author: YonV
 * The apps the LEFT and RIGHT keys show while held on a walking-view
 * device (FUNC(lookStart)), the player's: the phone's set or the side devices'.
 *
 * Arguments:
 * 0: Walking-view slot (GVAR(overlayUp)) <NUMBER>
 *
 * Return Value:
 * App ids in the order of LOOK_KEYS, "" for none <ARRAY>
 *
 * Example:
 * [0] call tacbft_devices_fnc_lookValues
 *
 * Public: No
 */

params [["_slot", 0, [0]]];

private _class = [(GVAR(overlayUp) param [_slot, [""]]) # 0] call FUNC(deviceClass);
[LOOKS_PHONE, LOOKS_SIDE] select (_class isEqualTo DEVICE_CLASS_PORTRAIT)
