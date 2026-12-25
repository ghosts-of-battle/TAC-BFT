#include "script_component.hpp"
/*
 * Author: YonV
 * Switches the watch to a screen (docs/DESIGN_WATCH.md section 8,
 * wristSetScreen). A screen not in the cycle now falls back to the first that
 * is. A screen chosen by hand is remembered for "Opening screen: last used".
 *
 * Arguments:
 * 0: Screen id <STRING>
 * 1: Chosen by hand (optional, default true) <BOOL>
 *
 * Return Value:
 * The screen shown <STRING>
 *
 * Example:
 * ["squad"] call tacbft_wrist_fnc_setScreen
 *
 * Public: No
 */

params [["_screen", SCREEN_TIME, [""]], ["_byHand", true, [false]]];

private _screens = [] call FUNC(screens);
if !(_screen in _screens) then {_screen = _screens select 0};

GVAR(screen) = _screen;
if (_byHand) then {GVAR(lastScreen) = _screen};
if (_screen isEqualTo SCREEN_DIVE && GVAR(diveSince) < 0) then {GVAR(diveSince) = CBA_missionTime};

[] call FUNC(render);
_screen
