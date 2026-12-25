#include "script_component.hpp"
/*
 * Author: YonV
 * Does the device own its keys outright? Yes: every device keybind answers
 * true even when it had nothing to do, and calls this after every press, so
 * the engine's own F1-F10 action - selecting squad members, the command menu -
 * never stays (user, 2026-11-08: "we do not need to select team members no ai
 * its all players"; 2026-12-24: "whatever keybinds we put in should override
 * whatever's in the game"): the next frame closes the command menu and drops
 * any man the press selected.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Owned <BOOL>
 *
 * Example:
 * [0] call tacbft_devices_fnc_overlayButton; [] call tacbft_devices_fnc_keyOwned
 *
 * Public: Yes
 */

[{
    showCommandingMenu "";
    private _unit = call CBA_fnc_currentUnit;
    {_unit groupSelectUnit [_x, false]} forEach (groupSelectedUnits _unit);
}] call CBA_fnc_execNextFrame;
true
