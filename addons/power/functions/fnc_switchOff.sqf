#include "script_component.hpp"
/*
 * Author: YonV
 * A device has gone flat: its screen goes down. The tablet closes; the
 * walking view is cut by its own tick, which asks FUNC(flat) (run at once
 * here); the ATAK's full screen closes - its walking view stays until the
 * ATAK addon asks FUNC(flat) too. Nothing else in the game is touched.
 *
 * Arguments:
 * 0: Device item class <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["tacbft_devices_tablet"] call tacbft_power_fnc_switchOff
 *
 * Public: No
 */

params [["_class", "", [""]]];

if (_class isEqualTo TABLET_CLASS) exitWith {
    [] call EFUNC(devices,close);
};

if (_class in GVAR(atakClasses)) exitWith {
    private _screen = uiNamespace getVariable [QEGVAR(atak,screen), displayNull];
    if (!isNull _screen) then {_screen closeDisplay 0};
};

[] call EFUNC(devices,overlayTick);
