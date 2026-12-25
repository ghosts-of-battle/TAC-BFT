#include "script_component.hpp"
/*
 * Author: YonV
 * Closes the open tablet and opens the same device again, so its rows are
 * laid out afresh - a preset, the first boot setup, RESET DEVICE, the key
 * labels' size. The app that was open opens again when asked. Both steps
 * wait a frame: the press is usually a button on the tablet itself, which is
 * not closed from inside its own click.
 *
 * Arguments:
 * 0: Open the same app again <BOOL> (optional, default false)
 *
 * Return Value:
 * Reopening <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_tabletReopen
 *
 * Public: No
 */

params [["_keepApp", false, [false]]];

if (isNull (uiNamespace getVariable [QGVAR(display), displayNull])) exitWith {false};

private _app = ["", uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]] select _keepApp;
[{
    params ["_device", "_vehicle", "_app"];
    [] call FUNC(close);
    [{_this call FUNC(open)}, [_device, _vehicle]] call CBA_fnc_execNextFrame;
    if (_app isEqualTo "") exitWith {};
    // Once the new screen is built (FUNC(onLoad) builds a frame after it opens).
    [{[_this, [], true] call EFUNC(tacpad,openApp)}, _app, REOPEN_APP_DELAY] call CBA_fnc_waitAndExecute;
}, [GVAR(device), GVAR(vehicle), _app]] call CBA_fnc_execNextFrame;

true
