#include "script_component.hpp"
/*
 * Author: YonV
 * The raise key comes up. After a tap the watch stays up (kept); after a hold
 * it goes. The release after the press that put it away does nothing.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [] call tacbft_wrist_fnc_keyUp
 *
 * Public: No
 */

if (GVAR(swallowUp)) exitWith {
    GVAR(swallowUp) = false;
    true
};
if (GVAR(state) isNotEqualTo STATE_HELD) exitWith {false};

if (diag_tickTime - GVAR(downAt) < WRIST_TAP_S) then {
    GVAR(state) = STATE_KEPT;
} else {
    [] call FUNC(hide);
};
true
