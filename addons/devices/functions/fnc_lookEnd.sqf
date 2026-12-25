#include "script_component.hpp"
/*
 * Author: YonV
 * The release of a quick look's key (FUNC(lookStart)): the device goes back to
 * the map. Another key's release, or a press that was no quick look - a yes /
 * no, the RADIO app's cursor - does nothing.
 *
 * Arguments:
 * 0: Key index <NUMBER>
 *
 * Return Value:
 * Ended <BOOL>
 *
 * Example:
 * [4] call tacbft_devices_fnc_lookEnd
 *
 * Public: No
 */

params [["_index", -1, [0]]];

if ((GVAR(look) param [0, -1]) isNotEqualTo _index) exitWith {false};
// The slot it started on: the device may have been put away under the key.
[GVAR(look) # 1, PAGE_MAP] call FUNC(overlayPageSet)
