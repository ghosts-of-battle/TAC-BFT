#include "script_component.hpp"
/*
 * Author: YonV
 * What the nav line's colours can be (the settings navActive and navRest), for
 * Addon Options and SETTINGS > MARKS.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * 0: Colours, hex <ARRAY of STRING>
 * 1: Their names <ARRAY of STRING>
 *
 * Example:
 * ([] call tacbft_draw_fnc_navColours) params ["_values", "_names"]
 *
 * Public: No
 */

private _colours = NAV_COLOURS;
[_colours apply {_x # 0}, _colours apply {_x # 1}]
