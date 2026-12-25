#include "script_component.hpp"
/*
 * Author: YonV
 * A tasking's lines as they stand: the last tasking card in its thread with the
 * changes sent since (tacbft_messaging_fnc_currentOrder). A thread this machine
 * has not read yet is asked for, and is empty until it comes.
 *
 * Arguments:
 * 0: Thread id <STRING>
 *
 * Return Value:
 * 0: Card id, "" while it is not here <STRING>
 * 1: Its values, field key to value <HASHMAP>
 * 2: The thread's messages <ARRAY of HASHMAPs>
 * 3: The tasking message <HASHMAP>
 *
 * Example:
 * (["T0007"] call tacbft_flight_fnc_taskBody) params ["_card", "_values", "_messages"]
 *
 * Public: Yes
 */

params [["_thread", "", [""]]];
if (_thread isEqualTo "") exitWith {["", createHashMap, [], createHashMap]};

private _messages = (EGVAR(messaging,cache) getOrDefault [_thread, []]) param [1, []];
if (_messages isEqualTo []) exitWith {
    if (CBA_missionTime - (GVAR(fetched) getOrDefault [_thread, -FETCH_EVERY]) >= FETCH_EVERY) then {
        GVAR(fetched) set [_thread, CBA_missionTime];
        [player, _thread] remoteExecCall [QEFUNC(messaging,srvRequestThread), SERVER_OWNER];
    };
    ["", createHashMap, [], createHashMap]
};

([_messages] call EFUNC(messaging,currentOrder)) params ["_card", "_payload", "_tasking"];
[_card, createHashMapFromArray _payload, _messages, _tasking]
