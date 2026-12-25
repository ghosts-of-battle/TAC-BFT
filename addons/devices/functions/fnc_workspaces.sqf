#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's workspaces in the order LEFT / RIGHT step through them (F7 / F8;
 * user, 2026-12-24: on the large tablets "next and previous app"; FUNC(softKey))
 * and the hints name: the map first (""), then the player's F3 / F4 order when
 * he has set one (SETTINGS > KEYS, FUNC(appOrder)), else every tile that is an
 * app. Only apps that can open (FUNC(appReady)); no map tools.
 *
 * Arguments:
 * 0: The tiles and apps (FUNC(mfTiles)), read here when empty <ARRAY> (optional, default [])
 *
 * Return Value:
 * App ids, "" the map first <ARRAY>
 *
 * Example:
 * [] call tacbft_devices_fnc_workspaces
 *
 * Public: No
 */

params [["_tiles", [], [[]]]];

private _apps = if (GVAR(cycleOrder) isNotEqualTo "") then {
    [ORDER_CYCLE] call FUNC(appOrder)
} else {
    if (_tiles isEqualTo []) then {_tiles = [] call FUNC(mfTiles)};
    _tiles apply {_x # 0}
};

[""] + (_apps select {_x isNotEqualTo "" && {_x find TOOL_KEY_PREFIX isNotEqualTo 0} && {[_x] call FUNC(appReady)}})
