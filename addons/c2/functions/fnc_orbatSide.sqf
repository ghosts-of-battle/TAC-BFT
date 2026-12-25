#include "script_component.hpp"
/*
 * Author: YonV
 * The side the unit's ORBAT fights on (tacbft_groups_fnc_orbat), the side whose
 * board takes its rows from the ORBAT and its columns from the order. West
 * when the groups addon is not loaded - what the ORBAT itself answers when it
 * says nothing.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Side <SIDE>
 *
 * Example:
 * [] call tacbft_c2_fnc_orbatSide
 *
 * Public: No
 */

if (isNil QEFUNC(groups,orbat)) exitWith {west};
[([] call OPTFUNC(groups,orbat)) param [3, ""], west] call EFUNC(common,sideFromText)
