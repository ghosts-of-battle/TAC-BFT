#include "script_component.hpp"
/*
 * Author: YonV
 * A device key pressed while the walking view's hint is up closes it for good
 * (FUNC(tipSmall)) and does nothing else.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * A hint was up <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_tipSmallClose
 *
 * Public: No
 */

if (GVAR(tipSmallId) isEqualTo "" || {isNull (uiNamespace getVariable [OVERLAY_DISPLAY_VARS select 0, displayNull])}) exitWith {false};
[false] call FUNC(tipClose);
true
