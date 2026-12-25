#include "script_component.hpp"
/*
 * Author: YonV
 * TASK's page on the phone, the side devices and the flying panels
 * (tacbft_devices_fnc_overlayPage): where the tasking stands, the way to the point
 * steered to, the time on target and the card's lines.
 *
 * Arguments:
 * 0: The tile (unused) <ARRAY>
 * 1: Lines the page has room for <NUMBER>
 * 2: Slot (unused) <NUMBER>
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 *
 * Return Value:
 * Lines of structured text <ARRAY>
 *
 * Example:
 * [_tile, 12, 0, _ink, _dim] call tacbft_app_task_fnc_pageView
 *
 * Public: No
 */

params ["", ["_room", 1, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]]];

private _vehicle = [] call EFUNC(flight,aircraft);
if (isNull _vehicle) exitWith {[]};

([_vehicle] call EFUNC(flight,task)) params ["_row", "", "_count"];
if (_count isEqualTo 0) exitWith {["TASK", "NO TASKING", [], _room, _ink, _dim] call EFUNC(flight,viewLines)};

private _thread = _row get "threadId";
([_thread] call EFUNC(flight,taskBody)) params ["_card", "_values", "_messages", "_tasking"];
([_row, _messages, _tasking] call FUNC(stage)) params ["_word", "_colour"];
([_vehicle, _thread, [_row, _card, _values] call EFUNC(flight,points)] call FUNC(steerText)) params ["_name", "_way"];
private _rows = [["", _word, _colour]];
if (_name isNotEqualTo "") then {_rows pushBack [_name, _way]};
private _tot = [_values, _tasking] call FUNC(tot);
if (_tot isNotEqualTo "") then {_rows pushBack ["TOT", _tot]};
{_rows pushBack [_x # 0, _x # 1]} forEach ([_card, _values] call FUNC(lines));

["TASK", ["", format ["%1 OPEN", _count]] select (_count > 1), _rows, _room, _ink, _dim] call EFUNC(flight,viewLines)
