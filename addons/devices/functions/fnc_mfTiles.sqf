#include "script_component.hpp"
/*
 * Author: YonV
 * Every app as a tile: the live ones (tacbft_tacpad_apps_fnc_tileData), then every
 * other registered app, TAC-BFT's own (MF_OWN_APPS) before the ones other mods
 * added. FUNC(mfLive) reads the alerts and MORE's key pages from it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tiles as tileData has them <ARRAY>
 *
 * Example:
 * [] call tacbft_devices_fnc_mfTiles
 *
 * Public: No
 */

private _tiles = if (isNil QEFUNC(tacpad_apps,tileData)) then {[]} else {+([] call EFUNC(tacpad_apps,tileData))};
private _ids = _tiles apply {_x # 0};
private _apps = (keys EGVAR(tacpad,appHandlers)) select {!(_x in MF_MORE_SKIP) && {!(_x in _ids)} && {[_x] call EFUNC(tacpad,appAllowed)}};
_apps sort true;
{_tiles pushBack [_x, [_x] call FUNC(appName), "", "", "", "rest", ""]} forEach _apps;
(_tiles select {(_x # 0) in MF_OWN_APPS}) + (_tiles select {!((_x # 0) in MF_OWN_APPS)})
