#include "script_component.hpp"
/*
 * Author: YonV
 * Draws whichever message box is open again: the panel's MESSAGES page or the
 * player's own box.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_msgRedraw
 *
 * Public: No
 */

[] call FUNC(redraw);
if (GVAR(overlayWhat) isEqualTo OVERLAY_MESSAGES) then {
    [{[uiNamespace getVariable [QGVAR(overlay), displayNull]] call FUNC(msgBox)}] call CBA_fnc_execNextFrame;
};
