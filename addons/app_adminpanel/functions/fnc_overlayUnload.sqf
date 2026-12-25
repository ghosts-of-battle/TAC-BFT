#include "script_component.hpp"
/*
 * Author: YonV
 * The overlay screen closes: the message box is gone.
 *
 * Arguments:
 * 0: The screen <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_adminpanel_fnc_overlayUnload
 *
 * Public: No
 */

uiNamespace setVariable [QGVAR(overlay), displayNull];
uiNamespace setVariable [QGVAR(groups), []];
GVAR(overlayWhat) = "";
