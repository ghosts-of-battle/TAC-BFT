#include "script_component.hpp"
/*
 * Author: YonV
 * The app the F-key panel of two flight panels shows when it has none yet
 * (user, 2026-12-24: "the one with the F keys is an app"; "I need a map on one
 * side and the ability to read messages on the other"; FUNC(overlayPair)):
 * TAC//MSG, else the first app set on the flight panels' keys (SETTINGS >
 * KEYS, KEYS_SIDE) that has a walking page, else the first app Shift + F3 / F4
 * step through (ORDER_CYCLE), else the map when no app has a page.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * An app id from PAGE_LIST, or PAGE_MAP <STRING>
 *
 * Example:
 * [] call tacbft_devices_fnc_pairApp
 *
 * Public: No
 */

if (MSG_APP in PAGE_LIST) exitWith {MSG_APP};
private _apps = (KEYS_SIDE + ([ORDER_CYCLE] call FUNC(appOrder))) select {_x in PAGE_LIST && _x isNotEqualTo PAGE_MAP};
_apps param [0, PAGE_MAP]
