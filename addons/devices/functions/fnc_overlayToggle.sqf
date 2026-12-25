#include "script_component.hpp"
/*
 * Author: YonV
 * The key, and the tablet's SETTINGS > PHONE row: hides the walking view,
 * or shows it again. A side device comes back on the edge it was last on
 * (FUNC(overlaySetEdge)). The choice is kept in the profile
 * (FUNC(overlaySetShown)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Now shown <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_overlayToggle
 *
 * Public: Yes
 */

[!GVAR(overlayShown)] call FUNC(overlaySetShown);

// Shown with a flat battery, the view stays down (FUNC(overlayTick)): say why.
if (GVAR(overlayShown) && {!isNil QEFUNC(power,flat)} && {!([] call FUNC(overlayFlying))}) then {
    [QUOTE(ADDON) + "_" + ([] call FUNC(overlayItem)), true] call OPTFUNC(power,flat);
};

[] call FUNC(overlayTick);

GVAR(overlayShown)
