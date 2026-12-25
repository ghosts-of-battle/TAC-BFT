#include "script_component.hpp"
/*
 * Author: YonV
 * Whether this player may read a group's tracks: it is on his side and its
 * tracker is on. Your own group always passes. A logged-in admin in god view
 * reads every group.
 *
 * FUNC(groupMarks) asks it too.
 *
 * Arguments:
 * 0: Group <GROUP>
 * 1: God view (optional, default false) <BOOL>
 *
 * Return Value:
 * May read <BOOL>
 *
 * Example:
 * [group _unit] call tacbft_bft_fnc_canRead
 *
 * Public: No
 */

params [["_group", grpNull, [grpNull]], ["_godView", false, [false]]];

if (isNull _group) exitWith {false};
if (_godView) exitWith {true};

private _playerGroup = group ACE_player;
if (_group isEqualTo _playerGroup) exitWith {true};
side _group isEqualTo side _playerGroup && {_group getVariable [QGVAR(visible), GVAR(autoEnable) > 0]}
