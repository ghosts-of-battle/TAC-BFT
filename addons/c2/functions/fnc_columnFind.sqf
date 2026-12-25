#include "script_component.hpp"
/*
 * Author: YonV
 * The board column a MOVE TO or HOLD AT names in its Measure line: the column
 * key itself, the column's name ("PL BLUE", FUNC(columnName)), or the
 * measure's bare name ("BLUE"), any case. Given the squad, its own picks
 * (FUNC(squadKeys)) are what it looks in.
 *
 * Arguments:
 * 0: Board <HASHMAP>
 * 1: What the order says <STRING>
 * 2: Squad name <STRING> (optional, default "": the columns' own keys)
 *
 * Return Value:
 * Column key, "" for none <STRING>
 *
 * Example:
 * [_board, "PL BLUE", "Alpha 1-1"] call tacbft_c2_fnc_columnFind
 *
 * Public: No
 */

params [["_board", createHashMap, [createHashMap]], ["_text", "", [""]], ["_squad", "", [""]]];

private _wanted = toUpper trim _text;
if (_wanted isEqualTo "") exitWith {""};
private _keys = [_board getOrDefault ["columns", []], [_board, _squad] call FUNC(squadKeys)] select (_squad isNotEqualTo "");
private _columns = _keys select {_x isNotEqualTo ""};
private _at = _columns findIf {
    (toUpper _x) isEqualTo _wanted
    || {([_x] call FUNC(columnName)) isEqualTo _wanted}
    || {(([_x] call FUNC(measureGet)) getOrDefault ["name", ""]) isEqualTo _wanted}
};
_columns param [_at, ""]
