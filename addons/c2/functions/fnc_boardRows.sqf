#include "script_component.hpp"
/*
 * Author: YonV
 * A side's board rows (TAC-BFT docs/DESIGN_C2_APP.md, Grid): the first
 * BOARD_ROWS squads in the ORBAT's order, aircraft included, for the ORBAT's
 * side (tacbft_groups_fnc_orbat). A side with no ORBAT - or the ORBAT's side
 * in a mission with none - takes its groups that have a player in them,
 * by name.
 *
 * Arguments:
 * 0: Side <SIDE>
 *
 * Return Value:
 * Squad names <ARRAY of STRINGs>
 *
 * Example:
 * [west] call tacbft_c2_fnc_boardRows
 *
 * Public: No
 */

params [["_side", sideUnknown, [sideUnknown]]];

private _names = [];
if (!isNil QEFUNC(groups,orbat) && {_side isEqualTo ([] call FUNC(orbatSide))}) then {
    _names = ((([] call OPTFUNC(groups,orbat)) param [0, []]) apply {_x param [0, ""]}) select {_x isEqualType "" && _x isNotEqualTo ""};
};
if (_names isEqualTo []) then {
    private _groups = allGroups select {side _x isEqualTo _side && {(units _x findIf {isPlayer _x}) > -1}};
    _names = _groups apply {groupId _x};
    _names sort true;
};
_names select [0, BOARD_ROWS]
