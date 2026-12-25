#include "script_component.hpp"
/*
 * Author: YonV
 * Left and right: the previous or next screen in the cycle
 * (docs/DESIGN_WATCH.md section 8, wristCycle). A screen picked by hand ends
 * an auto screen's hand-back.
 *
 * Arguments:
 * 0: Step, -1 or 1 <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [1] call tacbft_wrist_fnc_cycle
 *
 * Public: No
 */

params [["_step", 1, [0]]];

private _screens = [] call FUNC(screens);
private _at = (_screens find GVAR(screen)) max 0;
private _count = count _screens;
GVAR(autoActive) = "";
GVAR(autoFrom) = "";
[_screens select ((_at + _step + _count) % _count)] call FUNC(setScreen);
true
