#include "script_component.hpp"
/*
 * Author: YonV
 * What the ATAK's buttons and panels are drawn for: the theme's colours (the
 * battle management system's SETTINGS > COLOUR) and the text and UI sizes. A
 * change of any of them redraws them (FUNC(walkTick), FUNC(screenTick)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [theme, text size, UI size] <ARRAY>
 *
 * Example:
 * [] call tacbft_atak_fnc_chromeKey
 *
 * Public: No
 */

[[] call EFUNC(tacpad,theme), EGVAR(tacpad,textScale), EGVAR(tacpad,uiScale)]
