#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the carried ATAK's battery is flat (tacbft_power_fnc_flat on its
 * item). False without the power addon, so a missing one never keeps the
 * screen down.
 *
 * Arguments:
 * 0: Frame class, as FUNC(carried) gives it <STRING>
 * 1: Say so on screen when flat <BOOL> (optional, default false)
 *
 * Return Value:
 * Flat <BOOL>
 *
 * Example:
 * [[] call tacbft_atak_fnc_carried, true] call tacbft_atak_fnc_flat
 *
 * Public: No
 */

params [["_frame", "", [""]], ["_say", false, [false]]];

if (isNil QEFUNC(power,flat)) exitWith {false};
private _at = ATAK_ITEMS findIf {(_x # 1) isEqualTo _frame};
if (_at < 0) exitWith {false};
[format ["%1_%2", QUOTE(ADDON), (ATAK_ITEMS select _at) # 0], _say] call EFUNC(power,flat)
