#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a running charge may go on: the player is alive and still carries
 * a pack with a charge in it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Go on <BOOL>
 *
 * Example:
 * [] call tacbft_power_fnc_chargeHold
 *
 * Public: No
 */

!isNull player && {alive player} && {([] call FUNC(packCharges)) > 0}
