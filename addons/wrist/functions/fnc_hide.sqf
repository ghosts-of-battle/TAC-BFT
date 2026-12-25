#include "script_component.hpp"
/*
 * Author: YonV
 * Puts the watch away: the layer goes, the refresh stops
 * (docs/DESIGN_WATCH.md section 8, wristHide). Nothing runs while it is down.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_wrist_fnc_hide
 *
 * Public: No
 */

if (GVAR(pfh) >= 0) then {
    [GVAR(pfh)] call CBA_fnc_removePerFrameHandler;
    GVAR(pfh) = -1;
};
QGVAR(layer) cutText ["", "PLAIN", 0, true];
GVAR(ctrls) = createHashMap;
GVAR(content) = [];
GVAR(state) = STATE_DOWN;
GVAR(autoActive) = "";
GVAR(autoFrom) = "";
GVAR(diveSince) = -1;
GVAR(haloFrom) = -1;
