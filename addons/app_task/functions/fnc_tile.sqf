#include "script_component.hpp"
/*
 * Author: YonV
 * The TASK tile: the tasking the aircraft is on and where it stands. NO TASKING with
 * none, and no tile outside an aircraft.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries, one [appId, kicker, qualifier, value, detail, state, icon] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_task_fnc_tile
 *
 * Public: No
 */

private _vehicle = [] call EFUNC(flight,aircraft);
if (isNull _vehicle) exitWith {[]};

([_vehicle] call EFUNC(flight,task)) params ["_row", "", "_count"];
if (_count isEqualTo 0) exitWith {[[TASK_APP, "TASK", "", "--", "NO TASKING", "rest", ""]]};

private _thread = _row get "threadId";
([_thread] call EFUNC(flight,taskBody)) params ["_card", "_values", "_messages", "_tasking"];
([_row, _messages, _tasking] call FUNC(stage)) params ["_word"];
([_vehicle, _thread, [_row, _card, _values] call EFUNC(flight,points)] call FUNC(steerText)) params ["_name", "_way"];
[[
    TASK_APP, "TASK", ["", format ["%1 OPEN", _count]] select (_count > 1),
    _word,
    [format ["%1  %2", _name, _way], toUpper (_row getOrDefault ["subject", ""])] select (_name isEqualTo ""),
    ["ok", "warn"] select ((_row getOrDefault ["status", ""]) in ["ISSUED", "RECEIPT"]),
    ""
]]
