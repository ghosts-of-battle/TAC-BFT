#include "script_component.hpp"
/*
 * Author: YonV
 * The group of a squad on the board: the side's group with that group id
 * (the framework names its groups after the ORBAT, any case).
 *
 * Arguments:
 * 0: Side <SIDE>
 * 1: Squad name <STRING>
 *
 * Return Value:
 * Group, grpNull for none <GROUP>
 *
 * Example:
 * [west, "TACBFT 1-1"] call tacbft_c2_fnc_squadGroup
 *
 * Public: No
 */

params [["_side", sideUnknown, [sideUnknown]], ["_squad", "", [""]]];

private _name = toUpper _squad;
private _at = allGroups findIf {side _x isEqualTo _side && {(toUpper groupId _x) isEqualTo _name}};
if (_at < 0) exitWith {grpNull};
allGroups select _at
