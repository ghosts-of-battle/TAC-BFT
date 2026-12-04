#include "script_component.hpp"
/*
 * Author: YonV
 * Client: redraws, next frame, whichever app the EW tabs are drawn on - TAC//EW
 * itself or the JAMMING app (tacbft_tacpad_apps), which draws CONTROL,
 * SPECTRUM and INTERCEPT on its own frame. For a press that changes only what
 * the screen shows (a lock, a filter, a picked track), not the slice.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_ew_fnc_appRedraw
 *
 * Public: No
 */

{[uiNamespace getVariable [QEGVAR(tacpad,appCurrent), APP_ID]] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
