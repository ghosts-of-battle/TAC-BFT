#include "script_component.hpp"
/*
 * Author: YonV
 * One of the watch's own keys while it is up (XEH_postInit, WRIST_KEYS). It
 * used to borrow the device keys F1-F4 / left / right, which took the net
 * chips away while the watch was up (user, 2026-12-05: "the buttons
 * conflict"); the device keys are never the watch's now.
 *
 * Option, pin, backlight, previous and next screen.
 *
 * Arguments:
 * 0: Key: KEY_F1 option, KEY_F2 pin, KEY_F4 backlight, KEY_LEFT / KEY_RIGHT
 *    previous / next screen <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [4] call tacbft_wrist_fnc_button
 *
 * Public: Yes
 */

params [["_index", -1, [0]]];

if (GVAR(state) isEqualTo STATE_DOWN) exitWith {false};

switch (_index) do {
    case KEY_F1: {[] call FUNC(option)};
    case KEY_F2: {[] call FUNC(pin)};
    case KEY_F4: {
        GVAR(lightFlip) = !GVAR(lightFlip);
        [] call FUNC(render);
        true
    };
    case KEY_LEFT: {[-1] call FUNC(cycle)};
    case KEY_RIGHT: {[1] call FUNC(cycle)};
    default {false};
}
