#include "script_component.hpp"
/*
 * Author: YonV
 * Takes one player's subscribed nets (FUNC(subscribe)). Server only. The whole
 * list each time, so a lost call is put right by the next one; kept by Steam
 * ID, so a respawn or a new body keeps them. FUNC(srvMembers) reads it.
 *
 * Arguments:
 * 0: The player <OBJECT>
 * 1: Net names <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, ["FIRES"]] remoteExecCall ["tacbft_messaging_fnc_srvSubs", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_nets", [], [[]]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {};

GVAR(subs) set [getPlayerUID _unit, (_nets select {_x isEqualType ""}) apply {toUpper trim _x}];
