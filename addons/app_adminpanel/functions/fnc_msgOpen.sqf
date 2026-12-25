#include "script_component.hpp"
/*
 * Author: YonV
 * Shift + Pause: the message box, for any player. An admin with the panel open
 * goes to its MESSAGES page instead.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Taken <BOOL>
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_msgOpen
 *
 * Public: No
 */

if ([APP_ID] call EFUNC(tacpad,appAlive)) exitWith {
    uiNamespace setVariable [QGVAR(page), "messages"];
    GVAR(unread) = 0;
    [] call FUNC(redraw);
    true
};
if (!isNull (uiNamespace getVariable [QGVAR(overlay), displayNull])) exitWith {true};
GVAR(overlayWhat) = OVERLAY_MESSAGES;
createDialog QGVAR(overlay);
true
