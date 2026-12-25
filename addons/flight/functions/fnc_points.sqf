#include "script_component.hpp"
/*
 * Author: YonV
 * The points a tasking names, in the card's own order: IP, target, egress, or the
 * pickup and the landing zone. The thread's own point while its lines are not here.
 *
 * Arguments:
 * 0: The tasking's index row (FUNC(task)) <HASHMAP>
 * 1: Card id (FUNC(taskBody)) <STRING>
 * 2: Its values (FUNC(taskBody)) <HASHMAP>
 *
 * Return Value:
 * [name, position] pairs <ARRAY>
 *
 * Example:
 * [_row, _card, _values] call tacbft_flight_fnc_points
 *
 * Public: Yes
 */

params [["_row", createHashMap, [createHashMap]], ["_card", "", [""]], ["_values", createHashMap, [createHashMap]]];

private _out = [];
{
    _x params ["", "", "_label", "_fields"];
    {
        if ((_x get "type") isNotEqualTo "grid") then {continue};
        private _value = _values getOrDefault [_x get "key", ""];
        private _pos = if (_value isEqualTypeAny [[], ""]) then {[_value] call EFUNC(messaging,fieldPos)} else {[]};
        if (_pos isNotEqualTo []) then {_out pushBack [_label, _pos]};
    } forEach _fields;
} forEach (([_card] call EFUNC(messaging,template)) getOrDefault ["lines", []]);

private _anchor = _row getOrDefault ["anchorPos", []];
if (_out isEqualTo [] && {count _anchor >= 2}) then {_out pushBack [toUpper (_row getOrDefault ["subject", ""]), _anchor]};
_out
