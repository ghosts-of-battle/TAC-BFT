#include "script_component.hpp"
/*
 * Author: YonV
 * The slow tick: group marks and the squad's member list. Mission time is cut
 * into slots of updateDelay seconds and each slot is drawn once. Mission time is
 * the same on every machine, so every map steps together.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_groupTick
 *
 * Public: No
 */

if (isNull ACE_player) exitWith {};

private _slot = floor (CBA_missionTime / (GVAR(updateDelay) max GROUP_UPDATE_MIN));
if (_slot isEqualTo GVAR(groupSlot)) exitWith {};
GVAR(groupSlot) = _slot;

[] call FUNC(groupMarks);
[] call FUNC(memberTick);
