#include "script_component.hpp"
/*
 * Author: YonV
 * Adds one of the player's range and bearing lines (step 7). His own, on his
 * map only, gone with the mission. At most RB_MAX: the oldest goes.
 *
 * Arguments:
 * 0: First end: a unit or a point <OBJECT, ARRAY>
 * 1: Second end: a unit or a point <OBJECT, ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, _pos] call tacbft_draw_fnc_rbAdd
 *
 * Public: Yes
 */

params [["_a", [], [objNull, []]], ["_b", [], [objNull, []]]];

if (([_a] call FUNC(rbPos)) isEqualTo [] || {([_b] call FUNC(rbPos)) isEqualTo []}) exitWith {};
private _lines = missionNamespace getVariable [QGVAR(rbLines), []];
_lines pushBack [_a, _b];
if (count _lines > RB_MAX) then {_lines deleteAt 0};
GVAR(rbLines) = _lines;
[] call FUNC(barRedraw);
