#include "script_component.hpp"
/*
 * Author: YonV
 * The net a SELECT NET / MUTE NET key names, or a chip pressed on the tablet:
 * key N is net button N (FUNC(netButtons)), the chips numbered 1-8 straight.
 *
 * Arguments:
 * 0: Key number, 1-based <NUMBER>
 *
 * Return Value:
 * The button's entry (FUNC(netEntries)), [] for none <ARRAY>
 *
 * Example:
 * private _entry = [2] call tacbft_devices_fnc_netChip
 *
 * Public: No
 */

params [["_number", 0, [0]]];

if (_number < 1) exitWith {[]};
([] call FUNC(netButtons)) params ["_buttons"];
_buttons param [_number - 1, []]
