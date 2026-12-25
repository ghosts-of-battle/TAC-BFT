#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a device's battery is flat: the gate the devices ask before a
 * screen comes up. False when batteries are off or the class has none, so a
 * missing or switched-off power addon never keeps a screen down.
 *
 * Arguments:
 * 0: Device item class <STRING>
 * 1: Say so on screen when flat <BOOL> (optional, default false)
 *
 * Return Value:
 * Flat <BOOL>
 *
 * Example:
 * ["tacbft_devices_tablet", true] call tacbft_power_fnc_flat
 *
 * Public: Yes
 */

params [["_class", "", [""]], ["_note", false, [false]]];

if (_class isEqualTo "") exitWith {false};
private _level = [_class] call FUNC(level);
private _flat = _level isNotEqualTo LEVEL_NONE && _level <= LEVEL_FLAT;
if (_flat && _note) then {
    [NOTE_TITLE, format [NOTE_FLAT, [_class] call FUNC(name)]] call EFUNC(notify,notify);
};
_flat
