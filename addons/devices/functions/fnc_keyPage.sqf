#include "script_component.hpp"
/*
 * Author: YonV
 * What the tablet's F keys open now (user, 2026-12-13: MORE "should not pop up a
 * window, it should cycle the F keys"): page 1 is the player's own keys
 * (FUNC(keyValues)); each further page what the player put there, or the apps and
 * map tools that are on none of them (FUNC(appOrder)), MORE staying on its key to
 * turn to the next page and round to the first.
 *
 * Arguments:
 * 0: Turn to the next page first <BOOL> (optional, default false)
 *
 * Return Value:
 * 0: The eight keys' values, F1 first, as FUNC(keyValues) has them <ARRAY>
 * 1: The page shown, 1 the first <NUMBER>
 * 2: How many pages <NUMBER>
 *
 * Example:
 * ([] call tacbft_devices_fnc_keyPage) params ["_values", "_page", "_pages"]
 *
 * Public: No
 */

params [["_turn", false, [false]]];

private _own = [] call FUNC(keyValues);
private _moreValue = TOOL_KEY_PREFIX + MF_TOOL_MORE;
private _moreAt = _own find _moreValue;
if (_moreAt < 0) exitWith {
    GVAR(keyPageNow) = 0;
    [_own, 1, 1]
};

// GVAR(keyRest): MORE's pages, one after the other, kept by FUNC(mfLive).
private _rest = GVAR(keyRest);
private _each = count _own - 1;
private _pages = 1 + ceil (count _rest / _each);
if (_turn) then {GVAR(keyPageNow) = GVAR(keyPageNow) + 1};
GVAR(keyPageNow) = GVAR(keyPageNow) mod _pages;
if (GVAR(keyPageNow) isEqualTo 0) exitWith {[_own, 1, _pages]};

private _values = _rest select [(GVAR(keyPageNow) - 1) * _each, _each];
while {count _values < _each} do {_values pushBack ""};
_values = (_values select [0, _moreAt]) + [_moreValue] + (_values select [_moreAt]);
[_values, GVAR(keyPageNow) + 1, _pages]
