#include "script_component.hpp"
/*
 * Author: YonV
 * Asks the tablet to draw the bar again (the devices addon listens for
 * QGVAR(barChanged) and redraws the DRAW flyout), next frame.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_draw_fnc_barRedraw
 *
 * Public: No
 */

{[QGVAR(barChanged), []] call CBA_fnc_localEvent} call CBA_fnc_execNextFrame;
