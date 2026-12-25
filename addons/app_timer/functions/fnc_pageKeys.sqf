#include "script_component.hpp"
/*
 * Author: YonV
 * The walking TIMER page's own key (DESIGN_OS.md 7.1 / 7.3: "read-only, with
 * a stop / start"; tacbft_devices_pageKeys): Shift + UP starts or stops the
 * stopwatch, as the app's START / STOP does (FUNC(set) "toggle"). The page
 * itself is the TIMER tile drawn large.
 *
 * Arguments:
 * 0: Walking-view slot (unused: one stopwatch for both devices) <NUMBER>
 *
 * Return Value:
 * The page's keys, [[key, hint word, code], ...] <ARRAY>
 *
 * Example:
 * [0] call tacbft_app_timer_fnc_pageKeys
 *
 * Public: No
 */

([] call FUNC(state)) params ["", ["_running", false]];
[[PAGE_KEY_TOGGLE, [PAGE_WORD_START, PAGE_WORD_STOP] select _running, {["toggle"] call FUNC(set)}]]
