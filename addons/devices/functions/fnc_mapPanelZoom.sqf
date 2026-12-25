#include "script_component.hpp"
/*
 * Author: YonV
 * The map zoom keybinds on two flight panels (NGBM Flight Panels (Left) /
 * (Right)): the map panel's map in / out, as its first two keys (Device up /
 * down) do (FUNC(sideKey)). Their own keybinds, no default (the walking view
 * takes no mouse).
 *
 * Arguments:
 * 0: KEY_INDEX_UP or KEY_INDEX_DOWN <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [KEY_INDEX_UP] call tacbft_devices_fnc_mapPanelZoom
 *
 * Public: No
 */

params [["_index", -1, [0]]];

private _pair = [] call FUNC(overlayPair);
if (_pair isEqualTo []) exitWith {false};

[_index, _pair # 1] call FUNC(overlayZoom)
