#include "script_component.hpp"
/*
 * Author: YonV
 * F2: pin the screen shown. Pinned, no screen comes up by itself until F2 is
 * pressed again (docs/DESIGN_WATCH.md section 4).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [] call tacbft_wrist_fnc_pin
 *
 * Public: No
 */

GVAR(pinned) = !GVAR(pinned);
if (GVAR(pinned)) then {
    GVAR(autoActive) = "";
    GVAR(autoFrom) = "";
};
[] call FUNC(render);
true
