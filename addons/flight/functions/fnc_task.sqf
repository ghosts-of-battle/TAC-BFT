#include "script_component.hpp"
/*
 * Author: YonV
 * The tasking the aircraft is on: the one the player picked in TASK while it is
 * open, else the newest.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * 0: Its index row, empty for none <HASHMAP>
 * 1: Which of the open ones it is, from 1 <NUMBER>
 * 2: How many are open <NUMBER>
 *
 * Example:
 * ([_vehicle] call tacbft_flight_fnc_task) params ["_row", "_at", "_count"]
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];

private _rows = [_vehicle] call FUNC(tasks);
if (_rows isEqualTo []) exitWith {[createHashMap, 0, 0]};
private _at = (_rows findIf {(_x get "threadId") isEqualTo GVAR(taskPick)}) max 0;
[_rows select _at, _at + 1, count _rows]
