#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's target provider for drawings (tacbft_tacpad_fnc_registerRadial,
 * docs/new/PLAN_ATAK_STYLE.md step 2): the drawing under the press, shown or
 * not editable by the player alike. A measure is a drawing with a C2 function.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The press, in screen coordinates <ARRAY>
 * 2: The press on the map [x, y] <ARRAY>
 *
 * Return Value:
 * Target <HASHMAP>: kind "draw", target (the item), title, lines, at (its first
 * point, for the tapped-point box); empty for none
 *
 * Example:
 * [_map, [_mx, _my], _pos] call tacbft_draw_fnc_radialTarget
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_screen", [0, 0], [[]]]];

private _item = [_map, _screen, false] call FUNC(hit);
if (count _item isEqualTo 0) exitWith {createHashMap};

private _tag = _item getOrDefault ["tag", ""];
private _text = _item getOrDefault ["text", ""];
private _kind = _item getOrDefault ["kind", ""];
private _title = [[_kind, _tag] select (_tag isNotEqualTo ""), _text] select (_text isNotEqualTo "");
private _points = _item getOrDefault ["points", []];
private _lines = [];
if (_points isNotEqualTo []) then {_lines pushBack format ["GRID %1", mapGridPosition (_points # 0)]};
if (_tag isNotEqualTo "" && _text isNotEqualTo "") then {_lines pushBack format ["C2 %1", toUpper _tag]};
_lines pushBack format ["%1  %2", toUpper _kind, toUpper (_item getOrDefault ["channel", ""])];

createHashMapFromArray [
    ["kind", RADIAL_KIND_DRAW],
    ["target", _item],
    ["title", _title],
    ["lines", _lines],
    ["at", (_points param [0, []]) select [0, 2]]
]
