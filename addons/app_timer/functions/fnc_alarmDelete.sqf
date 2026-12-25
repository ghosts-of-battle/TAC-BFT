#include "script_component.hpp"
/*
 * Author: YonV
 * Takes an armed alarm off the list before it rings (the roster's DEL key).
 * The wait FUNC(alarmAdd) set finds it gone and does nothing.
 *
 * Arguments:
 * 0: Alarm id <NUMBER>
 *
 * Return Value:
 * Deleted <BOOL>
 *
 * Example:
 * [3] call tacbft_app_timer_fnc_alarmDelete
 *
 * Public: No
 */

params [["_id", -1, [0]]];

private _i = GVAR(alarms) findIf {(_x select 0) isEqualTo _id};
if (_i < 0) exitWith {false};
GVAR(alarms) deleteAt _i;
true
