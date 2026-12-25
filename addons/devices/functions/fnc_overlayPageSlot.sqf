#include "script_component.hpp"
/*
 * Author: YonV
 * The slot whose page a key works: with two panels up, the app panel
 * (FUNC(overlayPair)); otherwise the slot of the device with the keys
 * (FUNC(overlaySlot)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Slot, -1 for none <NUMBER>
 *
 * Example:
 * [] call tacbft_devices_fnc_overlayPageSlot
 *
 * Public: No
 */

private _pair = [] call FUNC(overlayPair);
if (_pair isNotEqualTo []) exitWith {_pair # 0};
[] call FUNC(overlaySlot)
