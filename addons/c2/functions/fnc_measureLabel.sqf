#include "script_component.hpp"
/*
 * Author: YonV
 * A measure's label: the type's short word and the name ("PL BLUE"), with the
 * altitude band when it has one ("ROZ HAWK 0-300"). A name that already says
 * the short word ("LZ EAGLE", "NOMA LZ7") is the label as it is (user,
 * 2026-12-13: "ccp ccp7 and lz lz7 seem redundant"). A plain drawing's label is
 * its own text.
 *
 * Arguments:
 * 0: Measure <HASHMAP>
 *
 * Return Value:
 * Label <STRING>
 *
 * Example:
 * [_measure] call tacbft_c2_fnc_measureLabel
 *
 * Public: No
 */

params [["_measure", createHashMap, [createHashMap]]];

private _type = _measure getOrDefault ["type", ""];
private _name = _measure getOrDefault ["name", ""];
if (_type isEqualTo "") exitWith {_name};
private _props = [_type] call EFUNC(bft,measureType);
private _short = toUpper (_props getOrDefault ["short", _type]);
// The short word on its own, or with its number: "LZ", "LZ7" - not "PLUTO".
private _said = _short isEqualTo "" || {((toUpper _name) splitString " ") findIf {
    (_x find _short) isEqualTo 0 && {((toArray (_x select [count _short])) findIf {_x < CHAR_0 || _x > CHAR_9}) < 0}
} > -1};
private _label = [format ["%1 %2", _short, _name], _name] select _said;
(_measure getOrDefault ["alt", []]) params [["_floor", -1, [0]], ["_ceiling", -1, [0]]];
if (_ceiling < 0) exitWith {_label};
format ["%1 %2-%3", _label, round _floor, round _ceiling]
