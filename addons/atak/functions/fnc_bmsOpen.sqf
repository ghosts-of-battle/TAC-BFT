#include "script_component.hpp"
/*
 * Author: YonV
 * Brings up the battle management handheld's full screen, or puts it away
 * (user, 2026-12-24: "what you redesign for the ATAK can also be used for the
 * BMS handheld"). The ATAK's own full screen (FUNC(onLoad)) wearing the
 * handheld's frame, big: a dialog, so the mouse is the screen's and the view
 * stops turning. tacbft_devices_fnc_fullScreen calls it for the walking
 * device up; the frame is the one its walking view wears - a handheld's, a
 * side or flight panel's (portrait: the pane under the map, FUNC(paneRect)),
 * of two panels the one with the keys (user, 2026-12-24: "finish").
 *
 * Arguments:
 * 0: The handheld's frame in CfgTacbftDevices <STRING>
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * ["phone"] call tacbft_atak_fnc_bmsOpen
 *
 * Public: Yes
 */

params [["_frame", "", [""]]];

private _screen = uiNamespace getVariable [QGVAR(screen), displayNull];
if (!isNull _screen) exitWith {
    _screen closeDisplay 0;
    false
};
if (!hasInterface || HOST_NATIVE || {!EGVAR(tacpad,enabled)}) exitWith {false};
if (dialog) exitWith {false};
if (!isClass (configFile >> "CfgTacbftDevices" >> _frame)) exitWith {false};

// The dialog's onLoad has no arguments of its own to be told which frame to wear.
GVAR(screenFrame) = _frame;
GVAR(bms) = true;
// A flight panel: its app keys are the flight panels' (BMS_KEY_VARS).
GVAR(bmsPortrait) = ([_frame] call EFUNC(devices,deviceClass)) isEqualTo BMS_PORTRAIT_CLASS;
[] call FUNC(walkClose);
private _opened = createDialog QGVAR(screen);
if (!_opened) then {
    GVAR(bms) = false;
    GVAR(bmsPortrait) = false;
};
_opened
