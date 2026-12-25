#include "script_component.hpp"
/*
 * Author: YonV
 * The server puts a JUMP light out when its aircraft is gone, on the ground or
 * has no player aboard (FUNC(srvLight)), every JUMP_TICK s.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_jump_fnc_srvTick
 *
 * Public: No
 */

if (GVAR(lit) isEqualTo []) exitWith {};
GVAR(lit) = GVAR(lit) select {
    private _keep = alive _x && {!isTouchingGround _x} && {((crew _x) findIf {isPlayer _x}) >= 0};
    if (!_keep && {!isNull _x}) then {_x setVariable [QGVAR(light), LIGHT_OFF, true]};
    _keep
};
