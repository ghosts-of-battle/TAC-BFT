#include "script_component.hpp"
/*
 * Author: YonV
 * Starts BFT on this machine, once: the ticks, the leader's menu and the buddy
 * action. The player's group is switched on now and again whenever he changes
 * group or body, because the switch belongs to the group (FUNC(autoEnable)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_start
 *
 * Public: No
 */

if (!hasInterface || GVAR(started)) exitWith {};
GVAR(started) = true;

[] call FUNC(autoEnable);
{
    [_x, {[] call FUNC(autoEnable)}] call CBA_fnc_addPlayerEventHandler;
} forEach ["group", "unit"];

[LINKFUNC(trackTick), TRACK_TICK] call CBA_fnc_addPerFrameHandler;
[LINKFUNC(groupTick), GROUP_TICK] call CBA_fnc_addPerFrameHandler;

[] call FUNC(leaderMenu);
[] call FUNC(buddyAdd);
