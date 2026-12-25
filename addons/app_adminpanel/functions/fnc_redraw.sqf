#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the panel again next frame, if it is still the open app. Called from
 * presses, so the press's own control is not deleted under it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_redraw
 *
 * Public: No
 */

[{
    if ([APP_ID] call EFUNC(tacpad,appAlive)) then {[APP_ID] call EFUNC(tacpad,openApp)};
}] call CBA_fnc_execNextFrame;
