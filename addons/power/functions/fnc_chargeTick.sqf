#include "script_component.hpp"
/*
 * Author: YonV
 * The timed charge without ACE, every CHARGE_TICK seconds: stopped when it
 * may not go on (FUNC(chargeHold)) or the player moved off, done at Charge
 * time.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_power_fnc_chargeTick
 *
 * Public: No
 */

GVAR(chargeStart) params [["_started", 0, [0]], ["_at", [0, 0, 0], [[]], 3]];

if (!([] call FUNC(chargeHold)) || {(getPosASL player) distance _at > CHARGE_MOVE_M}) exitWith {
    [false] call FUNC(chargeEnd);
};
if (CBA_missionTime - _started >= GVAR(chargeTime)) then {
    [true] call FUNC(chargeEnd);
};
