#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a unit is in a squad, by the squad's name (the group id, any case).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Squad name <STRING>
 *
 * Return Value:
 * A member <BOOL>
 *
 * Example:
 * [player, "TACBFT 1-1"] call tacbft_c2_fnc_isMember
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_squad", "", [""]]];

!isNull _unit && _squad isNotEqualTo "" && {(toUpper groupId group _unit) isEqualTo toUpper _squad}
