#include "script_component.hpp"
/*
 * Author: YonV
 * The first letter of a group's CfgMarkers class (b_inf, o_inf, n_inf): by its
 * side, or the one shape the server set for every group (markerShape).
 *
 * Arguments:
 * 0: Group <GROUP>
 *
 * Return Value:
 * "b", "o" or "n" <STRING>
 *
 * Example:
 * [group player] call tacbft_bft_fnc_groupAffil
 *
 * Public: No
 */

params [["_group", grpNull, [grpNull]]];

if (GVAR(markerShape) isNotEqualTo SHAPE_BY_SIDE) exitWith {GVAR(markerShape)};

switch (side _group) do {
    case east: {AFFIL_HOSTILE};
    case independent: {AFFIL_NEUTRAL};
    default {AFFIL_FRIENDLY};
}
