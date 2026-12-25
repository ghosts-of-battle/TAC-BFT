#include "script_component.hpp"
/*
 * Author: YonV
 * UP / DOWN on a walking-view device (user, 2026-12-20: "lets make the up and
 * down arros zoom in and zoom out, leave the left right as quick looks"): the
 * map zooms in / out by MF_ZOOM_K, as the tablet's does (FUNC(mfKey)). The zoom
 * is the player's Phone map zoom setting, so it stays as he left it; a page
 * shown gives way to the map first. A zoom the server or mission forces does
 * not move.
 *
 * Arguments:
 * 0: KEY_INDEX_UP or KEY_INDEX_DOWN <NUMBER>
 * 1: Slot, -1 the device with the keys (FUNC(overlaySlot)); two flight panels:
 *    the map panel's (FUNC(sideKey)) <NUMBER> (optional, default -1)
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [KEY_INDEX_UP] call tacbft_devices_fnc_overlayZoom
 *
 * Public: No
 */

params [["_index", -1, [0]], ["_slot", -1, [0]]];

if (_slot < 0) then {_slot = [] call FUNC(overlaySlot)};
if (_slot < 0) exitWith {false};
if ((GVAR(pages) param [_slot, PAGE_MAP]) isNotEqualTo PAGE_MAP) then {
    [_slot, PAGE_MAP] call FUNC(overlayPageSet);
};
if (isNil QEFUNC(tacpad_apps,setSetting)) exitWith {true};

// Map scale: smaller is closer.
private _scale = 10 ^ ZOOM_DECIMALS;
private _zoom = GVAR(phoneZoom) * ([MF_ZOOM_K, 1 / MF_ZOOM_K] select (_index isEqualTo KEY_INDEX_DOWN));
_zoom = ZOOM_MIN max (ZOOM_MAX min (round (_zoom * _scale) / _scale));
if (_zoom isNotEqualTo GVAR(phoneZoom)) then {
    [QGVAR(phoneZoom), _zoom, false] call EFUNC(tacpad_apps,setSetting);
};
true
