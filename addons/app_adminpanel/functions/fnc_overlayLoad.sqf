#include "script_component.hpp"
/*
 * Author: YonV
 * The overlay screen opens: the player's message box to the admins.
 *
 * Arguments:
 * 0: The screen <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_adminpanel_fnc_overlayLoad
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

uiNamespace setVariable [QGVAR(overlay), _display];
GVAR(unread) = 0;
[_display] call FUNC(msgBox);
