#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the radial menu is open, or opened or closed a moment ago - so the
 * release of the press that opened it, or of the press that closed it, is not
 * also taken as a tap on the map (a track's menu, an app's close).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Busy <BOOL>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_radialBusy
 *
 * Public: Yes
 */

!isNull (uiNamespace getVariable [QGVAR(radial), controlNull]) || {diag_tickTime - GVAR(radialChanged) < RADIAL_SETTLE_S}
