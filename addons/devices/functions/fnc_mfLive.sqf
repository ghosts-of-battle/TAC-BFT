#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps the tablet's F keys up to date, from the tablet's tick: which apps have an
 * alert (the key's label fills in the accent, MORE's for an app on another page,
 * FUNC(hintWords)), and what is on the pages MORE turns through (FUNC(appOrder),
 * FUNC(keyPage)).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_devices_fnc_mfLive
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display || {!(_display getVariable [QGVAR(mapFirst), false])} || {isNil QEFUNC(tacpad_apps,tileData)}) exitWith {};
private _tiles = [] call FUNC(mfTiles);
_display setVariable [QGVAR(mfAlerts), (_tiles select {(_x param [5, ""]) isEqualTo "alert"}) apply {_x # 0}];

// What is not there now (the vehicle's app in the large tablet) keeps its place,
// empty; nothing after the last one.
private _rest = ([ORDER_MORE, _tiles] call FUNC(appOrder)) apply {["", _x] select ([_x] call FUNC(appReady))};
while {_rest isNotEqualTo [] && {(_rest select -1) isEqualTo ""}} do {_rest deleteAt -1};
GVAR(keyRest) = _rest;
