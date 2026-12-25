#include "script_component.hpp"
/*
 * Author: YonV
 * Where a tasking stands: the thread's state, or the last word of the attack run
 * said in it since the tasking - IN, CLEARED HOT, ABORT, BDA. Set by the thread, not by
 * the crew.
 *
 * Arguments:
 * 0: The tasking's index row (tacbft_flight_fnc_task) <HASHMAP>
 * 1: The thread's messages (tacbft_flight_fnc_taskBody) <ARRAY of HASHMAPs>
 * 2: The tasking message <HASHMAP>
 *
 * Return Value:
 * 0: Word <STRING>
 * 1: RGBA <ARRAY>
 *
 * Example:
 * ([_row, _messages, _tasking] call tacbft_app_task_fnc_stage) params ["_word", "_colour"]
 *
 * Public: No
 */

params [["_row", createHashMap, [createHashMap]], ["_messages", [], [[]]], ["_tasking", createHashMap, [createHashMap]]];

private _run = STAGES_RUN;
private _from = _tasking getOrDefault ["seq", 0];
private _said = [];
{
    if ((_x getOrDefault ["seq", 0]) <= _from) then {continue};
    private _id = _x getOrDefault ["templateId", ""];
    private _at = _run findIf {(_x # 0) isEqualTo _id};
    if (_at >= 0) then {_said = _run select _at};
} forEach _messages;

if (_said isEqualTo []) then {
    private _states = STAGES_STATE;
    private _status = _row getOrDefault ["status", ""];
    _said = _states select ((_states findIf {(_x # 0) isEqualTo _status}) max 0);
};
[_said # 1, _said # 2]
