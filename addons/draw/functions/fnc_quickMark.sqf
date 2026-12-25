#include "script_component.hpp"
/*
 * Author: YonV
 * One of the player's eight marks (the settings mark1 to mark8), ready to draw
 * and to drop.
 *
 * Arguments:
 * 0: Mark, 1 to QUICK_MARKS <NUMBER>
 *
 * Return Value:
 * [side's name ("" for a point), name, colour id, CfgMarkers class] <ARRAY>
 *
 * Example:
 * [1] call tacbft_draw_fnc_quickMark
 *
 * Public: No
 */

params [["_mark", 1, [0]]];

private _value = missionNamespace getVariable [format ["%1%2", QGVAR(mark), _mark], QUICK_MARK_1];
(_value splitString ":") params [["_side", ""], ["_type", ""]];
if (_side isEqualTo QUICK_POINT) exitWith {
    (QUICK_POINTS param [QUICK_POINTS findIf {(_x # 0) isEqualTo _type}, QUICK_POINTS # 0]) params ["_class", "_name", "_colour"];
    ["", _name, _colour, _class]
};
(SIDES param [SIDES findIf {(_x # 0) isEqualTo _side}, SIDES # 0]) params ["_colour", "_sideName"];
(UNIT_TYPES param [UNIT_TYPES findIf {(_x # 0) isEqualTo _type}, UNIT_TYPES # 0]) params ["_id", "_name"];
[_sideName, _name, _colour, [_id, _colour] call FUNC(unitIcon)]
