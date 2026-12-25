#include "script_component.hpp"
/*
 * Author: YonV
 * Redraws the MAP TOOLS panel on the next frame, after a press on one of its
 * cells - never inside the press: the redraw deletes the pressed button.
 * Raises the local event tacbft_tacpad_apps_toolsChanged first, so anything
 * else that draws the tools (the tablet's open flyout, tacbft_devices) redraws
 * with it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_tacpad_apps_fnc_toolsRefresh
 *
 * Public: No
 */

{
    [QGVAR(toolsChanged), []] call CBA_fnc_localEvent;
    ["tools"] call EFUNC(tacpad,rebuild);
} call CBA_fnc_execNextFrame;
