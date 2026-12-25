#include "script_component.hpp"
/*
 * Author: YonV
 * CANCEL: drops what is drawn, or leaves a changed item as it was, and puts
 * the bar back to MARKER.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_draw_fnc_barCancel
 *
 * Public: No
 */

[] call FUNC(barReset);
[] call FUNC(barRedraw);
