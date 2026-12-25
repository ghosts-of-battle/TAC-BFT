#include "script_component.hpp"
/*
 * Author: YonV
 * The carried handheld or panel up as its big screen, or back to its size:
 * the tablet key's last step (FUNC(fullScreen)) and ACE self > BMS Handheld
 * (user, 2026-12-24: "I do not have an Ace Interact to take the handheld
 * device full screen").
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
// ONE LANDSCAPE HANDHELD UP (phone, flight phone, RDC) COMES UP AS A SCREEN
// YOU CAN CLICK (user, 2026-12-24: "I can't do anything on it because the
// mouse is still connected to my view"; "what you redesign for the ATAK can
// also be used for the BMS handheld"): the ATAK's full screen wearing the
// walking view's frame (tacbft_atak_fnc_bmsOpen). THE PANELS TOO (user,
// 2026-12-24: "finish"): a flight panel in its own frame stood up; two
// panels one big screen in the frame of the one with the F keys
// (FUNC(overlayKeysEdge), the item's side). Without the ATAK addon, the
// enlarged walking view below.
private _up = [] call FUNC(overlayDevices);
// NO BIG SCREEN FOR THE FLIGHT PANELS (user, 2026-12-24: "This full screen of
// the side devices is not needed"): they stay as they are.
if (_up isNotEqualTo [] && {(_up findIf {!((_x # 0) in FLY_PANEL_FRAMES)}) < 0}) exitWith {false};
if (_up isNotEqualTo [] && {!isNil QEFUNC(atak,bmsOpen)}) exitWith {
    private _keysEdge = [] call FUNC(overlayKeysEdge);
    private _at = (_up findIf {(_x # 1) isEqualTo _keysEdge}) max 0;
    [(_up # _at) # 0] call OPTFUNC(atak,bmsOpen)
};
GVAR(overlayFull) = !GVAR(overlayFull);
[] call FUNC(overlayTick);
true
