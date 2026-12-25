#include "script_component.hpp"
/*
 * Author: YonV
 * The raise key goes down. Down: the watch comes up, held. Kept: it goes, and
 * the release that follows is swallowed. A tap keeps it up, a hold is a look
 * (FUNC(keyUp)). Not checked against the vanilla watch's own timing
 * (docs/DESIGN_WATCH.md section 12).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [] call tacbft_wrist_fnc_keyDown
 *
 * Public: No
 */

if (GVAR(state) isEqualTo STATE_KEPT) exitWith {
    [] call FUNC(hide);
    GVAR(swallowUp) = true;
    true
};
if (GVAR(state) isEqualTo STATE_HELD) exitWith {true};
if !([] call FUNC(canShow)) exitWith {false};

GVAR(state) = STATE_HELD;
GVAR(downAt) = diag_tickTime;
[] call FUNC(show);
true
