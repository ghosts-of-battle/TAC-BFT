#include "script_component.hpp"
/*
 * Author: YonV
 * The carried handheld or panel up as its big screen, or back to its size:
 * the tablet key's last step (FUNC(fullScreen)) and ACE self > NGBM Handheld
 *
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Something was brought up or put back <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_handheldFull
 *
 * Public: No
 */

private _item = [] call FUNC(overlayItem);
if (_item isEqualTo "" || {POWER_FLAT(_item,true)}) exitWith {false};
// ONE LANDSCAPE HANDHELD UP (phone, flight phone) COMES UP AS A SCREEN
// YOU CAN CLICK: the ATAK's full screen wearing the
// walking view's frame (tacbft_atak_fnc_bmsOpen). THE PANELS TOO:
// a flight panel in its own frame stood up; two
// panels one big screen in the frame of the one with the F keys
// (FUNC(overlayKeysEdge), the item's side). Without the ATAK addon, the
// enlarged walking view below.
private _up = [] call FUNC(overlayDevices);
// NO BIG SCREEN FOR THE FLIGHT PANELS: they stay as they are.
if (_up isNotEqualTo [] && {(_up findIf {!((_x # 0) in FLY_PANEL_FRAMES)}) < 0}) exitWith {false};
if (_up isNotEqualTo [] && {!isNil QEFUNC(atak,bmsOpen)}) exitWith {
    private _keysEdge = [] call FUNC(overlayKeysEdge);
    private _at = (_up findIf {(_x # 1) isEqualTo _keysEdge}) max 0;
    [(_up # _at) # 0] call OPTFUNC(atak,bmsOpen)
};
GVAR(overlayFull) = !GVAR(overlayFull);
[] call FUNC(overlayTick);
true
