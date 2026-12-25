#include "script_component.hpp"
/*
 * Author: YonV
 * The Pause key: opens the admin panel for an admin - the tablet first (or the
 * map, on the vanilla map), then the panel in it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Taken <BOOL>
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_openPanel
 *
 * Public: No
 */

if !([] call FUNC(allowed)) exitWith {false};

if (isNull HOST_DISPLAY) then {
    if (HOST_DEVICE && {!isNil QEFUNC(devices,open)}) then {
        ["large"] call EFUNC(devices,open);
    } else {
        openMap [true, false];
    };
};
[{!isNull HOST_DISPLAY}, {
    [APP_ID, [], true] call EFUNC(tacpad,openApp);
}, [], OPEN_WAIT] call CBA_fnc_waitUntilAndExecute;
true
