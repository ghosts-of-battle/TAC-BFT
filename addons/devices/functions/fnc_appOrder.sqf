#include "script_component.hpp"
/*
 * Author: YonV
 * An order of apps on the tablet (user, 2026-12-13: "players need to define the
 * order of all apps, also include a none"): what the F keys open on the pages MORE
 * turns to, or what Shift + F3 / F4 step through on two flight panels (user, 2026-12-24;
 * FUNC(sideKey)). The player's own when he has set one (SETTINGS > KEYS,
 * FUNC(orderPick)), else the usual one: for MORE the map tools, then the apps,
 * whatever is on no key; for Shift + F3 / F4 every app with a walking page.
 *
 * Arguments:
 * 0: ORDER_MORE or ORDER_CYCLE <STRING>
 * 1: The tiles and apps (FUNC(mfTiles)), read here when empty <ARRAY> (optional, default [])
 *
 * Return Value:
 * App ids and "tool:" ids, "" for an empty place <ARRAY>
 *
 * Example:
 * ["cycle"] call tacbft_devices_fnc_appOrder
 *
 * Public: No
 */

params [["_which", ORDER_MORE, [""]], ["_tiles", [], [[]]]];

private _saved = [GVAR(moreOrder), GVAR(cycleOrder)] select (_which isEqualTo ORDER_CYCLE);
if (_saved isNotEqualTo "") exitWith {
    (_saved splitString ", ") apply {[_x, ""] select (_x isEqualTo ORDER_NONE)}
};

// Two flight panels' Shift + F3 / F4 (FUNC(sideKey)): TAC//MSG only by default
// (user, 2026-12-24: "I need a map on one side and the ability to read
// messages on the other"); the player adds apps in SETTINGS > KEYS.
if (_which isEqualTo ORDER_CYCLE) exitWith {PAGE_LIST select {_x in PAIR_CYCLE_DEFAULT}};

if (_tiles isEqualTo []) then {_tiles = [] call FUNC(mfTiles)};
private _tools = (keys GVAR(mfTools)) apply {[(GVAR(mfTools) get _x) # 1, TOOL_KEY_PREFIX + _x]};
_tools sort true;
// A tile that is no app (BFT, a page of SETTINGS) goes on no key.
(((_tools apply {_x # 1}) + (_tiles apply {_x # 0})) select {[_x] call FUNC(appReady)}) - ([] call FUNC(keyValues))
