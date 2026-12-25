#include "script_component.hpp"
/*
 * Author: YonV
 * Brings up the ATAK's full screen, or puts it away. The tablet key and ACE's
 * Tablet arrive here through tacbft_devices_fnc_fullScreen while the ATAK is
 * the device up (FUNC(active)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * [] call tacbft_atak_fnc_toggle
 *
 * Public: Yes
 */

private _screen = uiNamespace getVariable [QGVAR(screen), displayNull];
if (!isNull _screen) exitWith {
    _screen closeDisplay 0;
    false
};
if (!hasInterface || HOST_NATIVE || {!EGVAR(tacpad,enabled)}) exitWith {false};
if (dialog) exitWith {false};
private _frame = [] call FUNC(carried);
if (_frame isEqualTo "" || {!isClass (configFile >> "CfgTacbftDevices" >> _frame)}) exitWith {false};
// A flat battery keeps it shut, and says so (tacbft_power).
if ([_frame, true] call FUNC(flat)) exitWith {false};

// The dialog's onLoad has no arguments of its own to be told which frame to wear.
GVAR(screenFrame) = _frame;
GVAR(bms) = false;
[] call FUNC(walkClose);
createDialog QGVAR(screen)
